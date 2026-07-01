# Communications

<!-- ID: COMMS -->
<!-- ANCHORS:
DISCLOSURE_POSTURE
-->

Loaded when user impact is confirmed (Axis 5 in `SKILL.md`), or once containment is
underway and a holding statement is needed. This file is the **router** for
communications — it holds the shared disclosure-posture logic and points to the
submodule that covers the audience you actually need. It does not contain templates
itself; those live in the submodules below.

**This is a drafting system only.** Every template across every submodule is a starting
point for the human team to edit and approve — disclosure itself is gated by
`rules/emergency-rules.md` and requires human sign-off before anything is published.

---

## 1. Severity-Based Disclosure Posture
<!-- #DISCLOSURE_POSTURE -->

Severity criteria are canonical in → shared-definitions.md → Severity. This table maps
each level to disclosure posture — the posture mapping itself, not the criteria, is
what's specific to communications.

| Severity | Public posture | Timing |
|---|---|---|
| SEV-1 (Critical, active) | Immediate minimal warning ("don't interact, we're investigating") within minutes; full statement follows once contained | Warning: ASAP. Full statement: after containment confirmed, typically 1–6 hrs |
| SEV-2 (High, contained) | Public statement once root cause and exposure are reasonably understood | Within hours, not minutes — accuracy over speed once funds are no longer actively at risk |
| SEV-3 (Moderate) | Lower-key disclosure; may be a single thread or status page note | Within 24 hrs, or per internal policy |
| SEV-4 (Informational, no confirmed loss) | Often no public statement needed unless externally reported first | Case by case — escalate to comms lead if uncertain |

Never promise a timeline, a dollar figure, or a remediation plan in any template across
any submodule before it's actually confirmed — every template includes a placeholder
rather than a guess for any unconfirmed figure.

---

## 2. Submodule Routing

Communications splits by audience into three submodules. Load only what the current
audience and sequencing step require — don't load all three by default.

| Audience | Submodule | Covers |
|---|---|---|
| Multisig signers, investors, exchanges, press | `communications/internal.md` | Sequencing principle (full detail), signer pages, investor updates, exchange coordination, media response |
| End users, X/Twitter, Discord, Telegram | `communications/public.md` | User notices, public thread templates, Discord/Telegram announcements, moderator instructions, phishing warnings |
| Ecosystem partners and integrators | `communications/partners.md` | Partner alerts, integrator pause notices, dependency warnings |

**Sequencing reminder:** the default order is multisig signers → internal team →
partners → investors → public, with an exception allowing a minimal public warning to
jump ahead if active harm to uninformed users is in progress. Full detail and the
exception's exact wording live in `communications/internal.md` → Sequencing Principle —
this file states the order only so the routing table above makes sense without opening
a submodule first.

---

## Handoff

Once the relevant submodule(s) have drafted and sent initial messages for human
review/approval, communications' job is done for the acute phase. Recurring updates
follow the same templates at reduced frequency. The full incident report referenced in
several templates is produced by `postmortem.md`, not here — don't draft that report
prematurely while the incident is still active.
