# Solana Incident Response Skill

A Solana AI Kit–compatible skill that turns an AI agent into a structured crisis
coordinator for live Solana security incidents — exploits, treasury attacks, key
compromises, and active protocol emergencies.

This is not a security audit tool. It does not review code before something goes wrong.
It exists for the moment after something already has — when a founder, on-call engineer,
or community lead needs to move fast, in the right order, without making the situation
worse.

## Status

Ready to share. Install layout, shell scope and validation were finished and pushed, and CI is green: the Validate skill workflow passes on GitHub Actions.

Proof: the validator passes the full tree, install smoke tests passed for both the `.claude/` layout and the top level `skills/` layout, uninstall leaves the kit clean, and the layout was checked against the real Solana AI Kit structure with no agent or command name collisions.

Honest limits: discovery is structural, not runtime proven. No live Claude Code session has listed the skill yet, and the installer was run into a recreated exact kit layout rather than the cloned kit itself. One real session listing the skill is the remaining proof before stronger promotion claims. This skill coordinates a response. It never asks for a seed phrase or private key, never fabricates figures, and drafts communications instead of sending them.

---

## Incident Lifecycle

```
Incident detected
       │
       ▼
exploit-triage        (classify type, severity, active/inactive status)
       │
       ▼
containment           (pause, freeze, revoke/rotate, frontend shutdown)
       │
       ▼
multisig-coordination (signer paging, quorum, fallback — when authority needs a signature)
       │
       ▼
communications         (drafts only — internal, public, partner audiences)
       │
       ▼
forensics              (evidence, transaction mapping, attacker tracing)
       │
       ▼
recovery                (compensation, relaunch, migration, treasury, trust)
       │
       ▼
postmortem              (timeline, root cause, losses, fixes, lessons, follow-ups)
```

This order is fixed and is enforced by `SKILL.md`'s progressive-loading logic — later
stages can start in parallel with earlier ones when routing calls for it (e.g.
containment and multisig-coordination running together, or forensics starting
alongside triage for bridge incidents), but no stage is ever skipped, and postmortem
never runs before recovery decisions are made. See `skill/SKILL.md` for the exact
parallel-loading rules.

---

## What This Skill Does

When loaded, this skill:

- **Classifies** an incident across five axes — exploit type, severity, protocol type,
  treasury exposure, and user impact — in the first few minutes, using
  `skill/exploit-triage.md`.
- **Coordinates containment** — pausing programs, freezing token authority, taking a
  frontend offline — matched to what's actually possible for the protocol in question,
  via `skill/containment.md`.
- **Mobilizes multisig signers** in parallel rather than sequentially, with clear
  fallback paths if quorum can't be reached fast enough, via
  `skill/multisig-coordination.md`.
- **Drafts (never auto-sends) communications** for users, investors, partners, signers,
  and public channels, scaled to severity, via `skill/communications.md` and its
  audience-specific submodules (`communications/internal.md`,
  `communications/public.md`, `communications/partners.md`).
- **Preserves evidence and traces the exploit** — transaction sequences, attacker wallet
  movement, affected accounts — via `skill/forensics.md` and its submodules
  (`forensics/evidence.md`, `forensics/chain-analysis.md`,
  `forensics/attacker-tracing.md`), with a dedicated `agents/forensic-agent.md` for
  deep investigation work.
- **Plans recovery** — compensation options, relaunch readiness, treasury rebuilding,
  migration — via `skill/recovery.md` and its submodules (`recovery/compensation.md`,
  `recovery/relaunch.md`, `recovery/migration.md`).
- **Compiles a complete, honest postmortem** once the incident is closed, via
  `skill/postmortem.md` and `commands/generate-postmortem.md`.
- **Enforces hard operational rules** throughout — no irreversible action without real
  multisig quorum, no fabricated figures, no premature public disclosure — via
  `rules/emergency-rules.md`, which every other file defers to.

