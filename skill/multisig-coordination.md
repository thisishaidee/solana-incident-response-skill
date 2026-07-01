# Multisig Coordination

<!-- ID: MULTISIG -->
<!-- ANCHORS:
SIGNER_ORDER
APPROVAL_PRIORITIES
COMMUNICATION_FLOW
FALLBACK_STRATEGY
-->

Loaded whenever treasury exposure is confirmed (Axis 4 in `SKILL.md`), or whenever
`containment.md` identifies an action that requires multisig quorum. This file's job is
to get the right signers looking at the right transaction in the right order, as fast as
possible — it does not decide *what* the transaction should do (that's `containment.md`
or `recovery.md`); it only coordinates getting it signed.

**Working assumption:** the treasury/program authority is held by a Squads-style
multisig (or equivalent) with a defined signer set and an approval threshold (e.g.
2-of-3, 3-of-5). If the user's setup is a single hot/cold wallet instead of a real
multisig, say so plainly — this file's coordination logic doesn't apply, and that
itself is a finding worth flagging (single-key authority is a structural risk, not
just an incident-response inconvenience).

**FAST PATH — SEV-1 active:**
```
1. Page all signers in parallel, immediately — never wait for a "best" signer first
   (→ Emergency Signer Order)
2. State the quorum math explicitly: "need X of Y, have Z, paging remaining now"
3. Send every page with a link to the actual transaction, not just a description
   (→ Signer Communication Flow)
4. If no response in 5 min, follow up; if no fallback path is configured and quorum
   can't be reached, say so directly — don't improvise a bypass (→ Fallback Signer
   Strategy)
5. Confirm on-chain once signed — don't assume signing means the state changed
```
Full detail for each step follows below — use this only to skim the sequence.

---

## 1. Emergency Signer Order
<!-- #SIGNER_ORDER -->

Page signers **in parallel, not sequentially** — sequential paging is the single biggest
avoidable source of incident delay. Everyone gets contacted at the same time; order below
determines *priority of follow-up*, not who gets contacted first.

| Priority | Signer type | Why first |
|---|---|---|
| 1 | Signers who are also engineers/technical leads | Can independently verify the transaction is correct before approving, not just trust the description |
| 2 | Signers who are reachable on a fast channel (phone, not just email) | Speed matters more than seniority in the first page |
| 3 | Signers who hold the largest share of remaining quorum need | If threshold is 3-of-5 and 2 have already responded, prioritize follow-up with whichever remaining signers get to quorum fastest |
| 4 | Signers who are also company leadership/founders | Needed for sign-off authority on judgment calls (e.g. irreversible actions under `rules/emergency-rules.md`), even if not the fastest technical reviewers |
| 5 | Advisory/board signers, if included in the multisig | Often slower to reach; don't block on them if quorum is achievable without them |

**Do not wait for a "best" signer to respond before paging others.** If 2-of-3 is needed
and signer A is unreachable in 5 minutes, page signer B and C simultaneously rather than
waiting on A — quorum, not preference order, is what matters.

State the quorum math explicitly every time: "Need 2 of 3, have 1, paging remaining 2 now."

---

## 2. Transaction Approval Priorities
<!-- #APPROVAL_PRIORITIES -->

When multiple transactions need signing at once (common in an active incident —
containment, then a follow-up fix, then a treasury move), sequence approval by:

| Priority | Transaction type | Reasoning |
|---|---|---|
| 1 | Stops active fund loss (pause, freeze) | Every minute of delay here is direct, ongoing loss |
| 2 | Closes an exploitable-but-not-yet-exploited path | Prevents a second attacker or a repeat from the same actor |
| 3 | Signer/authority rotation (removing a compromised key) | Urgent but not as time-critical as #1 once #1 is done |
| 4 | Treasury fund movement to safety | Only after #1–#3, and only with full quorum — never partial-quorum rushed |
| 5 | Anything irreversible (authority revocation, permanent fund transfer) | Last priority procedurally, even if urgent emotionally — these need the most scrutiny, not the least |

**Never let urgency compress verification on irreversible transactions.** A rushed,
incorrectly-targeted "emergency" transaction (wrong address, wrong amount, wrong
instruction) is a second incident layered on top of the first. Each signer should still
read the actual transaction contents, not just trust the one-line description in the
page — see → Signer Communication Flow for what the message must include to make that
possible quickly.

If two transactions compete for attention and quorum is limited (e.g. only 2 of 5 signers
reachable), pick by priority table above, not by whichever was drafted first.

---

