---
name: solana-incident-response-skill
description: Coordinates live response to Solana protocol exploits, treasury attacks, key compromises, and active security incidents. Use when a user reports an ongoing exploit, suspicious treasury/program activity, drained funds, compromised keys/multisig, or asks "we're getting exploited," "funds are draining," "is this an attack," or needs an incident commander, containment steps, multisig emergency action, or a postmortem. Do not use for routine security audits, pre-deployment reviews, or general Solana program development questions with no active incident — route those to a security-audit or development skill instead.
license: MIT
compatibility: solana-ai-kit
metadata:
  author: solana-incident-response-skill contributors
  version: "1.0.0"
  category: security
  tags: [solana, incident-response, security, exploit, treasury, multisig, forensics]
allowed-tools: Read, WebSearch
---

# Solana Incident Response Skill

## Overview

Shell access is not pre-approved by this skill. Any shell command, and any
state-changing action, needs explicit human approval outside this skill;
read-only chain queries are the only shell use this skill ever suggests.

This skill turns the agent into a structured incident response coordinator for live Solana
security events: smart contract exploits, oracle manipulation, treasury drains, compromised
admin/multisig keys, bridge incidents, and token/market manipulation attacks.

It does **not** generate the full response itself. It is a **router**. Its only job on
activation is to ask the minimum questions needed to classify the incident, then load the
*smallest* set of reference files required to act — nothing more. This keeps token usage low
during an emergency, when speed and clarity matter most.

**This skill is reactive, not preventive.** For audits, pre-deploy reviews, or hardening work
with no active incident, defer to a security-audit skill instead.

## When to Use

Activate this skill when the user signals an **active or suspected live incident**, e.g.:

- "We're being exploited right now"
- "Funds are draining from the treasury/vault"
- "Our program is behaving unexpectedly / TVL just dropped"
- "We think our deployer/upgrade key is compromised"
- "A multisig signer's wallet may be compromised"
- "Attacker wallet address is X, what do we do"
- "We need to pause the program / freeze the pool"
- "Help us write a postmortem for an incident that just happened"

Do NOT activate for: routine audits, code review, general Anchor/program development,
or hypothetical "what if we got exploited" discussion with no real incident.

## Step 0 — Immediate Stabilization (always do first, before classification)

Before routing, give the user these three actions if they have not already taken them.
This applies regardless of incident type and costs no extra file loads:

1. **Do not panic-publish.** No public statement until Step 2 (Severity) is assessed.
2. **Preserve evidence.** Do not let signers clear notifications, close terminals, or
   rotate keys yet unless a key is actively compromised and rotation is needed to stop
   ongoing loss — containment comes first in that case; otherwise forensics needs
   the current state first (see `forensics.md` later).
3. **Get emergency signers reachable now.** Start pinging multisig signers in parallel
   with everything else — coordination latency is usually the biggest cost in an incident.

Then proceed to classification.

## Routing Logic

Classification happens across five axes, asked together using brief, plain-language
questions where the user hasn't already volunteered the answer in their message. Skip
straight to known answers — never re-ask something already stated.

### Axis 1 — Type of Incident

| Signal in user message | Incident type | Primary file to load |
|---|---|---|
| Unexpected withdrawal, drain, balance mismatch | Treasury / fund drain | `containment.md` → `forensics.md` |
| Logic exploited (reentrancy-style, math/overflow, missing check) | Smart contract exploit | `exploit-triage.md` |
| Price feed manipulated, abnormal swap pricing | Oracle / price manipulation | `exploit-triage.md` → `containment.md` |
| Deployer/upgrade authority or admin key acted unexpectedly | Key / authority compromise | `multisig-coordination.md` |
| Bridge or cross-chain message exploited | Bridge incident | `exploit-triage.md` → `forensics.md` |
| Coordinated wash trading / token manipulation | Market manipulation | `exploit-triage.md` |
| Unclear / user is unsure what's happening | Unknown | `exploit-triage.md` (classification questions) |

If unclear, load only `exploit-triage.md` first — it contains the classification
questions needed to resolve this axis before loading anything else.

### Axis 2 — Severity

Ask (if not stated): "Are funds actively moving right now, or has the activity stopped?"
and "Roughly what's the dollar exposure — under $10k, $10k–$1M, or over $1M?" Criteria
for matching a severity level: → shared-definitions.md → Severity — this table does not
restate them, only the routing consequence once a level is matched.

| Severity | Routing effect |
|---|---|
| SEV-1 (Critical) | Load `containment.md` immediately, in parallel with triage. Recommend `agents/incident-commander.md` persona. |
| SEV-2 (High) | Load `containment.md` after triage completes. |
| SEV-3 (Moderate) | Load `exploit-triage.md` only; hold `containment.md` until confirmed. |
| SEV-4 (Informational) | Skip containment; suggest a security-audit skill instead. |