The whole skill is built around **progressive loading**: `SKILL.md` only loads the
router modules relevant to the current incident's classification — `communications.md`,
`forensics.md`, `recovery.md` — and each router then dispatches only the submodules it
actually needs, based on incident type, severity, and audience (a SEV-1 treasury drain
doesn't pull in `communications/partners.md` unless integrators are actually exposed).
A SEV-3 issue with no treasury exposure might only ever touch `exploit-triage.md`. A
SEV-1 treasury drain with user impact loads containment, multisig coordination, and
`communications.md` in parallel, with that router dispatching to the relevant audience
submodules, all orchestrated by `agents/incident-commander.md`.

## Who This Is For

- **Solana founders and core contributors** who need a structured first response without
  having lived through an incident before — most teams haven't, and improvising under
  pressure is where avoidable mistakes happen.
- **Protocol engineering leads and on-call engineers** who need a clear containment
  decision tree instead of guessing what's actually possible for their specific program.
- **Multisig signers and treasury operators** who need a coordination process that
  doesn't rely on someone remembering the right sequence from memory at 2am.
- **Community/comms leads** who need vetted message templates instead of writing from
  scratch under pressure, in a context where the wrong tone or a premature number does
  real, lasting damage.
- **Anyone building on Solana AI Kit** who wants a reference-quality example of a
  multi-file, progressively-loaded, rules-gated skill architecture.

This skill assumes the reader has basic familiarity with Solana program structure,
multisig setups (e.g. Squads), and SPL/Token-2022 mechanics — it explains incident
response process, not Solana fundamentals from scratch.

## What Problems This Solves

Real incidents go wrong less often because nobody understood the exploit, and more often
because of process failures under pressure:

- **Sequential signer paging** that wastes the minutes that matter most.
- **Panic decisions on irreversible actions** — permanent authority revocation, rushed
  fund movement — made faster than they should have been verified.
- **Premature public statements** with numbers or timelines that later turn out wrong,
  doing more trust damage than the incident itself.
- **Evidence destroyed** before forensics had a chance to capture it — cleared logs,
  rotated keys, closed accounts.
- **Vague postmortems** that promise "we'll do better" without anything checkable behind it.
- **No single coordinating voice**, leaving the team and the community to piece together
  a fragmented, inconsistent picture of what's happening in real time.

This skill's structure — classify, contain, coordinate, investigate, recover, report,
all gated by a fixed set of hard rules — exists specifically to counter each of these
failure modes, not just to provide generic "security incident" advice.

## Installation

```bash
git clone https://github.com/thisishaidee/solana-incident-response-skill.git
cd solana-incident-response-skill
chmod +x install.sh
./install.sh
```

`install.sh` installs into a Solana AI Kit / Claude Code layout: the skill
entry point lands at `skills/solana-incident-response-skill/SKILL.md` (skill
root, where loaders discover it), agents go to `agents/`, commands to
`commands/`, and rules to `rules/` under the kit's `.claude/` directory (or
the kit root when it already uses a top-level `skills/` directory). Pass
`--kit-path <project-or-kit-root>` to choose the target, `--dry-run` to preview,
and `--uninstall` to remove. Re-run it any time after pulling an update.

Validate the repo before installing or contributing:

```bash
python3 scripts/validate.py
```

No additional dependencies are required to use the skill's reasoning and templates.
Some workflows (forensics, multisig actions) assume your agent has access to a Solana
RPC/explorer tool and your multisig's interface (e.g. Squads) — this skill coordinates
those actions, it doesn't replace having access to them.

## How to Use It

In the simplest case, just describe what's happening:

> "We think our vault contract is being drained right now."

This should trigger `commands/start-incident.md` automatically, which:

1. Opens an incident log.
2. Runs Step 0 stabilization (don't panic-publish, preserve evidence, get signers
   reachable).
3. Classifies the incident across the five axes.
4. Loads exactly the files needed for that classification — nothing more.
5. Gives you a clear status report and tells you what's needed from you right now.

You can also invoke specific commands or reference specific files directly:

- `/start-incident` — explicitly kick off the full workflow.
- `/generate-postmortem` — once an incident is closed, compile the final report.
- Reference `skill/containment.md` directly if you already know what you're dealing
  with and just need the containment decision tree.

For anything SEV-1 or SEV-2, expect `agents/incident-commander.md` to take over as the
coordinating voice — it will delegate to the relevant skill files and reconcile their
output into one coherent thread, rather than you needing to manually sequence each step.

## Example Workflows

### Example 1 — Active treasury drain, SEV-1

```
You: "Funds are draining from our main vault right now, we don't know how."

→ start-incident.md opens the log, runs Step 0, classifies:
  Type: unauthorized fund movement (specific root cause TBD)
  Severity: SEV-1 (active, exposure unknown — defaults to SEV-1 per emergency-rules.md)
  Treasury exposure: yes

→ incident-commander.md takes over, running in parallel:
  - exploit-triage.md to pin down the specific vulnerability class
  - containment.md to identify the fastest available stop (pause? freeze?)
  - multisig-coordination.md, paging all signers simultaneously
  - communications/internal.md drafting signer/investor updates; communications/public.md
    drafting a holding statement for users (not yet published)

→ Once containment confirms the path is closed:
  forensics/evidence.md preserves state, forensics/chain-analysis.md maps the exploit
  transaction, forensics/attacker-tracing.md traces the attacker wallet and confirms
  exact exposure

→ Once exposure is confirmed:
  recovery/compensation.md plans compensation options; communications/public.md and
  communications/internal.md replace placeholder figures with confirmed ones

→ Once recovery decisions are finalized:
  /generate-postmortem compiles the full report
```

