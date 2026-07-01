# Recovery — Protocol Relaunch

<!-- ID: RECOVERY_RELAUNCH -->
<!-- ANCHORS:
RELAUNCH_STRATEGY
-->

Submodule of `recovery.md` — only relevant if the exploit required pausing, disabling,
or fully halting the protocol. Not every incident needs this file — skip if the
protocol was never taken offline. Covers whether and how to bring the protocol back
online; does not cover compensation (→ `recovery/compensation.md`) or whether to
migrate to a new program (→ `recovery/migration.md`), though a relaunch decision often
depends on the migration decision being made first.

---

## 1. Protocol Relaunch Strategy
<!-- #RELAUNCH_STRATEGY -->

### 1.1 Relaunch readiness checklist

Do not relaunch until all of these are true:

- [ ] Root cause is fully understood and confirmed (not just "probably fixed") —
      cross-check against `forensics.md`'s confirmed classification, not the
      triage-stage guess.
- [ ] A fix has been written, and ideally independently reviewed or audited — a
      same-team-only patch rushed out under pressure is how repeat incidents happen.
- [ ] The fix has been tested against the exact exploit transaction pattern from
      forensics, not just against the general bug class.
- [ ] Any related vulnerability found during forensics' parallel-risk check (Step 8 of
      `forensics.md` → Chain Analysis Workflow) has also been addressed, not just the
      original path.
- [ ] Authority/signer setup has been reviewed — if the incident involved any
      authority or key-management weakness, that gets fixed before relaunch, not after.
- [ ] A monitoring/alerting improvement is in place to catch a similar pattern faster
      next time, if detection latency was a factor in this incident.

### 1.2 Relaunch Risk Tiers

Phased relaunch (the sequencing steps below) works better with explicit tiers rather
than an undefined "limited capacity" — pick the tier that matches confidence in the fix
and exposure tolerance, and state which tier is in effect when announcing relaunch:

| Tier | Description | When to use |
|---|---|---|
| **Tier A — Full reopen** | All functions restored at normal capacity, no caps | Only once the readiness checklist above is fully met AND an independent review/audit of the fix is complete — not on internal confidence alone for SEV-1/2 incidents |
| **Tier B — Capped liquidity / reduced limits** | Functions restored but with deposit/withdrawal caps, lower position limits, or reduced exposure per user | Default choice for most post-incident relaunches — lets the protocol verify the fix holds under real usage without re-exposing full TVL immediately |
| **Tier C — Whitelist-only / restricted reopen** | Only specific addresses (team, known partners, opted-in testers) can interact, before general availability | Highest-caution option — appropriate when the fix is novel/untested in production, or when the original vulnerability class is one the team has lower confidence fully understands |

Moving between tiers (C → B → A) should require a defined dwell period with no new
issues found, not a fixed calendar date — expand exposure based on observed stability,
not a pre-committed schedule that pressures an upgrade regardless of what's been seen.

### 1.3 Relaunch sequencing

1. Internal sign-off (engineering + leadership) that the checklist above is complete.
2. Limited/phased relaunch where feasible — start at Tier C or Tier B per the risk tiers
   above rather than full capacity on day one, especially for SEV-1/2 incidents. State
   explicitly which tier is in effect in both internal and public communications.
3. Public announcement of relaunch timing only after the above is actually true, not
   provisionally true — a relaunch that has to be re-paused days later is far more
   damaging than a slower, single relaunch.
4. Consider an external audit or review announcement alongside relaunch — visible
   third-party validation matters more to user trust post-incident than it did pre-incident.

---

## Handoff

Once relaunch tier and timing are decided, hand the confirmed plan to
`communications.md` to state which tier is in effect publicly, and to `postmortem.md`
to document as part of the remediation section. If the relaunch depends on a migration
to a new program rather than an in-place patch, coordinate with `recovery/migration.md`
before announcing any relaunch timing.
