# Scenario: Compromised Admin Key

<!-- ID: EXAMPLE_COMPROMISED_ADMIN -->

A walkthrough of how this skill's files interact for a specific, common Solana exploit
type. This file is illustrative — it validates that the routing, anchors, and ownership
boundaries across the skill produce a coherent response, not a real incident record.
Every step below names the actual file and anchor it would invoke.

---

## Trigger

A team member's laptop is compromised via a social-engineering attack (a fake job offer
with malware), giving the attacker access to a single signer's key in the protocol's
3-of-5 treasury multisig. The attacker doesn't yet have quorum, but is observed
attempting to reach other signers under a pretext, apparently trying to get a second
signature on a treasury-draining transaction.

## Triage Path

`commands/start-incident.md` opens the log. This scenario matches `exploit-triage.md` →
Exploit Type Classification's "admin/upgrade authority executed something the team
didn't do" row only partially — no transaction has executed yet, but the precursor
behavior (a compromised signer, suspicious outreach to other signers) is itself the
incident. → Severity Determination: no funds moved yet, but treasury exposure is total
if quorum is reached — per `rules/emergency-rules.md` Rule 5, this defaults to SEV-1
given unknown/growing risk rather than waiting for an actual drain to confirm severity.
→ Active vs. Inactive Determination: ACTIVE in the sense that the attacker is actively
working toward quorum right now, even though no on-chain transaction exists yet — the
"exploit" here is social rather than purely on-chain, and triage treats it with the
same urgency.

## Containment Path

`containment.md` → Authority Revocation is the central lever here, and the
**rotate, don't revoke** distinction matters more in this scenario than almost any
other: the compromised signer needs to be rotated out of the multisig immediately,
replaced with a fresh, uncompromised key — revoking the multisig's authority entirely
would be both unnecessary and would foreclose the team's own ability to act. →
Emergency Escalation Tree's Tier 1 applies directly: signers get paged immediately, and
because this involves a likely-ongoing social-engineering attempt, signers are also
warned explicitly not to trust unexpected outreach from "other signers" until the
compromised key is confirmed rotated out — `multisig-coordination.md`'s fallback
section's identity-verification guidance (video call or code word) becomes directly
relevant for any signer contacted during this window.

## Multisig Path

This is the one scenario where the multisig process itself is the attack surface, not
just the execution mechanism. `multisig-coordination.md` → Emergency Signer Order pages
all signers in parallel, but with an added instruction (carried in the
`communications/internal.md` → Multisig Signers page) to independently verify any
request claiming to be from another signer before acting on it. → Fallback Signer
Strategy's guidance against improvising a reduced-quorum bypass is especially load-
bearing here — the entire point of needing quorum is defeated if pressure to "move
fast" leads the remaining signers to skip verifying each other's identity.

## Forensics Path

`forensics/evidence.md` preserves the compromised signer's recent activity, the
suspicious outreach messages to other signers (where available), and the device
compromise indicators if the team can access them — without waiting for an on-chain
transaction, since the evidence here is largely off-chain. `forensics/chain-
analysis.md` confirms no exploit transaction has actually executed. `forensics/
attacker-tracing.md` is largely not invoked in its on-chain form here — there's no
attacker wallet to trace yet — but its external dependency review concept (carried into
`postmortem.md` later) applies to the compromised signer's personal device security
practices as a contributing factor.

## Recovery Path

Because no funds were actually lost, `recovery/compensation.md` is not invoked.
`recovery/relaunch.md` and `recovery/migration.md` are not invoked — no program was
paused or needs replacement. `recovery.md`'s router-level Treasury Rebuilding and Trust
Rebuilding Framework sections still apply in a lighter form: Trust Rebuilding's Phase 1
("visible, owned acknowledgment of what should have been caught earlier") covers the
signer security practices that allowed the compromise, even with zero financial loss.

## Postmortem Outcome

`postmortem.md` records this as a near-miss rather than a financial-loss incident — the
Losses Incurred section states explicitly that confirmed loss is $0, rather than
omitting the section. The Responsibility Matrix shows signer security training as an
ownership gap. Lessons Learned includes a checkable commitment: hardware-key signing
and mandatory identity verification protocol for any signer-to-signer request during an
active incident, with a stated rollout date — directly addressing the specific gap this
scenario exposed in `multisig-coordination.md`'s fallback assumptions.