SEV-1 always overrides file-loading order below — containment loads in parallel with
triage, never after.

### Axis 3 — Protocol Type

Protocol type changes which containment levers exist and who needs to be looped in.
Ask if not stated: "What kind of protocol is this — DEX/AMM, lending, staking, NFT,
bridge, stablecoin/treasury, or something else?"

| Protocol type | Routing effect |
|---|---|
| AMM / DEX | `containment.md` (pool pause / LP withdrawal freeze section) |
| Lending / borrowing | `containment.md` (market pause / oracle freeze section) |
| Staking / validator-adjacent | `containment.md` (unstake/withdrawal queue section) |
| Bridge | `containment.md` + `forensics.md` (cross-chain trace section) |
| Treasury / DAO / multisig-held funds | `multisig-coordination.md` loads immediately, regardless of severity |
| NFT / marketplace | `containment.md` (listing/escrow freeze section) |
| Unsure / novel | Load `exploit-triage.md` first to identify program structure |

### Axis 4 — Treasury Exposure

Ask if not stated: "Is the treasury or any multisig-controlled funds directly at risk
or already affected?"

- **Yes, at risk or affected** → load `multisig-coordination.md` regardless of severity.
  Treasury exposure always triggers multisig coordination, since recovery actions
  (pausing, migrating, clawing back) require signer quorum.
- **No, isolated to a single pool/vault not treasury-controlled** → `multisig-coordination.md`
  stays unloaded unless containment actions later require an authority only the
  treasury multisig holds.

### Axis 5 — User Impact

Ask if not stated: "Are end users' funds or positions directly affected, or is this
contained to protocol-owned funds?"

- **End users affected** → load `communications.md` early, in parallel with containment.
  User-facing harm raises urgency on disclosure timing and support flow.
- **Protocol-owned funds only, no user impact** → `communications.md` can wait until
  after containment is confirmed; internal/investor comms only for now.

## Progressive Loading Summary

Load files strictly as routing above dictates — never preload the full directory.
Typical SEV-1 treasury incident with user impact loads in this order:

1. `exploit-triage.md` (if type unclear) or skip if type already known
2. `containment.md` + `multisig-coordination.md` (parallel, both required)
3. `communications.md` (parallel — user impact confirmed)
4. `forensics.md` (once containment is underway, not before)
5. `recovery.md` (only after containment confirmed holding)
6. `postmortem.md` (only once incident is declared closed)

A SEV-3/4 incident with no treasury exposure may load only `exploit-triage.md` and,
if a fix is confirmed needed, `containment.md` — nothing else.

## Agents

- `agents/incident-commander.md` — load and adopt this persona for any SEV-1 or SEV-2
  incident, or whenever more than two reference files are active at once. It owns
  sequencing and delegation so the user has one coherent voice coordinating the response.
- `agents/forensic-agent.md` — load only once `forensics.md` is in scope. Handles
  on-chain tracing as a dedicated sub-task so the commander thread isn't cluttered
  with raw transaction data.

## Commands

- `commands/start-incident.md` — initializes a new incident: timestamps Step 0,
  opens an incident log, and runs the Axis 1–5 questions in sequence.
- `commands/generate-postmortem.md` — run only after the incident is declared closed;
  compiles the incident log into the `postmortem.md` structure.

## Rules

`rules/emergency-rules.md` is **always in effect**, on every incident, regardless of
severity or routing path. It is loaded once at the start of any incident and is never
optional. It governs irreversible-action gating (key rotation, fund movement, public
disclosure) and must be checked before the agent recommends or executes any such action.

## Resources

```
solana-incident-response-skill/
├── skill/
│   ├── SKILL.md                       — this file: router and progressive-loading logic
│   ├── exploit-triage.md              — classification, severity, active/inactive status
│   ├── containment.md                 — pause/freeze/revoke actions, escalation tree
│   ├── multisig-coordination.md       — signer mobilization, quorum, fallback (execution only)
│   ├── communications.md              — router for the 3 audience submodules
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
│   └── shared-definitions.md          — canonical terms (severity, status labels, roles)
├── agents/
│   ├── incident-commander.md          — orchestrating persona for SEV-1/SEV-2 incidents
│   └── forensic-agent.md              — specialized on-chain investigation persona
├── commands/
│   ├── start-incident.md              — opens a new incident and runs classification
│   └── generate-postmortem.md         — compiles closed incident into postmortem report
├── rules/
│   └── emergency-rules.md             — always-on safety constraints, never skipped
├── examples/
│   ├── oracle-manipulation.md         — full-lifecycle scenario simulation
│   ├── vault-drain.md                 — full-lifecycle scenario simulation
│   ├── bridge-exploit.md              — full-lifecycle scenario simulation
│   └── compromised-admin.md           — full-lifecycle scenario simulation
├── install.sh
├── README.md
└── LICENSE
```
