# Recovery

<!-- ID: RECOVERY -->
<!-- ANCHORS:
TREASURY_REBUILDING
TREASURY_GOVERNANCE_TEMPLATE
TRUST_REBUILDING
-->

Loaded once `forensics.md` has confirmed exposure figures and `containment.md` has
confirmed the exploit path is closed. This file is the **router** for recovery — it
holds the cross-cutting treasury and trust-rebuilding logic that every recovery
decision depends on, and points to the submodule that covers a specific decision. This
is a planning horizon of days to months, not minutes — resist the urge to rush
irreversible recovery decisions at the same tempo as containment.

**Sequencing reminder:** nothing in this file should be promised publicly before it's
actually decided and resourced. `communications.md` templates explicitly leave
compensation and timeline figures as placeholders — recovery is where those decisions
actually get made, with legal and leadership involved, before any number goes out.

---

## 1. Submodule Routing

Recovery splits by decision type into three submodules. Load only what the current
incident actually needs — not every incident requires all three.

| Decision | Submodule | Covers | When needed |
|---|---|---|---|
| What users are owed | `recovery/compensation.md` | Reimbursement options, insurance/backstop logic, claims process, tax review flags, compensation governance template | Whenever user-owned funds were lost |
| Whether/how to reopen | `recovery/relaunch.md` | Relaunch readiness checklist, phased reopen tiers, audits before relaunch | Only if the protocol was paused/halted |
| Patch vs. rebuild | `recovery/migration.md` | Patch vs. migrate decision, migration strategy, user mapping, old contract deprecation, migration governance template | Only if the fix requires a new program/structure rather than an in-place patch |

These three are not mutually exclusive and not always sequential — a SEV-1 incident may
need all three in parallel once forensics confirms exposure; a SEV-3 incident may need
none of them if nothing was lost and nothing was paused.

---

## 2. Treasury Rebuilding
<!-- #TREASURY_REBUILDING -->

This is cross-cutting: it funds compensation (`recovery/compensation.md`) and may fund
relaunch-related work, so it lives here in the router rather than in any one submodule.

1. **Quantify the gap.** Confirmed loss (from forensics) minus whatever compensation
   plan (`recovery/compensation.md`) the treasury is absorbing, against current
   treasury balance and runway. Be explicit about whether the protocol can survive
   operationally after absorbing the loss, or whether external capital is needed.
2. **Options to evaluate, not default to any single one:**
   - Existing treasury reserves (if sufficient — confirm with real numbers, not hope).
   - Revenue redirection (protocol fees redirected toward treasury rebuild for a defined
     period, communicated transparently as such).
   - External fundraising (bridge round, strategic investment) — viable but timeline-
     sensitive; investors will weigh the postmortem quality (→ Trust Rebuilding /
     `postmortem.md`) heavily in this decision.
   - DAO/governance-approved treasury reallocation, if applicable — requires the
     standard governance process even under incident pressure; don't bypass governance
     "because it's an emergency" for non-time-critical treasury decisions.
3. **Avoid funding compensation with a plan that itself isn't credible.** Promising
   reimbursement funded by "future revenue" without a believable revenue path is a second
   broken promise waiting to happen — credibility compounds across recovery as a whole.

### 2.1 Treasury Rebuild Governance Proposal Template
<!-- #TREASURY_GOVERNANCE_TEMPLATE -->

> **Proposal: [Protocol] Treasury Rebuild Plan — [date]**
>
> **Summary:** This proposal authorizes [specific mechanism from above — e.g.
> "redirecting protocol fees to treasury reserves for [duration]" or "a strategic
> funding round on the following terms"].
>
> **Context:** Treasury gap of $[confirmed figure] following the incident, after
> [compensation plan amount, if applicable] was allocated per the compensation
> proposal in `recovery/compensation.md`.
>
> **What a YES vote authorizes:** [specific mechanism and duration/terms].
>
> **Reporting commitment:** [how and how often progress against this plan will be
> reported back to the DAO — name a cadence, not just "regular updates"].

---

## 3. Trust Rebuilding Framework
<!-- #TRUST_REBUILDING -->

This is a sustained effort, not a single announcement, and spans all three submodules —
it lives here rather than in any one of them. Structure it across three phases:

### Phase 1 — Immediate (days)
- Full, honest postmortem published (handoff to `postmortem.md`) — the single
  highest-leverage trust action available; rushing it costs more than the extra day.
- Compensation plan (`recovery/compensation.md`) communicated with real numbers and
  timelines, not placeholders.
- Visible, owned acknowledgment of what should have been caught earlier — no
  deflecting onto auditors, users, or "the nature of DeFi."

### Phase 2 — Near-term (weeks)
- Independent audit or review of the fix, published once complete.
- Process changes from the postmortem actually implemented and reported on — not just
  promised once and forgotten.
- Regular updates even with nothing dramatic to report — silence after the initial
  comms reads as avoidance.

### Phase 3 — Ongoing (months)
- Track and publish security posture improvements (bug bounty, audits, monitoring) as
  ongoing proof, not a one-time claim.
- Re-engage partners/integrators warned during containment — confirm trust is actually
  rebuilt, don't assume it from time passing alone.
- Watch for recurrence of the same root-cause pattern elsewhere in the codebase, on a
  longer timeline than forensics' initial parallel-risk check covered.

**Cross-cutting rule for all three phases:** every commitment made in Phase 1 must
actually be followed through and visibly closed out — an unmet Phase 1 promise discovered
later undoes the trust gained from the rest of the framework.

---

## Handoff

Once compensation, relaunch (if applicable), treasury, and migration (if applicable)
plans are decided across the relevant submodules: hand the confirmed details to
`communications.md` to replace placeholders in pending templates, and to `postmortem.md`
to document as the remediation section of the final report. This file's planning
continues into Phase 2/3 of → Trust Rebuilding Framework long after the incident itself
is formally closed.
