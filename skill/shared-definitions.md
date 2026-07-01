# Shared Definitions

<!-- ID: SHARED_DEFINITIONS -->
<!-- ANCHORS:
SEVERITY
ACTIVE_STATUS
TREASURY_EXPOSURE
USER_IMPACT
INCIDENT_COMMANDER
-->

Canonical definitions referenced across this skill, kept in one place so they stay
consistent as the skill evolves. This file defines terms only — it does not contain
routing logic, response steps, or file-specific consequences. Each consuming file
keeps its own logic for *what to do* with a given severity, status, or role; this file
only fixes *what the term means*.

This file is not loaded as a standalone step in any workflow — it's a reference other
files point to. Treat a pointer like `→ shared-definitions.md → Severity` the same way
you'd treat an inline definition: read it, apply it, continue in the file that sent you
here.

---

## Severity
<!-- #SEVERITY -->

The canonical SEV-1 through SEV-4 criteria. This is the single source of truth for what
each severity level means — no other file restates this table; they reference it by
anchor and add only their own file-specific consequence.

| Severity | Funds in motion | Exposure | Exploit path |
|---|---|---|---|
| **SEV-1 — Critical** | Actively draining now | >$1M, or unknown and growing | Open/repeatable |
| **SEV-2 — High** | Stopped, but could resume | $10k–$1M | Confirmed exploitable, not yet patched |
| **SEV-3 — Moderate** | Stopped | <$10k | Suspected, unconfirmed, or already mitigated |
| **SEV-4 — Informational** | None confirmed | $0 confirmed loss | Theoretical / reported by a third party, untested |

**Unknown exposure defaults to SEV-1 until disproven** — see `rules/emergency-rules.md`
Rule 5. Severity is independent of exploit type; assess both, and use whichever is
worse if signals conflict.

What each file does with this varies by purpose — `exploit-triage.md` uses it to decide
containment timing, `SKILL.md` uses it to decide file-loading order, `communications.md`
uses it to set disclosure posture and timing. See each file directly for its specific
consequence table; this entry is the only place the criteria themselves are defined.

---

## Active Status
<!-- #ACTIVE_STATUS -->

The three-state label used throughout this skill to describe whether an exploit is
still in motion. Defined fully in `exploit-triage.md` → Active vs. Inactive
Determination, which is the authoritative source.

- **ACTIVE** — funds are moving right now; new suspicious transactions in the last 1–2
  minutes, attacker wallet balance still increasing, protocol balance still dropping.
- **PAUSED BUT EXPLOITABLE** — no current fund movement, but the vulnerable instruction
  is still live and could be exploited again by the same or a copycat attacker.
- **INACTIVE, PATH CLOSED** — no current fund movement and the exploit path has been
  closed (patched, paused, or otherwise no longer callable).

**"Inactive" never means "safe"** unless the path is also confirmed closed — see
`rules/emergency-rules.md` Rule 5. `containment.md` and the incident commander key
their urgency directly off this label.

---

## Treasury Exposure
<!-- #TREASURY_EXPOSURE -->

A binary determination made in `SKILL.md` Axis 4: is the treasury or any
multisig-controlled funds directly at risk or already affected by this incident?

- **Yes** — `multisig-coordination.md` loads immediately, regardless of severity.
  Recovery actions (pausing, migrating, clawing back) require signer quorum, so this
  coordination is needed no matter how small the exposure.
- **No** — isolated to a single pool/vault not treasury-controlled.
  `multisig-coordination.md` stays unloaded unless containment actions later require an
  authority only the treasury multisig holds.

See `SKILL.md` Axis 4 for the full routing logic this determination feeds into.

---

## User Impact
<!-- #USER_IMPACT -->

A binary determination made in `SKILL.md` Axis 5: are end users' funds or positions
directly affected, or is this contained to protocol-owned funds?

- **Yes, end users affected** — `communications.md` loads early, in parallel with
  containment. User-facing harm raises urgency on disclosure timing and support flow.
- **No, protocol-owned funds only** — `communications.md` can wait until after
  containment is confirmed; internal/investor comms only for now.

See `SKILL.md` Axis 5 for the full routing logic this determination feeds into.

---

## Incident Commander
<!-- #INCIDENT_COMMANDER -->

The orchestrating role defined fully in `agents/incident-commander.md`, which is the
authoritative source for its operating principles, coordination loop, and delegation
map. In short: the incident commander is loaded for any SEV-1/SEV-2 incident, or
whenever more than two skill reference files are active at once. It does not perform
deep technical work itself — it sequences and delegates to the relevant `skill/` files
and `agents/forensic-agent.md`, reconciles their output, and is the single point of
contact the user experiences during an active incident.

Every file in this skill that hands off to "the incident commander" is referring to
this role — see `agents/incident-commander.md` directly for how it actually operates.

---

## How to Reference This File

When a file needs one of these terms, point to it by anchor rather than restating the
definition:

```
→ shared-definitions.md → Severity
→ shared-definitions.md → Active Status
→ shared-definitions.md → Treasury Exposure
→ shared-definitions.md → User Impact
→ shared-definitions.md → Incident Commander
```

This file is additive: it doesn't replace the authoritative source files named above
(`exploit-triage.md`, `SKILL.md`, `agents/incident-commander.md`) — those remain where
the full routing logic and operating detail live. This file exists so a quick
definition lookup doesn't require opening a larger file to find one paragraph.
