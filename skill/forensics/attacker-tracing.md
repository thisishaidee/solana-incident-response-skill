# Forensics — Attacker Tracing

<!-- ID: FORENSICS_ATTACKER_TRACING -->
<!-- ANCHORS:
ATTACKER_TRACKING
CROSS_CHAIN_BRANCH
AFFECTED_ACCOUNTS
-->

Submodule of `forensics.md` — load after `forensics/chain-analysis.md` has mapped the
exploit transaction(s) and identified the extraction point. This file's job is to
follow where the funds went and quantify exactly who and what was affected. It does not
decide what to do about a traced wallet (freezing, legal escalation — those belong to
`containment.md`'s Tier 3 and `recovery.md`).

---

## 1. Attacker Wallet Tracking
<!-- #ATTACKER_TRACKING -->

1. **Identify the attacker's wallet address(es).** Start from the destination of the
   first extraction transaction — this is the core "attacker wallet" to trace from.
2. **Trace outbound movement from that wallet:**
   - Where did funds go next — another wallet, a DEX swap, a bridge, a mixer-like service?
   - Note timestamps for each hop; speed of movement is itself a signal (fast movement
     toward a CEX or bridge suggests an experienced actor trying to launder quickly).
3. **Check for multiple attacker-controlled wallets.** Sophisticated attackers often
   split funds across several addresses immediately — don't assume a single wallet
   tells the whole story; follow every outbound path, not just the largest one.
4. **Check the attacker wallet's prior history**, before this incident:
   - Was it freshly funded/created right before the exploit (suggests purpose-built)?
   - Does it have a transaction history connecting to other known incidents or
     addresses (worth a web search against public attacker-address trackers/exchanges'
     published lists, if available)?
   - Did it interact with the protocol normally before the exploit (suggests the
     "build credibility, then strike" pattern increasingly seen in 2026 social-
     engineering-assisted exploits, not just a pure code bug)?
5. **Flag, don't act.** If funds are heading toward an identifiable centralized exchange
   (CEX) deposit address, note this clearly and immediately — but freezing/flagging with
   an exchange is a `recovery.md` / Tier 3 escalation action (per `containment.md`'s
   escalation tree), not something this file initiates on its own. The actual exchange
   contact template lives in `communications/internal.md` → Exchange Coordination, and
   is sent only once Tier 3 has been invoked.
6. **Record everything with timestamps and signatures**, building a wallet-to-wallet flow
   that can be handed directly to `recovery.md`, exchanges, or law enforcement without
   needing to be reconstructed again later.

### 1.1 Cross-Chain Laundering Branch
<!-- #CROSS_CHAIN_BRANCH -->

If the outbound trace above shows funds moving toward a bridge rather than staying on
Solana or going to a CEX deposit address, branch into this sub-track — bridges are a
laundering step, not a dead end for tracing.

1. **Identify the bridge used** and the specific message that initiated the transfer.
2. **Determine the destination chain.** Different chains have different tracing tools
   and law-enforcement/exchange cooperation norms — this shapes what's feasible in
   `recovery.md` and `containment.md`'s Tier 3 escalation.
3. **Map the recipient address on the destination chain.** This is a new wallet to
   trace, not the same Solana address — don't assume one address across chains.
4. **Record time-to-bridge.** A fast bridge-out suggests a practiced laundering
   pattern; a delay may mean the attacker assessed the situation first — relevant for
   sophistication assessment in `postmortem.md`.
5. **Continue tracing on the destination chain** as far as available tools allow — if
   none exist for that chain, say explicitly that tracing stopped at the bridge exit,
   rather than implying the trail was fully followed.
6. **Flag bridge-and-destination findings for legal/law enforcement handoff.**
   Cross-chain recovery almost always needs coordination beyond what the team can do
   unilaterally, and a complete source-to-destination map makes that handoff far more
   effective than a Solana-only trail.

---

## 2. Affected Vault / Account Tracing
<!-- #AFFECTED_ACCOUNTS -->

Goal: know precisely which accounts and which users were touched — not an estimate.
This is downstream wallet mapping in the other direction — not where attacker funds
went, but which protocol-side accounts and users were hit.

1. **Enumerate every vault/pool/PDA the exploit transaction(s) touched directly.**
2. **Trace downstream effects:**
   - Did draining one vault affect the solvency or pricing of another (e.g. shared
     liquidity, a price feed derived from the affected pool)?
   - Are there LP token holders, depositors, or borrowers whose individual positions are
     now affected, even if they weren't directly touched by the exploit transaction?
3. **Build (or request a script to build) a list of affected user accounts**, where
   feasible — e.g. every depositor in a drained pool at the time of the exploit. This
   list is what `communications/public.md`'s user-impact templates and `recovery.md`'s
   compensation planning will need; produce it once here rather than reconstructing it
   per downstream file.
4. **Quantify exposure precisely, not approximately**, once enough data exists:
   - Total drained amount, in the asset that was drained and in a reference currency.
   - Remaining balance in affected vaults (what's left, if anything).
   - Distinguish "protocol-owned funds lost" from "user-owned funds lost" explicitly —
     this distinction drives both comms framing and recovery prioritization.
5. **Update the severity/exposure figures from `exploit-triage.md`** with confirmed
   numbers once available — triage figures were necessarily rough; forensics should
   replace them with sourced ones.

---

## Handoff

Once attacker wallets are traced (including any cross-chain destination) and affected
accounts are quantified, return to `forensics.md`'s Chain Analysis Workflow to compile
the full forensics record. That compiled record is what `recovery.md` and
`postmortem.md` consume — this submodule's job is tracing and quantifying, not deciding
what happens next.