## 3. Signer Communication Flow
<!-- #COMMUNICATION_FLOW -->

This section covers execution mechanics — how signer communication is routed and
sequenced. The actual message content/format is owned by `communications.md` (what
gets said is a communications decision, not a multisig-execution one) — see
`communications/internal.md` → Multisig Signers for the page template itself.

### Flow rules:

1. **One commander, one channel.** All signer communication routes through whoever is
   acting as incident commander (`agents/incident-commander.md`) — signers should not be
   independently coordinating with each other in parallel side-channels, since that
   creates conflicting information and duplicate/contradictory transactions.
2. **Every signer message includes a verifiable link to the actual transaction**, not
   just a text description — signers should be able to independently confirm what
   they're signing, especially under time pressure when trust-but-verify matters most.
3. **Acknowledge receipt separately from approval.** "Saw this, reviewing" should be
   sent immediately even before the signer has actually signed — silence reads as
   unreachable and triggers fallback (→ Fallback Signer Strategy) prematurely otherwise.
4. **Status updates go to all signers, not just the ones who haven't signed yet.**
   Signers who already approved still need to know when quorum is reached and the
   transaction executed — leaving them in the dark causes duplicate questions and
   sometimes duplicate/conflicting follow-up actions.
5. **No new information enters a side-channel that isn't also in the main thread.** If a
   signer DMs the commander with a question, the answer goes back into the main thread
   too — fragmented context is how mistakes happen under pressure.

### Cadence:

- Initial page: immediate.
- First follow-up if no response: 5 minutes.
- Escalation to fallback (→ Fallback Signer Strategy): 10–15 minutes of no response,
  scaled to severity (SEV-1 escalates faster than SEV-3).
- Status broadcast to all signers: every meaningful state change, not on a fixed timer.

---

## 4. Fallback Signer Strategy
<!-- #FALLBACK_STRATEGY -->

Used when quorum cannot be reached through the normal signer set fast enough for the
severity at hand.

### 4.1 Before treating a signer as unreachable

Confirm fallback is actually needed — exhaust these first, in parallel, not sequentially:
- Multiple channels tried (not just one — phone AND Telegram AND email, simultaneously).
- A reasonable wait window has passed for the severity (don't fallback after 90 seconds
  on a SEV-3; do escalate fast on a SEV-1).
- Someone who knows the signer personally has tried a direct, non-work channel.

### 4.2 Fallback options, in order of preference

| Option | When to use | Risk to manage |
|---|---|---|
| Backup/alternate signer already provisioned in the multisig config | If the multisig was set up with spare capacity (e.g. 3-of-5 with 2 "backup" signers) | Lowest risk — this is the designed fallback path, use it first |
| Time-locked emergency path, if configured | If the multisig has a timelock-bypass or emergency council provision | Verify this mechanism was actually configured before assuming it exists — don't promise a fallback that isn't real |
| Reaching a signer through an alternate identity verification (video call, code word) | If a signer is reachable but identity/legitimacy of the request is in question | Guards against the page itself being part of a social-engineering attack — verify the *requester* too, not just the signer |
| Emergency addition of a new signer via governance/multisig admin process | Only if the multisig structure allows adding signers and existing quorum can still approve it | Slow — only viable for SEV-2/3, rarely fast enough for SEV-1 |
| Proceeding without full quorum via an alternate authority (e.g. a separate emergency-only key, if one exists and was explicitly provisioned for this purpose) | Last resort, only if this path was designed in advance | If no such path was pre-designed, do NOT improvise one mid-incident — an ad hoc reduction in quorum requirements during a crisis is itself a major security risk and is explicitly out of scope for this skill to recommend |

**If no real fallback exists and quorum genuinely cannot be reached:** say this directly.
The honest position — "we do not have a fast path to quorum, here's what we can still do
without it" — is more useful than implying a workaround that compromises the security
model the multisig exists to provide. Redirect to whatever containment options from
`containment.md` don't require multisig approval (e.g. frontend shutdown) while quorum
efforts continue.

### 4.3 After using any fallback path

Document exactly which fallback was used and why, in the incident log — this matters
directly for `postmortem.md` (was the signer setup itself a single point of failure that
needs fixing) and may matter for `forensics.md` if the incident involved any element of
signer compromise or social engineering.

---

## Handoff

Once the needed transaction reaches quorum and executes, confirm on-chain (don't just
trust that signing happened — verify the transaction landed and the resulting state is
correct), broadcast that confirmation to all signers, and return control to whichever
file routed here (`containment.md` or `recovery.md`) to continue the next step.
