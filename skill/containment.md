# Containment

<!-- ID: CONTAINMENT -->
<!-- ANCHORS:
CONTRACT_PAUSING
AUTHORITY_REVOCATION
TREASURY_FREEZING
FRONTEND_SHUTDOWN
ESCALATION_TREE
RISK_CONTAINMENT_LOGIC
-->

Loaded once an incident is confirmed active, or paused-but-exploitable, per `exploit-triage.md`.
This file's job is to stop further loss and close the exploitable path — nothing else.
Forensics, recovery, and public comms are handled elsewhere; don't let this file expand
into those.

**Reality check before anything else:** Solana has no chain-level "pause button." Every
containment action below works through one of four real mechanisms — a program's own
pause flag (only if the program was built with one), SPL/Token-2022 freeze authority,
multisig-controlled upgrade/admin authority, or taking infrastructure (frontend, RPC,
indexers) offline. If none of these apply to the exploit path, say so plainly rather than
implying a containment option that doesn't exist for this protocol.

**FAST PATH — SEV-1 active:**
```
1. Check for a built-in pause instruction (→ Contract (Program) Pausing) — if none,
   move straight to freeze authority / frontend shutdown, don't wait on a patch
2. If a key/authority is compromised, rotate — don't revoke (→ Authority Revocation)
3. Page multisig signers in parallel the moment any lever needs quorum
   (→ Emergency Escalation Tree, → multisig-coordination.md)
4. Take the frontend offline if user interaction is part of the exploit path
   (→ Frontend Shutdown) — this needs no multisig approval, do it immediately
5. After every action, re-check: is the path actually closed? (→ Risk Containment Logic)
```
Full detail for each step follows below — use this only to skim the sequence.

---

## 1. Contract (Program) Pausing
<!-- #CONTRACT_PAUSING -->

**Ask first: does this program have a built-in pause/emergency-stop instruction?**
Most exploits happen to protocols that do — and most that don't, can't be paused at the
program level at all. Check before promising this is possible.

If a pause instruction exists:
1. Identify which authority is required to call it (admin key, multisig, DAO-controlled PDA).
2. If that authority is a multisig, this step merges with `multisig-coordination.md` —
   don't treat them as sequential, run them in parallel.
3. Confirm what the pause flag actually blocks — some programs only pause new deposits,
   not withdrawals (or vice versa). State explicitly what remains exposed after pausing.
4. Execute, then verify on-chain that the flag flipped — don't assume the transaction
   landing means the state changed as expected; re-read the account.

If no pause instruction exists:
- A pause cannot be added without an upgrade. If the program is upgradeable (has an
  upgrade authority, not immutable), a patched build with a pause path can be deployed —
  but this takes longer than an emergency window allows for SEV-1. Default to the faster
  levers below (freeze authority, frontend shutdown) while a patch is prepared in parallel.
- If the program is immutable (upgrade authority burned/revoked), there is no on-chain
  pause lever at all. Say this directly. Move entirely to freeze authority, frontend
  shutdown, and warning downstream integrators — those become the only available levers.

**Example:**
> Incident: An AMM pool's swap instruction is being exploited via a stale price read;
> forensics confirms it's active and repeatable. The program has a multisig-controlled
> `pause_swaps` instruction.
> Action taken: Confirm the multisig holding pause authority (2-of-3), page all signers
> in parallel per `multisig-coordination.md`, draft the pause transaction with a direct
> link for signer review, execute once quorum is reached.
> Expected result: On-chain re-read of the pool's state confirms the pause flag is set
> and a subsequent swap attempt fails — not just that the transaction landed. Deposits
> and withdrawals unaffected by this specific flag are noted explicitly as still exposed
> if that's the case, rather than assuming "paused" means "fully contained."

## 2. Authority Revocation
<!-- #AUTHORITY_REVOCATION -->

Distinguish **revoking** (permanent, irreversible — sets authority to null) from
**rotating** (transferring authority to a new, uncompromised key/multisig). In an active
incident, rotation is almost always correct; revocation is rarely correct mid-incident
because it's permanent and forecloses future legitimate emergency actions too.

| Situation | Action | Why |
|---|---|---|
| A single signer's key is suspected compromised | Rotate that signer out of the multisig immediately | Removes the compromised key without revoking the authority itself |
| The compromised key is *the* admin/upgrade authority (not multisig-held) | Emergency-transfer authority to a fresh multisig-controlled key, if the compromised key still has signing capability to do so | If the attacker already controls it, this is a race — see escalation tree below |
| Attacker has already taken the authority itself (not just a key feeding into it) | Authority transfer is no longer possible — this is now unrecoverable at the program level | Move to damage containment (freeze authority, frontend, integrator warnings) and forensics |
| Mint authority is being abused (unauthorized minting) | If mint authority is multisig-controlled, freeze it immediately via multisig action; if compromised outright, there is no recovery — move to damage containment | Revoking mint authority is permanent and stops this path forever, but only if you still control it |

**Never revoke an authority permanently as a panic response** unless that authority has
already been confirmed fully compromised with no legitimate future use — revocation
forecloses your own team's ability to act later, including during recovery.

## 3. Treasury Freezing
<!-- #TREASURY_FREEZING -->

"Freezing" the treasury on Solana means one or more of:

1. **Token account freeze** — if the treasury's tokens use a mint with freeze authority
   intact (SPL Token or Token-2022), the freeze-authority holder can freeze specific token
   accounts, blocking transfers out of them. This only works on tokens where freeze
   authority was *not* revoked at launch — check this first, since many tokens have it
   permanently disabled by design.
