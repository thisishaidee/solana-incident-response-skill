---
command: generate-postmortem
description: Compiles a complete incident postmortem report once an incident has reached closure — containment confirmed holding, forensics compiled, and recovery decisions made per recovery.md. Pulls the accumulated incident log (opened by start-incident.md, updated throughout by every skill file and agent involved) and assembles it into the structured report defined in skill/postmortem.md. Does not investigate, decide, or re-derive anything new — this command is a compiler, not an analyst.
triggers:
  - "/generate-postmortem"
  - "write the postmortem"
  - "we need a postmortem"
  - "incident is closed, write the report"
  - issued by agents/incident-commander.md automatically once recovery.md's compensation,
    relaunch, treasury, and migration decisions are finalized
invokes:
  - skill/postmortem.md (report structure and standards)
reads-from:
  - the incident log opened by commands/start-incident.md
  - skill/exploit-triage.md (initial classification, for comparison against confirmed findings)
  - skill/containment.md (action log and timestamps)
  - skill/multisig-coordination.md (signer response log, if fallback was used)
  - skill/forensics.md (confirmed transaction record, wallet tracing, exposure figures)
  - skill/recovery.md (compensation, relaunch, treasury, migration decisions)
  - agents/forensic-agent.md (any standalone findings reports issued during the incident)
produces: a complete postmortem document, internal and/or public version per Publication Notes in skill/postmortem.md
---

# Command: generate-postmortem

## Purpose

Most incidents end with someone needing a clean, structured writeup — for the team,
for investors, for users, or for public publication. This command exists so that report
never has to be reconstructed from scratch under time pressure; it assembles directly
from the incident log and the outputs every other file already produced.

## Preconditions — Check Before Running

Do not generate a postmortem if any of these are unmet. If one is missing, say so
explicitly and identify which file/step needs to complete first, rather than producing
a partial report that reads as final.

