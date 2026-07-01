# Recovery — User Compensation

<!-- ID: RECOVERY_COMPENSATION -->
<!-- ANCHORS:
COMPENSATION_PLANNING
COMPENSATION_GOVERNANCE_TEMPLATE
-->

Submodule of `recovery.md` — covers what users are owed and how that gets decided and
paid. Does not cover treasury funding mechanics (→ `recovery.md` → Treasury Rebuilding)
or relaunch/migration (→ `recovery/relaunch.md`, `recovery/migration.md`), though
compensation decisions often depend on those.

---

## 1. User Compensation Planning
<!-- #COMPENSATION_PLANNING -->

### 1.1 Establish what's actually owed before promising anything

1. Pull the confirmed affected-user list and exposure figures from `forensics.md` —
   don't start compensation planning on triage-stage estimates.
2. Separate **protocol-owned losses** from **user-owned losses** explicitly. Compensation
   planning applies to the latter; protocol-owned losses are a treasury problem
   (`recovery.md` → Treasury Rebuilding), not a user-facing commitment.
3. Determine what's actually recoverable on-chain right now (e.g. remaining vault
   balance, partial fund recovery from forensics' wallet tracing) before deciding what
   needs to come from the treasury or external funding.

### 1.2 Compensation structure options

Present these as options to weigh, not a default — the right choice depends on treasury
health, exposure size, and legal exposure, none of which this file can determine alone.

| Approach | When it fits | Tradeoff |
|---|---|---|
| Full reimbursement from treasury reserves | Treasury can absorb the loss without endangering remaining operations | Fast trust recovery, but depletes runway — verify `recovery.md` → Treasury Rebuilding math first |
| Pro-rata reimbursement (partial, proportional) | Loss exceeds what treasury can fully cover | More sustainable, but communicate the math transparently — partial reimbursement framed as full looks dishonest later |
| Token-based compensation (new issuance or vesting claim) | Cash/stable reserves are insufficient but team wants to make users whole over time | Dilutes existing holders — needs governance or leadership sign-off, and clear vesting terms, not a vague promise |
| Insurance/fund claim (if protocol carries coverage or a backstop fund exists) | A relevant insurance or ecosystem backstop fund applies | Often slower than other options — don't let claim uncertainty delay a parallel reimbursement plan |
| No compensation, transparent explanation only | Genuinely no funds available and no reasonable path to recovery | Highest trust risk — must be paired with maximum transparency (`recovery.md` → Trust Rebuilding) to have any chance of preserving relationships |
| Negotiated return from attacker (whitehat framing, bounty offer) | Attack looks opportunistic rather than malicious-and-fleeing; funds still traceable per forensics | Requires legal involvement before any offer is made public — see `containment.md` Tier 3 escalation |

### 1.2.1 Insurance and backstop options, concretely

The "insurance/fund claim" row above covers more than one mechanism — identify which,
if any, actually applies before treating it as viable:

- **Protocol-specific mutual coverage** — check actual policy terms now, not after a
  plan is drafted; coverage often excludes specific exploit classes or requires proof
  the team followed disclosed security practices (`postmortem.md`'s root-cause section
  will need to support this either way).
- **Ecosystem-level backstop funds** — check eligibility now; these often require the
  protocol to have met specific audit/security requirements beforehand.
- **Treasury reserves earmarked for emergencies** — distinct from general treasury
  funds; if pre-allocated, this is the fastest-to-access option and should be checked
  first, before the slower paths above.

If none were set up in advance, say so plainly rather than implying a claim process
exists — assuming "somehow covered" delays real planning on the options that do exist
(the other compensation options above, `recovery.md` → Treasury Rebuilding).

### 1.3 Before publishing any compensation plan

- Confirm legal has reviewed it — compensation commitments can carry securities,
  consumer-protection, or tax implications depending on jurisdiction and structure.
- Flag tax consequences explicitly, separate from the general legal review above.
  Compensation — whether cash, stablecoin, or token-based — may create a taxable event
  for recipients, the protocol, or both, depending on jurisdiction and on whether the
  payment is structured as a refund, a grant, or new token issuance. This needs
  accounting/tax-specialist review before any public commitment, not just legal review —
  the two are different competencies and a legal sign-off doesn't substitute for one.
- Confirm the number is funded, not aspirational — a committed-then-walked-back
  compensation plan does more trust damage than a slower, honest "we're still
  finalizing the plan, here's our target date."
- Build in a clear claims process if reimbursement requires users to take action
  (e.g. submit a wallet address) — and make that process simple; a complicated claims
  process reads as a way to minimize payouts even if that's not the intent.

---

## 2. Compensation Governance Proposal Template
<!-- #COMPENSATION_GOVERNANCE_TEMPLATE -->

For DAO-governed protocols, compensation drawing on treasury typically requires an
actual governance vote rather than team discretion under any meaningful
decentralization. A vague or rushed proposal invites a contentious, slow vote.

> **Proposal: [Protocol] Incident Compensation Plan — [date]**
>
> **Summary:** Following the security incident on [date] (full postmortem: [link]),
> this proposal authorizes [specific compensation structure — e.g. "pro-rata
> reimbursement of confirmed user losses from treasury reserves, capped at $[X]"].
>
> **Confirmed facts this proposal relies on:** [exposure figure from forensics.md,
> affected user count, current treasury balance] — link directly to the postmortem
> and/or forensics record rather than restating figures that could drift out of sync.
>
> **What a YES vote authorizes:** [specific treasury withdrawal amount/mechanism,
> specific claims process].
>
> **What a NO vote means:** [what happens instead — e.g. "the team will propose an
> alternative structure" — never leave this blank, a NO outcome needs a defined next
> step too].
>
> **Voting period:** [standard governance timeline] — do not propose an expedited or
> shortened voting window solely because of incident urgency; rushing a treasury vote
> undermines the legitimacy of the outcome more than a few extra days of delay costs.

**Rule:** never submit this proposal with a placeholder figure where forensics or
recovery planning has already produced a confirmed number — a proposal voters can't
actually evaluate isn't faster, it just moves the delay to a re-vote later.

---

## Handoff

Once a compensation structure is selected and reviewed (legal, tax, funding), hand the
confirmed plan to `communications.md` to replace placeholders in pending templates, and
to `postmortem.md` to document as part of the remediation section. If treasury funding
for the plan isn't already confirmed, coordinate with `recovery.md` → Treasury
Rebuilding before publishing any commitment.