2. **Multisig-level halt** — if the treasury is a Squads (or equivalent) multisig vault,
   halt by simply not approving any pending or new transactions, and immediately rotate
   out any signer suspected compromised. A multisig with a timelock adds a delay window
   that itself can be a containment asset — use it to buy time, but don't rely on it as
   a substitute for action.
3. **Move-to-safety as a last resort** — if no freeze mechanism applies and funds are
   actively at risk, moving remaining treasury funds to a fresh, multisig-controlled,
   previously unused address can be justified — but only with quorum sign-off (this is
   itself an irreversible on-chain action and falls under `rules/emergency-rules.md`
   gating). This is containment-of-last-resort, not a first move, since it can look
   identical to an inside job if not coordinated and communicated correctly.

State clearly which of these three actually applies given what's known about the treasury
setup — don't suggest all three reflexively if only one is structurally possible.

## 4. Frontend Shutdown
<!-- #FRONTEND_SHUTDOWN -->

Frontend takedown does not stop on-chain activity but stops *new* users from being routed
into an exploit, a phishing clone, or a malicious approval flow. Use when:

- The exploit requires user interaction with the dApp (e.g., a malicious approval, a
  drainer disguised as the real frontend, a frontend bug feeding bad params on-chain).
- The frontend itself is compromised (DNS hijack, malicious deploy, injected script).

Steps:
1. Take the production frontend offline or replace it with a static maintenance page —
   do not leave a partially-working UI live, since partial function can mislead users
   into thinking the protocol is safe.
2. If using Vercel or similar, this is a fast, single action — pause or roll back the
   deployment rather than trying to patch live under pressure.
3. Check DNS/CDN level too — if attacker-controlled, a frontend code rollback alone won't
   fix a DNS hijack. Verify DNS records resolve to expected infrastructure.
4. Post a visible, simple notice on the maintenance page itself: under maintenance due to
   a security incident, do not send funds, more information to follow. Keep this generic —
   full disclosure timing belongs to `communications.md`, not here.
5. If a wallet-connect or approval flow was the attack vector, separately advise users
   (once `communications.md` is engaged) to revoke token approvals via a reputable
   revocation tool — do not include this advice prematurely before comms is coordinated.

Frontend shutdown does NOT require multisig approval in most setups (it's usually a infra/
deploy action, not an on-chain one) — so this can typically happen immediately and in
parallel with everything else, without waiting on signer quorum.

## 5. Emergency Escalation Tree
<!-- #ESCALATION_TREE -->

Use this to decide who needs to be pulled in, in what order, based on what containment
requires. Skip tiers that aren't relevant; don't escalate further than the situation needs.

```
Tier 0 — Always, immediately
└── Whoever is already in this conversation declares the incident and starts Step 0
    stabilization actions from exploit-triage.md.

Tier 1 — Within minutes (if not already engaged)
├── Engineering lead / on-call engineer with deploy & program access
├── Multisig signers (parallel-paged, not sequential — see multisig-coordination.md)
└── Infra/DevOps owner (for frontend/DNS shutdown)

Tier 2 — Within 15–30 minutes (if containment requires it)
├── Security advisor / auditor on retainer, if one exists
├── Any protocol the exploit's vulnerable code is shared with (shared library, fork)
└── Major integrators/composing protocols who read this protocol's state or price

Tier 3 — Only if containment fails or exposure crosses a high threshold
├── Legal counsel (before any public statement implying fault or promising reimbursement)
├── Exchanges, if attacker funds are likely to move toward a CEX (request a freeze/flag)
└── Law enforcement / national CERT contact, where applicable jurisdiction exists

Tier 4 — Only with full team alignment
└── Public disclosure — handoff to communications.md; never triggered from this file alone
```

Pull a tier in based on what containment specifically needs — paging Tier 3 for a SEV-3
incident with no confirmed loss is its own kind of harm (panic, reputational cost) and
should be avoided.

## 6. Risk Containment Logic
<!-- #RISK_CONTAINMENT_LOGIC -->

A short decision procedure to apply continuously while containment is in progress, not
just once at the start:

1. **Is the exploit path still open after this action?** If a pause stopped withdrawals
   but deposits still flow into a still-vulnerable instruction, that's not contained —
   say so and continue.
2. **Did this action create a new risk?** E.g., pausing withdrawals while deposits stay
   open can trap user funds in a state worse than doing nothing — weigh this explicitly,
   don't pause reflexively.
3. **Is there a faster, smaller action that achieves the same stop?** Prefer the narrowest
   effective containment (pause one instruction) over the broadest (shut down the entire
   protocol) when both achieve the goal — broad actions cost more in recovery time and
   user trust.
4. **Has anything changed since the last action?** Re-check active/inactive status from
   `exploit-triage.md` after every containment step — a contained exploit can resume if
   the attacker finds an adjacent path.
5. **Is irreversibility justified?** Any action that can't be undone (revoking an
   authority permanently, moving treasury funds) requires explicit multisig quorum and
   must be checked against `rules/emergency-rules.md` before execution — no exceptions
   for urgency.

**Handoff:** once containment is confirmed holding (exploit path closed, no further loss
possible through the identified vector), state this explicitly and move to `forensics.md`
to begin evidence collection on what already happened, and `recovery.md` once forensics
has enough information to plan next steps.
