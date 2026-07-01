# Postmortem

<!-- ID: POSTMORTEM -->
<!-- ANCHORS:
SUMMARY
INCIDENT_TIMELINE
ROOT_CAUSE_ANALYSIS
RESPONSIBILITY_MATRIX
WHAT_WENT_WELL
LOSSES_INCURRED
FIXES_IMPLEMENTED
LESSONS_LEARNED
OPEN_FOLLOWUPS
-->

Loaded once the incident is declared closed — containment confirmed holding, forensics
compiled, and recovery decisions made (even if recovery execution is still ongoing in
Phase 2/3 of `recovery.md`'s trust framework). This file's job is to produce the
structured after-action report, typically for both internal use and public publication.
It compiles what every other file already established — it should not re-investigate or
re-decide anything; it assembles and presents.

Usually triggered via `commands/generate-postmortem.md`, which supplies this file with
the accumulated incident log (triage findings, containment actions, forensics record,
recovery decisions) to compile from.

**Standard for everything in this report: cite the source.** Every fact traces back to a
specific file's output — a transaction signature from `forensics.md`, an action timestamp
from `containment.md`'s log, a decision from `recovery.md`. If something can't be traced
to a confirmed source, mark it explicitly as unconfirmed or omit it — a postmortem with an
unverified claim that later turns out wrong does more damage than a postmortem that's
honest about what's still unknown.

---

## Report Structure

### 1. Summary (lead with this, 3–5 sentences max)
<!-- #SUMMARY -->

One paragraph covering: what happened, when, what was the impact, what's the current
status, and where to find the full detail below. This is what most readers actually
absorb — the rest of the report supports and substantiates it, but shouldn't be required
reading to get the basic facts.

### 2. Incident Timeline
<!-- #INCIDENT_TIMELINE -->

Pull directly from the incident log built across `exploit-triage.md`'s declaration,
`containment.md`'s actions, and `forensics.md`'s transaction mapping. Present
chronologically, with timestamps in UTC, structured as:

```
[Timestamp] — [Event]

Example:
14:02 UTC — First anomalous transaction detected (tx: [signature])
14:06 UTC — Internal alert triggered / incident declared
14:09 UTC — Incident commander assigned, multisig signers paged
14:14 UTC — Containment action executed: [specific action] (tx: [signature])
14:15 UTC — Exploit path confirmed closed
14:30 UTC — Forensics investigation begins
16:45 UTC — Public holding statement published
[date] — Full root cause confirmed
[date] — Fix deployed / relaunch (if applicable)
[date] — Compensation plan finalized
```

Include the time between detection and first action, and between first action and full
containment — these two intervals matter most to readers assessing the team's response
quality, and should be stated explicitly rather than left for the reader to calculate.

Distinguish clearly between **when the exploit occurred** and **when it was detected** —
detection latency is itself a finding worth surfacing, not hiding inside a single
combined timestamp.

### 3. Root Cause Analysis
<!-- #ROOT_CAUSE_ANALYSIS -->

Pull from `forensics/chain-analysis.md`'s confirmed classification
(→ Exploit Transaction Mapping) — this should be the *verified* root cause, not the
initial triage guess, though it's worth noting briefly if the two differed and why.

Structure as:

- **What the vulnerability was**, described precisely (e.g. "a missing owner check on
  the vault account allowed an attacker to substitute a malicious account of the same
  shape" rather than a vague "a bug in the smart contract").
- **How it was introduced** — when the vulnerable code was deployed, and if known,
  whether it predated the last audit, was introduced after one, or was never audited.
- **How it was exploited**, referencing the actual transaction sequence from
  `forensics/chain-analysis.md` → Exploit Transaction Mapping — the specific
  instruction calls and accounts involved.
- **Why it wasn't caught earlier** — by code review, audit, or monitoring. This is
  often the hardest part to write honestly, and the most valuable part for readers.
  Avoid deflecting onto "the auditor missed it" as a complete explanation — name the
  process gap (e.g. "this code path was added after the last audit and not re-reviewed")
  rather than just the missed instance.
- **Contributing factors**, if any — e.g. a rushed deployment timeline, an
  unconventional account structure that wasn't covered by standard audit checklists,
  insufficient monitoring on this specific vault.
- **External dependency review** — did anything outside the protocol's own code
  contribute to the incident or to its severity? Check explicitly rather than assuming
  the root cause is fully internal:
  - **Oracle providers** — was a price feed stale, manipulable, or did it behave outside
    its documented guarantees?
  - **Bridges** — if cross-chain, did a bridge's message verification behave as
    documented, or did the incident exploit a gap in that guarantee?
  - **RPC providers** — did an RPC provider's behavior (rate limiting, stale state,
    an outage) affect detection speed or containment execution?
  - **Multisig tooling** — did the multisig platform itself behave correctly, or did a
    tooling issue contribute to delayed signer coordination (per
    `multisig-coordination.md`'s fallback section, if invoked)?

  If an external dependency contributed, name it specifically rather than folding it
  into a generic "contributing factors" note — this distinction matters for whether the
  fix is something the team controls directly or requires a vendor/ecosystem-level
  conversation, and it matters for whether the same exposure exists elsewhere in the
  stack.

### 4. Responsibility Matrix
<!-- #RESPONSIBILITY_MATRIX -->

A short table showing who owned each phase of the response — not for blame, but because
an honest accountability record is part of what makes the rest of the report credible,
and because gaps in ownership (a phase nobody clearly owned) are themselves a finding for
Lessons Learned.

| Phase | Owner(s) | Notes |
|---|---|---|
| Detection | [who/what first noticed] | [monitoring system, community report, internal team] |
| Containment | [who executed the contained action] | [reference the specific action and timestamp] |
| Signer coordination | [who acted as multisig coordination lead] | [note if fallback per `multisig-coordination.md` was needed] |
| Communications | [who drafted/approved public and internal messaging] | [note if `communications.md`'s sequencing held or needed improvisation] |
| Recovery | [who owned compensation/relaunch/treasury/migration decisions] | [note if a governance vote was required — see the relevant governance proposal template in `recovery.md`, `recovery/compensation.md`, or `recovery/migration.md`] |

Leave any cell blank rather than guessing if ownership genuinely wasn't clearly assigned
during the incident — an honest blank is itself a finding, and a confident but inaccurate
name is worse than no answer.

### 5. What Went Well
<!-- #WHAT_WENT_WELL -->

A postmortem that only catalogs failures gives an inaccurate picture and, over many
incidents, trains a team to associate this process with blame rather than improvement.
This section is mandatory, not optional padding — pull from the same incident log used
for the rest of the report, with the same sourcing standard.

Cover, where applicable and genuinely true (don't manufacture praise to balance the
report — an empty or thin section here is itself honest information):
- **Fast detection**, if detection latency (per → Incident Timeline) was genuinely
  short relative to the incident type.
- **Effective containment**, if the exploit path was closed quickly and cleanly, citing
  the specific action and the time-to-containment figure.
- **Successful signer mobilization**, if multisig quorum was reached quickly without
  needing fallback — name the actual time-to-quorum if it's a genuine strength.
- **Accurate public communications**, if `communications.md`'s sequencing and figures
  held up without needing correction or walk-back — this is worth naming explicitly
  since inaccurate or reversed public statements are one of the most common and most
  damaging incident-response failures industry-wide.

If a phase has both a strength and a related lesson (e.g. "containment was fast" and
"but only because someone happened to be online" — a process gap, not a process
strength), capture both — in this section and in Lessons Learned respectively — rather
than letting the positive framing erase the underlying risk.

### 6. Losses Incurred
<!-- #LOSSES_INCURRED -->

Pull confirmed figures from `forensics/attacker-tracing.md` → Affected Vault / Account
Tracing and `recovery/compensation.md` → User Compensation Planning — never restate a
triage-stage estimate here once a confirmed figure exists.

- **Total amount lost**, in the asset(s) lost and in a reference currency, with the
  exchange rate/timestamp used for the conversion noted.
- **Breakdown: protocol-owned vs. user-owned losses**, stated separately and clearly —
  this distinction was established in `recovery.md` and should carry through unchanged.
- **Number of affected accounts/users**, if known and if disclosing this doesn't
  itself create privacy issues (aggregate count, not individual identification).
- **Funds recovered, if any** — through forensics-led tracing, negotiation, or
  insurance/backstop claims — stated as a reduction against the gross loss figure, with
  the recovery mechanism named.
- **Net loss after recovery efforts**, as the headline number if recovery efforts have
  concluded; if still ongoing, state the gross figure and that recovery is in progress
  with a link to where updates will be posted.

### 7. Fixes Implemented
<!-- #FIXES_IMPLEMENTED -->

Pull from `recovery/relaunch.md` → Protocol Relaunch Strategy (relaunch readiness) and
`recovery/migration.md` → Migration Planning, plus any containment actions from
`containment.md` that became permanent rather than temporary.

- **Immediate fix**: the specific code/configuration change that closed the exploited
  path — described precisely enough that a technical reader could understand what
  changed, without necessarily publishing exploit-enabling implementation detail if the
  same pattern could still be replicated elsewhere before other protocols have patched.
- **Related fixes**: any other instance of the same vulnerability class found and fixed
  elsewhere in the codebase during forensics' parallel-risk check.
- **Structural changes**: any authority/signer setup changes, monitoring additions, or
  migration completed as part of recovery — referencing `recovery.md`'s decisions.
- **Verification**: how the fix was confirmed to work — internal testing, external
  audit, or both — and whether that verification is complete or still in progress at
  time of publication.

### 8. Lessons Learned
<!-- #LESSONS_LEARNED -->

This section should produce specific, falsifiable commitments — not generic statements
like "we will improve our security practices." Each lesson should pair an honest
diagnosis with a concrete, checkable action.

Structure each lesson as:

```
Lesson: [what we learned]
Why it happened: [specific contributing factor, not a vague root cause restatement]
What we're changing: [concrete action — a process, a tool, a policy]
How we'll know it worked: [a checkable signal — e.g. "all new vault-touching code
  requires a second engineer's sign-off before merge" rather than "we'll be more careful"]
```

Cover, where applicable:
- **Detection**: was the incident caught fast enough? If not, what monitoring/alerting
  change addresses that specific gap?
- **Response process**: did this skill's own workflow (triage → containment → multisig →
  forensics → recovery) work as intended? Note any step that was slower or more
  confused than it should have been — this feeds back into improving the process itself,
  not just the code.
- **Authority/key management**: if signer setup, key rotation, or quorum reachability was
  a friction point (per `multisig-coordination.md`'s fallback section), name it directly.
- **Audit/review process**: if the vulnerability existed in code that was previously
  audited, what does that mean for how audits are scoped or how often re-review happens
  on changed code.
- **Communication**: did the sequencing and templates in `communications.md` hold up
  under real conditions, or did something need to be improvised that should be
  templated for next time.

### 9. Open Follow-ups
<!-- #OPEN_FOLLOWUPS -->

A final section listing anything genuinely unresolved at time of publication — this is
what keeps the report honest if it has to be published before everything is fully
closed out (per `generate-postmortem.md`'s draft exception), and what gives readers a
way to track accountability after the report itself is no longer being actively updated.

List each open item with what it is, who owns it, and where updates will be posted —
never leave an item without an owner or a stated tracking location:

```
Open: [what's unresolved]
Owner: [who's tracking this]
Update location: [where progress will be reported — a status page, a follow-up post,
  a specific governance thread]
```

Common categories, where applicable:
- **Pending audit** — if the fix was deployed before independent review completed,
  state the audit's expected completion and where the result will be published.
- **Ongoing fund tracing** — if forensics' wallet tracing (including the cross-chain
  branch, if invoked) is still active, state current status and that updates will
  follow as new information is confirmed.
- **Incomplete migration** — if a migration window (per `recovery.md`
  → Migration Planning) is still open, state the close date and what happens to
  unclaimed positions after it.
- **Unresolved insurance/backstop claim** — if a claim referenced in `recovery.md`
  → User Compensation Planning's insurance subsection is still pending, state expected
  timeline and that the compensation figures in this report may be revised once it
  resolves.

If there are genuinely no open items, state that explicitly rather than omitting the
section — an explicit "nothing outstanding as of publication" is a meaningful claim a
reader can hold the team to, not just an empty section.

---

## Publication Notes

- **Internal version vs. public version may differ** in technical depth — it's
  reasonable to publish a public version that omits implementation-level exploit detail
  that could enable replication elsewhere, while keeping a fuller internal version for
  the team and, if relevant, auditors or investors under NDA. State plainly if the
  published version has been intentionally limited in this way, rather than letting
  readers assume it's the complete record.
- **Don't publish before fixes are actually live.** A postmortem describing a fix that
  hasn't shipped yet invites exactly the kind of follow-on attack the limited-detail
  practice above is meant to prevent.
- **This report is the primary deliverable of Phase 1** in `recovery.md`'s trust
  rebuilding framework — treat its quality and honesty as the highest-leverage single
  action available post-incident, and don't let time pressure compress it below that
  standard.

## Handoff

Once published, this file's active role ends — `recovery.md`'s Phase 2/3 trust-rebuilding
work continues independently, and any commitments made in the Lessons Learned section
should be tracked to completion outside this skill (e.g. in the team's normal engineering
process), not re-opened here unless a related incident recurs.
