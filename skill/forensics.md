# Forensics

<!-- ID: FORENSICS -->
<!-- ANCHORS:
CHAIN_WORKFLOW
-->

Loaded once containment is underway (or, for bridge/cross-chain incidents, in parallel
with triage per `SKILL.md` Axis 1 routing). This file is the **router** for forensics —
it holds the overall sequencing workflow and points to the submodule that does the
actual work. This file's job is to reconstruct *what happened* with evidence, not to
decide what to do about it — recovery actions live in `recovery.md`, and forensics as a
whole should not recommend fund movement, contact attackers, or take any irreversible
action. It produces a clear, sourced record.

**FAST PATH — SEV-1 active:**
```
1. Preserve evidence first — don't let logs/keys/accounts get touched
   (→ forensics/evidence.md)
2. Map the exploit transaction sequence: calls, accounts, amounts, program IDs
   (→ forensics/chain-analysis.md)
3. Identify and trace the attacker wallet's outbound hops
   (→ forensics/attacker-tracing.md) — branches to cross-chain handling if funds bridge out
4. Quantify confirmed exposure — replace triage's rough figure with a sourced one
   (→ forensics/attacker-tracing.md → Affected Vault / Account Tracing)
5. Compile findings with a citation for every claim — never fabricate a signature,
   address, or amount (`rules/emergency-rules.md` Rule 3)
```
Full detail for each step lives in the relevant submodule — use this only to skim the
sequence.

---

## 1. Submodule Routing

Forensics splits into three submodules, run in sequence — each depends on the previous
one's output. Don't skip ahead; don't load all three speculatively before they're needed.

| Step | Submodule | Covers |
|---|---|---|
| 1. Preserve | `forensics/evidence.md` | Evidence preservation, log preservation, bytecode snapshots — do this before anything else |
| 2. Map & classify | `forensics/chain-analysis.md` | Exploit transaction mapping, Helius/Solscan/SolanaFM workflows, Jito/MEV checks, known exploit pattern matching |
| 3. Trace & quantify | `forensics/attacker-tracing.md` | Attacker wallet tracing, cross-chain laundering branch, CEX destination tracking, affected-account/downstream wallet mapping |

Every figure in the forensics record must trace to an actual lookup — see
`rules/emergency-rules.md` Rule 3 on never fabricating a signature, address, or amount.
This applies across all three submodules, not just the one stating it.

**Example:**
> Incident: A vault-drain exploit already contained per `containment.md`; forensics now
> needs to establish what actually happened.
> Action taken: Preserve account states for the drained vault and the multisig's recent
> activity (`forensics/evidence.md`); pull the extraction transaction's signature, the
> accounts passed in, and confirm via account-owner check that a malicious account
> impersonated the expected vault PDA (`forensics/chain-analysis.md`); trace the
> attacker wallet's outbound transfer to a bridge deposit address and branch into
> cross-chain tracing on the destination chain (`forensics/attacker-tracing.md`).
> Expected result: A compiled record with the exact extraction signature, the confirmed
> root cause (missing owner check, not the triage-stage guess of "unauthorized fund
> movement"), and a sourced exposure figure — handed to `recovery.md` and `postmortem.md`
> without needing to be reconstructed by either file.

**Example:**
> Incident: Containment has confirmed a vault's withdrawal instruction was exploited
> via a missing owner check; the path is now paused.
> Action taken: `forensics/evidence.md` snapshots the vault's account state and the
> multisig's recent signer activity before anything else changes. `forensics/chain-
> analysis.md` pulls the exploit transaction via Helius, confirms the substituted
> account's owner field didn't match the program ID, and checks for a Jito bundle
> (none found — single unbundled transaction). `forensics/attacker-tracing.md` follows
> the drained funds through two hops to a Wormhole bridge transaction, branches into
> the cross-chain track, and confirms the destination-chain recipient address before
> tracing stops at that point (no destination-chain explorer access available).
> Expected result: A compiled record with every transaction signature, the confirmed
> root cause (missing owner check, matching the pattern table), the exact exposure
> figure replacing triage's rough estimate, and an explicit note that cross-chain
> tracing stopped at the bridge exit — handed to `recovery.md` and flagged for Tier 3
> legal/exchange escalation per `containment.md`'s tree, not initiated by this file.

---

## 2. Chain Analysis Workflow
<!-- #CHAIN_WORKFLOW -->

A repeatable sequence to run start-to-finish across the three submodules, so nothing
gets skipped under pressure:

```
Step 1 — Anchor the timeline
  └── Confirm exact start time of the exploit (first anomalous tx) and current time.

Step 2 — Preserve evidence
  └── forensics/evidence.md — snapshot state before it changes further.

Step 3 — Map the exploit transaction(s)
  └── forensics/chain-analysis.md → Exploit Transaction Mapping: sequence of calls,
      accounts, amounts, program IDs, MEV/bundle check.

Step 4 — Match against known exploit patterns
  └── forensics/chain-analysis.md → Known Exploit Pattern Matching: confirm or sharpen
      the classification against known Solana vulnerability classes before treating it
      as final.

Step 5 — Identify and trace the attacker wallet(s)
  └── forensics/attacker-tracing.md → Attacker Wallet Tracking: source wallet, outbound
      hops, prior history. Branch into the Cross-Chain Laundering Branch if funds move
      cross-chain.

Step 6 — Trace affected accounts and quantify exposure
  └── forensics/attacker-tracing.md → Affected Vault / Account Tracing: vaults touched,
      downstream effects, confirmed totals.

Step 7 — Cross-check against the working exploit-type classification
  └── Confirm or correct the type/root-cause from exploit-triage.md with hard evidence,
      informed by Step 4's pattern match.

Step 8 — Check for related/parallel risk
  └── Same vulnerability pattern present elsewhere in the codebase or in forked/
      dependent protocols? Flag for containment.md if anything new is found.

Step 9 — Compile the forensics record
  └── A single structured document: timeline, transactions (with signatures), wallets
      (with addresses, including any cross-chain destination), affected accounts,
      confirmed exposure figures, and root-cause classification — written so it can be
      handed directly into recovery.md and postmortem.md without rework.
```

**Discipline rule:** every claim in the compiled record must cite a specific transaction
signature, account address, or timestamp. If something is inferred rather than confirmed
(e.g. "likely the same actor as a prior incident based on wallet funding pattern"), label
it explicitly as an inference, not a fact — `postmortem.md` and any external party reading
this record later needs to know the difference.

---

## Handoff

Once the forensics record is compiled and exposure is confirmed: hand off to
`recovery.md` for next steps (fund recovery options, redeployment planning) and flag to
whoever is running comms that confirmed figures are now available to replace placeholders
in `communications.md` templates. If the incident involves a credible path to attacker
identification or fund recovery via legal/exchange channels, also flag this explicitly —
that decision belongs to `containment.md`'s Tier 3 escalation, not to this file alone.
