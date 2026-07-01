# Forensics — Chain Analysis

<!-- ID: FORENSICS_CHAIN_ANALYSIS -->
<!-- ANCHORS:
EXPLOIT_MAPPING
PATTERN_MATCHING
-->

Submodule of `forensics.md` — load after `forensics/evidence.md` has preserved state.
This file's job is to reconstruct the exploit's transaction sequence and confirm its
root cause against known Solana vulnerability classes. It does not trace the attacker's
outbound funds (→ `forensics/attacker-tracing.md`) or decide what to do about findings
(→ `recovery.md`).

**Tooling note:** the actual on-chain queries are run through whatever tools are
available in context — a Solana RPC/explorer (Solscan, SolanaFM, Helius), a web search
tool for cross-referencing known attacker addresses, or direct RPC calls. Every figure
in the forensics record must trace to an actual lookup — see `rules/emergency-rules.md`
Rule 3 on never fabricating a signature, address, or amount.

**Tool-specific workflow notes**, when the corresponding service is available:

- **Helius** — enhanced transaction APIs give decoded instruction traces instead of raw
  base58 data, turning a CPI chain into a readable program-by-program list for
  → Exploit Transaction Mapping. Transaction-metadata endpoints pull parsed token
  transfers directly rather than decoding lamport/token deltas by hand. For attacker
  wallet tracing (`forensics/attacker-tracing.md`), Helius's asset/transfer history
  gives a faster starting graph than paging through an explorer transaction-by-transaction.
- **Solscan** — fastest for a quick visual sanity check: paste a signature or address
  and read the rendered instruction breakdown before going deeper. Its wallet-inspection
  view is a reasonable first stop for the prior-history check in
  `forensics/attacker-tracing.md`.
- **SolanaFM** — best for account *diffing*: comparing state before/after a transaction
  or slot range, which is what `forensics/attacker-tracing.md` → Affected Vault /
  Account Tracing actually needs to confirm what changed in a drained vault, not just
  that it changed. Also useful for comparing a vault's balance at each step of a
  multi-transaction exploit chain, not only the start and end.

These are starting points, not a required toolchain — use whatever's actually connected
in context, and fall back to direct RPC calls where no explorer tool is available.

---

## 1. Exploit Transaction Mapping
<!-- #EXPLOIT_MAPPING -->

Goal: identify the specific transaction(s) that constitute the exploit, in order, with
enough detail that the root cause is provable, not just suspected.

1. **Find the first anomalous transaction.** Work backward from the symptom (balance
   drop, alert trigger) to the earliest transaction that looks abnormal — don't assume
   the first alert *is* the first exploit transaction; attackers often probe before the
   real extraction.
2. **For each relevant transaction, record:**
   - Signature, slot/block time, signer(s), program(s) invoked, instruction(s) called.
   - Accounts passed in, especially which were writable/mutable.
   - Token/lamport amounts moved, and direction (in/out, which accounts).
3. **Map the sequence, not just the endpoint.** A real exploit is usually a short
   sequence (setup transaction → exploit call → extraction/transfer), not one isolated
   call. Reconstruct the full chain so the root cause in `exploit-triage.md`'s
   classification can be confirmed, not just guessed.
4. **Cross-reference against the classification from `exploit-triage.md`.** If triage
   suspected "missing owner check" or "arbitrary CPI," verify that against the actual
   accounts and program IDs in the transaction — confirm or correct the classification
   here; don't just assume triage got it right.
5. **Identify whether this was one-shot or repeatable.** Confirm the active/inactive
   determination from triage with hard evidence — e.g. "the same instruction was called
   11 times in a loop across these signatures" vs. "single transaction, no repeat calls
   seen since."
6. **Flag any setup activity before the exploit**, e.g. an account created, funded, or
   warmed up days/weeks earlier — this matters for understanding sophistication and for
   `postmortem.md`'s root-cause section.
7. **Check for MEV / Jito bundle involvement.** Not every exploit is bundled, but
   checking costs little:
   - **Priority fee spikes** relative to network baseline — overpaying for inclusion
     suggests urgency or competition (racing another attacker, front-running a patch).
   - **Bundled execution** — was the exploit part of a Jito bundle alongside other
     transactions? Those other transactions may be setup, cover, or a second extraction
     leg that wouldn't show up searching the exploit signature alone.
   - **Sandwich/frontrun behavior** — for a price-sensitive exploit (swap, liquidation),
     check whether the attacker's own transaction was sandwiched, which can mean the
     actual extracted value differs from the headline amount.
   - **Validator routing anomalies** — repeated landing through the same validator/relay
     in a way that's unusual for normal traffic can indicate a privileged relationship
     (the attacker's own validator, or a paid arrangement) rather than ordinary mempool
     competition. Worth noting, not always determinable from public data alone.

---

## 2. Known Exploit Pattern Matching
<!-- #PATTERN_MATCHING -->

Once the transaction sequence is mapped, compare it against known Solana exploit
patterns before finalizing the root-cause classification. This is a cross-check against
→ Exploit Transaction Mapping's findings, not a separate investigation — it should confirm
or sharpen the classification, not replace the transaction-level evidence already gathered.

| Pattern | What it looks like in the transaction sequence | Cross-check against |
|---|---|---|
| Account substitution / missing owner check | A malicious account of the expected shape, but wrong owner program, passed into a privileged instruction | → Exploit Transaction Mapping's account list — check the actual owner field of each writable account against what the program should have required |
| Arbitrary CPI | The exploited program invoked a second program whose ID wasn't validated, redirecting a call somewhere attacker-controlled | → Exploit Transaction Mapping's program-ID list — confirm whether every CPI target matches an expected, hardcoded or properly-derived program ID |
| Oracle manipulation | A large, isolated trade or flash-loan-style sequence immediately preceding a price-dependent action (liquidation, mint, swap) at a manipulated rate | Compare the price used at execution time against other venues' prices for the same asset at the same slot |
| Bridge verification failure | A cross-chain message accepted and acted on without full signature/quorum verification on the receiving side, or a replayed message processed twice | Check whether the receiving program's verification logic was actually exercised, or whether the message bypassed it — see `forensics/attacker-tracing.md` → Cross-Chain Laundering Branch |
| Revival attack | A previously-closed account reappears with old or attacker-set data | Check account creation/closure history for the specific account, not just its current state |
| Type cosplay / discriminator bypass | An account of the wrong type accepted because its discriminator field wasn't checked | Confirm whether the program's account deserialization actually validates the discriminator, or trusts the account blindly |

If the sequence doesn't cleanly match any known pattern, say so explicitly rather than
forcing a fit — a genuinely novel exploit class is rarer than a known pattern with an
unfamiliar wrapper, but it does happen, and misclassifying it wastes time downstream in
`recovery.md`'s fix-verification step.

---

## Handoff

Once the transaction sequence is mapped and cross-checked against known patterns,
proceed to `forensics/attacker-tracing.md` to trace where the funds went and which
accounts were affected. The confirmed classification from this submodule feeds directly
into that file's work and into `postmortem.md`'s root-cause section later.
