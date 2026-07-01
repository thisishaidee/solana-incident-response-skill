# Scenario: Oracle Manipulation

<!-- ID: EXAMPLE_ORACLE_MANIPULATION -->

A walkthrough of how this skill's files interact for a specific, common Solana exploit
type. This file is illustrative — it validates that the routing, anchors, and ownership
boundaries across the skill produce a coherent response, not a real incident record.
Every step below names the actual file and anchor it would invoke.

---

## Trigger

A lending protocol's liquidation engine reads price from a single on-chain oracle
account with no staleness or deviation check. An attacker takes a large flash-loan-style
position, moves the price on a thin venue the oracle sources from, triggers a string of
liquidations at the manipulated price, and extracts the difference. TVL drops sharply in
under a minute; the liquidation transactions look superficially legitimate.

## Triage Path

`commands/start-incident.md` runs first, opening the incident log and Step 0
stabilization. `exploit-triage.md` → Exploit Type Classification matches the symptom
("large trade size suddenly profitable that shouldn't be") to "arithmetic exploit or
oracle manipulation." → Severity Determination assesses: funds were extracted via
legitimate-looking liquidations rather than an ongoing drain, but the oracle dependency
is still live and could be hit again — per `rules/emergency-rules.md` Rule 5, this
defaults to SEV-1 until exposure is confirmed bounded. → Active vs. Inactive
Determination: PAUSED BUT EXPLOITABLE — the liquidation path itself isn't broken, the
price input feeding it is, and that input is still unvalidated.

## Containment Path

`containment.md` → Contract (Program) Pausing: check whether the lending market has a
pause instruction for liquidations specifically. If yes, pause liquidations only — not
deposits/withdrawals — and verify on-chain that the flag is set, per the section's
written caution against assuming partial pauses cover more than they do. If the program
has no liquidation-specific pause, → Frontend Shutdown removes the path for new
positions while a patch (adding a staleness/deviation check) is prepared. → Risk
Containment Logic's recurring check applies here directly: pausing liquidations stops
further extraction but may leave under-collateralized positions unresolved — that
tradeoff gets stated explicitly, not silently accepted.

## Multisig Path

Since the pause instruction is multisig-controlled, `multisig-coordination.md` →
Emergency Signer Order pages all signers in parallel. The transaction message itself
comes from `communications/internal.md` → Multisig Signers, not from this file —
ownership boundary held. Quorum reached within the cadence window defined in →
Signer Communication Flow; on-chain confirmation follows before reporting "contained."

## Forensics Path

`forensics/evidence.md` snapshots the oracle account's price history and the
liquidation transactions before anything is touched further. `forensics/chain-
analysis.md` → Known Exploit Pattern Matching confirms the match against "Oracle
manipulation" in the pattern table — comparing the price used at execution time against
other venues' prices at the same slot, exactly as that table specifies.
`forensics/attacker-tracing.md` traces the attacker's profit wallet; no bridge activity
found, so the cross-chain branch isn't invoked. Exposure is quantified precisely,
distinguishing user-owned liquidated collateral from protocol-owned bad debt.

## Recovery Path

`recovery/compensation.md` evaluates whether liquidated users can be made whole from
treasury reserves (pro-rata, per the compensation structure table) — tax flags raised
per § 1.3 before anything is committed publicly. `recovery/relaunch.md` requires the
oracle fix (staleness + deviation check, independently reviewed) before liquidations
reopen, starting at Tier B per the risk tiers. `recovery/migration.md` is not invoked —
this was a patch-in-place fix, no program ID change needed.

## Postmortem Outcome

`postmortem.md` records the confirmed root cause (single-source oracle with no
deviation check), the responsibility matrix showing which team owned the original
oracle integration, a "What Went Well" entry noting fast detection via TVL monitoring,
and an Open Follow-ups entry for the pending independent audit of the new staleness
check before Tier A relaunch is considered.
