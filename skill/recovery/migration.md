# Recovery — Migration Planning

<!-- ID: RECOVERY_MIGRATION -->
<!-- ANCHORS:
MIGRATION_PLANNING
MIGRATION_GOVERNANCE_TEMPLATE
-->

Submodule of `recovery.md` — relevant when the fix requires moving to a new program
deployment, new vault structure, or new authority setup rather than an in-place patch.
Does not cover whether/how to relaunch traffic afterward (→ `recovery/relaunch.md`) or
user compensation for losses incurred before migration (→ `recovery/compensation.md`).

---

## 1. Migration Planning
<!-- #MIGRATION_PLANNING -->

1. **Decide: patch in place vs. migrate.** Patch in place if the existing program is
   upgradeable and the fix doesn't require a structural/account-layout change. Migrate if
   the vulnerability is structural (e.g. a PDA design flaw) or if the team wants a clean
   break (new program ID) for trust/signaling reasons even when a patch would technically
   suffice.
2. **If migrating:**
   - Plan the exact mapping from old accounts/positions to new ones — every user's
     position must have a clear, auditable path to its equivalent in the new system.
   - Decide migration mechanism: self-service claim (slower, less team liability for
     wrong amounts) vs. automatic snapshot-and-airdrop (faster, needs high confidence
     in forensics' affected-accounts data).
   - Set a migration window with a real deadline and a clear fallback for users who
     miss it — don't let unclaimed funds become unrecoverable without a stated grace
     process.
   - Decide what happens to the old program — fully deprecate and mark clearly in any
     explorer-facing metadata so users don't accidentally interact with the vulnerable
     version after migration.
3. **Test the migration path itself** before opening it to users — a flawed migration
   process layered on top of a security incident is a credibility-ending combination.

---

## 2. Migration Governance Proposal Template
<!-- #MIGRATION_GOVERNANCE_TEMPLATE -->

For DAO-governed protocols, migration to a new program typically requires an actual
governance vote rather than team discretion under any meaningful decentralization.

> **Proposal: [Protocol] Migration to New Program — [date]**
>
> **Summary:** Authorizes migration from [old program ID] to [new program ID] following
> the security incident on [date], per the technical plan above.
>
> **What's changing:** [patch-in-place was insufficient because — specific reason from
> this file's patch-vs-migrate decision].
>
> **Migration mechanism:** [self-service claim or automatic snapshot, per this file] —
> state the claim window and what happens to unclaimed positions after it closes.
>
> **What a YES vote authorizes:** [deploying the new program, deprecating the old one,
> opening the migration window].

**Rule:** never submit this proposal with a placeholder figure where forensics or
recovery planning has already produced a confirmed number — a proposal voters can't
actually evaluate isn't faster, it just moves the delay to a re-vote later.

---

## Handoff

Once the migration mechanism and window are decided and tested, hand the confirmed plan
to `communications.md` to announce the migration window publicly, and to
`recovery/relaunch.md` if relaunch timing depends on migration completing first.
Document the decision in `postmortem.md` as part of the remediation section.
