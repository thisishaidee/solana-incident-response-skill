---
command: start-incident
description: Initializes a new Solana security incident — runs Step 0 stabilization, executes the Axis 1–5 classification from SKILL.md, opens the incident log, and loads the correct initial set of skill files and agents based on the resulting type and severity. This is the entry point for nearly every real invocation of this skill; most incidents should begin here rather than being routed in ad hoc.
triggers:
  - "/start-incident"
  - "we're being exploited"
  - "we think we're under attack"
  - "start an incident"
  - "declare an incident"
  - any first message reporting a live or suspected Solana security event
invokes:
  - skill/exploit-triage.md (Step 0 + Axis 1–2 classification)
  - rules/emergency-rules.md (loaded immediately, unconditionally)
  - agents/incident-commander.md (if resulting severity is SEV-1/SEV-2)
produces: an incident log object, used by every subsequent file in this skill
---

# Command: start-incident

## Purpose

This command exists so that incident initialization is consistent every time, instead of
improvised per conversation. Run it the moment a live or suspected security event is
reported — don't wait for the user to ask for "the process"; if their message matches
the trigger conditions above, run this command proactively.

## Execution Sequence

Run these steps in order. Do not skip ahead to containment or any other skill file
before this sequence completes — this command's entire purpose is to make sure nothing
downstream starts on an unclassified, unlogged incident.

### Step 1 — Open the Incident Log

Before anything else, establish a running log that every subsequent file/agent will
read from and write to. At minimum, capture:

```
INCIDENT LOG — opened [timestamp, UTC]

Reported by: [who raised this / how it was noticed]
Initial report (verbatim or summarized): [what the user said]
Status: OPENING
```

This log is the shared source of truth referenced throughout this skill — `forensics.md`,
`postmortem.md`, and `agents/incident-commander.md` all assume it exists and is kept
current. If a log already exists from an earlier point in this conversation, append to
it rather than starting a new one.

### Step 2 — Load Emergency Rules

Load `rules/emergency-rules.md` immediately and unconditionally, regardless of what
type or severity this turns out to be. These constraints apply for the duration of the
incident and must be active before any other action is taken or recommended.

### Step 3 — Run Step 0 Stabilization

Pull directly from `skill/exploit-triage.md` Step 0. Give the user these three actions
immediately, before classification, if not already done:

1. Do not panic-publish — no public statement yet.
2. Preserve evidence — don't let anyone clear logs, close terminals, or rotate keys yet.
3. Get emergency signers reachable now, in parallel with everything else.

Log whichever of these the user confirms is already in motion or newly started.

### Step 4 — Run Classification (Axis 1–5)

Work through `SKILL.md`'s five axes, using `skill/exploit-triage.md`'s classification,
severity, and active/inactive sections for the technical detail. Ask only what hasn't
already been stated in the user's initial report — re-asking known information wastes
the time this command exists to save.

```
Axis 1 — Type of incident       → skill/exploit-triage.md → Exploit Type Classification
Axis 2 — Severity               → skill/exploit-triage.md → Severity Determination
Axis 3 — Protocol type          → SKILL.md Axis 3 table
Axis 4 — Treasury exposure      → SKILL.md Axis 4
Axis 5 — User impact            → SKILL.md Axis 5
```

Also resolve active vs. inactive status per `skill/exploit-triage.md` → Active vs.
Inactive Determination — this is required for routing, not optional context.

Log the outcome of each axis as it's confirmed:

```
CLASSIFICATION (as of [timestamp]):
Type: [confirmed type]
Severity: [SEV-1 / SEV-2 / SEV-3 / SEV-4]
Active status: [ACTIVE / PAUSED BUT EXPLOITABLE / INACTIVE, PATH CLOSED]
Protocol type: [type]
Treasury exposure: [yes/no]
User impact: [yes/no]
```

### Step 5 — Load Initial File Set

Based on the classification above, load files per `SKILL.md`'s progressive loading
summary and routing tables — do not load the full directory regardless of severity.

| Result of Step 4 | Load now |
|---|---|
| SEV-1 or SEV-2 | `agents/incident-commander.md` (assume command from here forward) |
| Type unclear after initial questions | `skill/exploit-triage.md` (continue classification) |
| Active or paused-but-exploitable, type confirmed | `skill/containment.md` |
| Treasury exposure = yes | `skill/multisig-coordination.md`, regardless of severity |
| User impact = yes | `skill/communications.md` |
| SEV-3/4, no treasury exposure | `skill/exploit-triage.md` only, for now |

Multiple rows can apply simultaneously — load all that apply, in parallel, per
`SKILL.md`'s instruction that containment, multisig coordination, and communications
can run concurrently once their trigger conditions are met.

### Step 6 — Produce the Incident Open Summary

Close out this command with a single clear summary for the user — this is the first
real status report of the incident, and should use the same format
`agents/incident-commander.md` uses for all subsequent updates if one was loaded:

```
INCIDENT OPENED — [SEV-X] — [ACTIVE / CONTAINED / INVESTIGATING]

Classification: [type], [protocol type]
Exposure: [treasury: yes/no] [users: yes/no]
Stabilization: [which Step 0 actions are confirmed underway]

Now loading: [files/agents loaded per Step 5]

Needs from you right now: [specific next action, or "nothing yet — proceeding with X"]
```

## Notes

- If at any point classification reveals this is **not** an active or recent incident
  (e.g. a hypothetical question, a routine audit request), say so and exit this command
  — redirect to a security-audit skill or answer directly rather than continuing an
  incident workflow that doesn't apply.
- This command can be re-run mid-incident if a second, unrelated incident is reported
  in the same conversation — open a second, clearly separated incident log rather than
  merging two unrelated events into one classification.
- Every subsequent file in this skill assumes Steps 1–4 have already happened. If a user
  jumps straight to "load forensics.md" without ever classifying, run this command first
  rather than proceeding on an unclassified incident.