| Precondition | Source | If missing |
|---|---|---|
| Containment confirmed holding (exploit path closed) | `skill/containment.md` → Risk Containment Logic handoff | Incident is not closed — do not generate yet |
| Forensics record compiled, exposure confirmed | `skill/forensics.md` → Chain Analysis Workflow, Step 8 | Loss figures in the report would be unconfirmed — pause and complete forensics first |
| Recovery decisions made (compensation, relaunch readiness, treasury, migration as applicable) | `skill/recovery.md` compensation through migration planning sections | Fixes/compensation sections would be speculative — confirm with whoever owns recovery decisions before proceeding |
| Root cause classification confirmed (not just triage's initial guess) | `skill/forensics/chain-analysis.md` → Exploit Transaction Mapping, cross-checked against `skill/exploit-triage.md` | Root cause section would be unreliable — resolve any open discrepancy first |

**Exception:** a *draft* internal postmortem can be generated with sections explicitly
marked "pending" for anything still in progress, if the team needs an early working
document — state clearly at the top of the report that it is a draft and which sections
are provisional. Never present a draft with pending sections as the final or public version.

**Note on Open Follow-ups specifically:** unlike the four preconditions above, genuinely
unresolved items (a pending audit, ongoing fund tracing, an open migration window) do
not block generation — that's exactly what `skill/postmortem.md` → Open Follow-ups exists
to capture. The distinction is that the four preconditions above must be *true*, while
Open Follow-ups items must simply be *disclosed*. Don't confuse the two by either
blocking generation on an item that belongs in → Open Follow-ups, or by omitting a
genuinely open item to avoid looking incomplete.

## Execution Sequence

### Step 1 — Pull the Incident Log

Retrieve the full incident log opened by `commands/start-incident.md` and updated
throughout. This is the backbone the rest of this command annotates and structures —
don't re-ask the user for information already captured in the log.

### Step 2 — Verify Preconditions

Run through the table above. If any precondition is unmet, stop and report which one,
rather than proceeding and silently leaving gaps in the report.

### Step 3 — Compile Each Section per skill/postmortem.md

Work through `skill/postmortem.md`'s structure in order, sourcing each section as specified:

```
1. Summary               ← synthesized last, after all other sections are compiled
2. Incident Timeline     ← incident log timestamps + skill/containment.md action log
                            + skill/forensics/chain-analysis.md transaction mapping
3. Root Cause Analysis   ← skill/forensics/chain-analysis.md → Exploit Transaction
                            Mapping and → Known Exploit Pattern Matching (confirmed,
                            not triage-stage), including the external dependency review
4. Responsibility Matrix ← incident log ownership records per phase — leave blank
                            rather than guess where ownership wasn't clearly assigned
5. What Went Well        ← same incident log, same sourcing standard as failures;
                            do not omit or thin this out to save space
6. Losses Incurred       ← skill/forensics/attacker-tracing.md → Affected Vault /
                            Account Tracing + skill/recovery/compensation.md → User
                            Compensation Planning
7. Fixes Implemented     ← skill/recovery/relaunch.md → Protocol Relaunch Strategy and
                            skill/recovery/migration.md → Migration Planning + any
                            permanent containment actions from skill/containment.md
8. Lessons Learned       ← synthesized from process friction noted across every file
                            (e.g. multisig-coordination.md's fallback log if used,
                            communications.md sequencing notes, detection latency
                            from the timeline)
9. Open Follow-ups       ← anything still unresolved at compile time — pending audit,
                            ongoing fund tracing (including cross-chain per
                            forensics.md #CROSS_CHAIN_BRANCH), incomplete migration,
                            unresolved insurance/backstop claims per recovery.md's
                            insurance subsection under → User Compensation Planning
```

Apply `skill/postmortem.md`'s citation standard throughout: every fact traces to a
specific upstream source. If compiling reveals a gap — a figure was never confirmed, a
timestamp is missing — flag it rather than filling it with a plausible-sounding estimate.

### Step 4 — Reconcile Any Discrepancies

If the initial classification from `skill/exploit-triage.md` differs from the confirmed
root cause in `skill/forensics.md`, note this explicitly in the Root Cause Analysis
section of the report — a brief, honest note on why the initial read differed from the
confirmed finding is more credible than silently presenting only the final answer.

### Step 5 — Apply Lessons Learned Structure

For each lesson identified in the Lessons Learned compile step above (→ Lessons Learned),
enforce `skill/postmortem.md`'s required format — reject any lesson that doesn't include
a concrete action and a checkable success signal:

```
Lesson: [...]
Why it happened: [...]
What we're changing: [...]
How we'll know it worked: [...]
```

If a candidate lesson can't be filled into this structure with real specifics, that's a
sign it's not yet a usable lesson — flag it as "needs further team discussion" rather
than forcing a vague entry into the final report.

### Step 6 — Decide Internal vs. Public Version

Per `skill/postmortem.md`'s Publication Notes: ask whether this report is for internal
use, public publication, or both. If public, check whether any exploit implementation
detail in the Root Cause or Fixes Implemented sections should be omitted because the same
vulnerability pattern may still be unpatched elsewhere. If so, produce both versions and
state plainly that the public version has been intentionally limited.

### Step 7 — Final Check Before Output

Before returning the report, confirm:

- [ ] Every figure in Losses Incurred matches the confirmed figure from forensics/recovery,
      not a triage-stage estimate.
- [ ] No fix is described as complete if it hasn't actually shipped yet (per
      `skill/postmortem.md`'s "don't publish before fixes are live" rule).
- [ ] No compensation commitment is stated that wasn't actually finalized in
      `skill/recovery/compensation.md` → User Compensation Planning.
- [ ] Every Lessons Learned entry has all four required fields filled with specifics.
- [ ] If this is a public version, the limited-detail disclosure note is included if
      applicable.

## Output

Return the complete report formatted per `skill/postmortem.md`'s structure, leading with
the Summary even though it was compiled last. If both internal and public versions were
produced, present both clearly labeled and ask which the user wants to act on first
(e.g. publish, send to investors, file internally).

## Handoff

Once delivered, this command's role is complete. Any commitments inside the report — fix
verification still in progress, compensation claims process, Phase 2/3 trust-rebuilding
actions from `skill/recovery.md` — are tracked through the team's normal process outside
this skill, not re-invoked through this command again unless a related incident recurs
and a follow-up or amended postmortem is needed.
