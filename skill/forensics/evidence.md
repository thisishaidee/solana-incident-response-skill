# Forensics — Evidence Preservation

<!-- ID: FORENSICS_EVIDENCE -->
<!-- ANCHORS:
EVIDENCE_PRESERVATION
-->

Submodule of `forensics.md` — load this first, before any deep analysis, regardless of
which other forensics submodule the incident eventually needs. Evidence degrades fast
in the first hour; this file exists to capture it before it's lost, not to analyze it.

---

## 1. Evidence Preservation (do this before deep analysis starts)
<!-- #EVIDENCE_PRESERVATION -->

Evidence degrades fast in the first hour — capture it before it's needed, not when.

1. **Snapshot now, analyze after.** Pull and save (in the incident log, not just memory):
   - The exact transaction signature(s) that triggered containment's attention.
   - Account states (balances, authorities) for every affected vault/pool *at the moment
     discovered* — before any containment action changes them further.
   - Full list of signers/approvers on any multisig involved, and their recent activity.
2. **Do not let anyone "clean up."** No team member should close accounts, clear
   notifications, rotate keys, or delete logs before this snapshot is taken — each of
   those destroys evidence that can't be reconstructed later. This was already flagged in
   Step 0 of `exploit-triage.md`; confirm it's still being honored.
3. **Preserve off-chain logs too.** RPC node logs, frontend error logs, monitoring/alert
   timestamps — anything with a timestamp that can help build the timeline in
   `forensics/chain-analysis.md` → Exploit Transaction Mapping.
4. **Record who found what, when.** Who first noticed the anomaly, what alerted them, and
   the exact time — this matters for both the timeline and, later, for understanding
   detection latency in `postmortem.md`.
5. **Hash or otherwise fix a copy of the deployed program's bytecode** at the time of
   incident, if upgradeable — confirms exactly what code was live when the exploit
   occurred, in case it gets upgraded again before forensics is complete.

---

## Handoff

Once evidence is snapshotted and preserved, proceed to `forensics/chain-analysis.md` to
map the exploit transaction sequence. This submodule's job doesn't end here, though —
if any later containment, patching, or recovery action risks touching unpreserved state
(e.g. an emergency program upgrade that changes deployed bytecode), that tradeoff should
be flagged back through this submodule's standard before proceeding, not silently
skipped because evidence preservation already happened once.