### Example 2 — Suspicious activity, unclear severity

```
You: "Something looks off with our lending pool's pricing but I'm not sure it's an attack."

→ start-incident.md classifies:
  Type: unclear — likely oracle-related based on symptom match
  Severity: SEV-3 (no confirmed loss yet, contained-or-never-active)
  Treasury exposure: no

→ Only exploit-triage.md loads, working through the classification questions and
  Solana-specific root-cause checklist to determine whether this is a real exploit,
  a feed staleness issue, or a false alarm — without escalating prematurely.
```

### Example 3 — Post-incident report

```
You: "/generate-postmortem"

→ Checks preconditions: containment confirmed, forensics compiled, recovery decided.
→ Compiles timeline, confirmed root cause, losses, fixes, and lessons learned —
  every figure sourced from the incident log and upstream files, nothing fabricated.
→ Flags whether a public version needs implementation detail withheld, and produces
  both internal and public drafts if so.
```

### Full Scenario Simulations

For a complete walkthrough of how every file and submodule interacts across an entire
incident — not just isolated examples — see `examples/`:

- `examples/oracle-manipulation.md` — single-source price feed exploited via flash-loan-style manipulation
- `examples/vault-drain.md` — missing owner check, single-transaction extraction
- `examples/bridge-exploit.md` — forged cross-chain message, multi-pool blast radius
- `examples/compromised-admin.md` — social-engineering signer compromise, no funds lost

Each traces the full path: trigger → triage → containment → multisig (if applicable) →
communications → forensics → recovery → postmortem, naming the actual file and anchor
invoked at each step.

## Architecture Reference

```
solana-incident-response-skill/
├── skill/
│   ├── SKILL.md                       — router: progressive-loading logic, 5-axis routing
│   ├── exploit-triage.md              — classification, severity, active/inactive status
│   ├── containment.md                 — pause/freeze/revoke, escalation tree
│   ├── multisig-coordination.md       — signer paging, quorum, fallback (execution only)
│   ├── communications.md              — router for the 3 audience submodules below
│   │   ├── communications/internal.md     — signers, investors, exchanges, press
│   │   ├── communications/public.md       — users, X/Twitter, Discord/Telegram
│   │   └── communications/partners.md     — ecosystem partners, integrators
│   ├── forensics.md                   — router + chain analysis workflow sequencer
│   │   ├── forensics/evidence.md          — evidence/log preservation, bytecode snapshots
│   │   ├── forensics/chain-analysis.md    — tx mapping, tool workflows, MEV, pattern matching
│   │   └── forensics/attacker-tracing.md  — wallet tracing, cross-chain branch, affected accounts
│   ├── recovery.md                    — router + treasury rebuilding + trust framework
│   │   ├── recovery/compensation.md       — reimbursement, insurance, claims, tax flags
│   │   ├── recovery/relaunch.md           — readiness, risk tiers, relaunch sequencing
│   │   └── recovery/migration.md          — patch vs. migrate, migration mechanics
│   ├── postmortem.md                  — after-action report structure
│   └── shared-definitions.md          — canonical severity/status/role definitions
├── agents/
│   ├── incident-commander.md          — orchestrator for SEV-1/SEV-2 incidents
│   └── forensic-agent.md              — specialized on-chain investigation persona
├── commands/
│   ├── start-incident.md              — opens incident, runs classification
│   └── generate-postmortem.md         — compiles closed incident into final report
├── rules/
│   └── emergency-rules.md             — always-on constraints every file defers to
├── examples/
│   ├── oracle-manipulation.md         — full-lifecycle scenario simulation
│   ├── vault-drain.md                 — full-lifecycle scenario simulation
│   ├── bridge-exploit.md              — full-lifecycle scenario simulation
│   └── compromised-admin.md           — full-lifecycle scenario simulation
├── install.sh                         — registers this skill with your Solana AI Kit setup
└── LICENSE
```

Every root-level file under `skill/` (`communications.md`, `forensics.md`,
`recovery.md`) is a **router**: it holds only routing logic, cross-cutting content, and
pointers — the actual templates, workflows, and decision tables live in its submodule
directory. Load the root file to decide which submodule you need; load the submodule
for the actual content.

See `skill/SKILL.md` for the full routing logic and progressive loading design.

## License

MIT — see `LICENSE`.
