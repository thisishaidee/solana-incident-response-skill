# Communications — Public-Facing Templates

<!-- ID: COMMS_PUBLIC -->
<!-- ANCHORS:
USERS_TEMPLATE
PUBLIC_X_TEMPLATE
DISCORD_TELEGRAM
-->

Submodule of `communications.md` — loaded by the router for the open public: end users,
X/Twitter, Discord, Telegram. These are the highest-stakes templates for tone, since the
audience is largest and least controlled. This file produces drafts only; every template
is a starting point for human review, not a publish-ready output.

---

## 1. Users
<!-- #USERS_TEMPLATE -->

This is the highest-stakes audience for tone: people may have funds at risk, and panic or
distrust compounds quickly. Be plain, specific, and avoid corporate hedging language —
this audience can tell the difference and reacts badly to it.

**Step 1 — Minimal warning (SEV-1, active, within minutes):**
> ⚠️ We are investigating a security incident on [protocol]. Please do not interact with
> [specific contract/frontend] until further notice. We will update this within [time].

**Step 2 — Fuller update (once containment confirmed):**
> Update on the [protocol] security incident:
>
> - What happened: [plain-language, one paragraph — avoid jargon where possible]
> - Is it still happening: No — [action] has stopped further loss as of [time].
> - Were you affected: [how users can check, e.g. "if you held a position in X pool
>   between [time] and [time], your funds may be affected — check {tool/link}"]
> - What we're doing: [forensics/recovery in progress, postmortem to follow]
> - What you should do: [specific actions only if genuinely needed — e.g. revoke
>   approvals via a named reputable tool; do not tell users to "stay calm," show them
>   what to check instead]
>
> We'll share a full writeup once we have complete information. We will not have all the
> answers immediately, and we won't guess at numbers we haven't confirmed.

**Never** promise reimbursement, a specific recovery amount, or a specific timeline for
made-whole compensation in a user-facing template — those commitments require legal and
leadership sign-off and belong in `recovery.md`'s scope, not here.

---

## 2. Public X (Twitter) Announcements
<!-- #PUBLIC_X_TEMPLATE -->

Short, factual, and sequenced as a thread, not a single dense post. Match the protocol's
established public communication style — direct, human, factual — over polished PR
phrasing; these read better and are trusted more than corporate-voice statements in this
context.

**SEV-1 — Immediate holding tweet (within minutes of confirming active exploit):**
> We're aware of unusual activity on [protocol] and are investigating. Out of caution,
> please don't interact with [contract/app] right now. More info shortly. 🧵

**SEV-1/2 — Follow-up thread once contained:**
> 1/ Update on what happened today: [protocol] was affected by [plain description] at
> approximately [time UTC]. We've [action taken] and the issue is now contained.
>
> 2/ Estimated impact: [confirmed figure only — if not yet confirmed, say "we're still
> assessing exact exposure and will share a number once verified, not before"].
>
> 3/ What we've done: [pause/freeze/revoke — whatever's true], [forensics started].
>
> 4/ If you interacted with [specific contract] between [time] and [time], [specific
> action users should take, or "you are not affected" if confirmed].
>
> 5/ We'll publish a full incident report within [X days]. Thank you for your patience —
> we'll keep updating this thread as we know more, not all at once at the end.

**SEV-3 — Lower-key single post or short thread:**
> We identified and resolved a [type] issue on [protocol] earlier today. No user funds
> were affected. [One-line technical summary if appropriate]. Full details in our
> postmortem: [link, once ready].

**Tone rules for all public posts:**
- Never say "we take security seriously" or similar boilerplate — it reads as evasive
  in this context; show the action taken instead of asserting a value.
- Never speculate publicly about attacker identity before forensics confirms it.
- Never commit to a dollar figure for reimbursement before legal/leadership has signed
  off — say "we're working on a plan" rather than a specific promise.
- Update the same thread rather than starting new ones — fragmenting the timeline across
  multiple posts erodes trust faster than a slower but consistent single thread.

---

## 3. Discord / Telegram
<!-- #DISCORD_TELEGRAM -->

These are the primary real-time channels for most crypto communities — often faster
and higher-volume than X, and where panic and misinformation spread fastest since
anyone can post. Templates assume a pinned/announcement post plus active moderation,
not a single fire-and-forget message.

### 3.1 Discord emergency announcement

Post in the main announcement channel, then pin it. Use `@here` rather than
`@everyone` unless every member needs the ping — `@everyone` reads as more alarming
than necessary below SEV-1.

**SEV-1 — Active:**
> 🚨 **SECURITY INCIDENT — ACTIVE** 🚨
> We're investigating unusual activity on [protocol]. **Do not interact with [contract /
> app] right now.**
> Status: Investigating. Updates here as we have them — do not trust any other channel
> claiming to speak for the team.
> Mods: see pinned mod instructions below before responding to questions.

**Follow-up once contained:**
> **Update — [protocol] incident contained**
> [Plain description of what happened] at approx [time UTC]. [Action taken] stopped
> further loss as of [time]. Estimated impact: [confirmed figure, or "still assessing —
> will not guess"]. If you interacted with [contract] between [time]–[time], [specific
> check/action, or "you are not affected"]. Full writeup to follow.

### 3.2 Telegram pinned alert

Telegram's flat structure means the pinned message does more work than a Discord
announcement channel — keep it current as the single source of truth, editing the
same message rather than posting new ones where the platform allows it.

> 📌 **[Protocol] Security Notice — [timestamp UTC]**
> Status: [ACTIVE / CONTAINED / RESOLVED]
> [1–2 sentence factual summary]
> **Action needed from you:** [specific, or "none — for your safety, avoid interacting
> with {contract/app} until this is updated"]
> This message will be edited as the situation develops. Ignore unpinned claims about
> this incident, including ones claiming to be from the team.

### 3.3 Moderator instructions

Distribute to mods/community managers immediately when either template above goes live —
mods are the front line for panic and misinformation and need authority to act, not just
information to relay.

- **Do not speculate.** If asked something not covered by the pinned message, say "we
  don't have confirmed information on that yet" — never guess, even to reassure.
- **Lock or slow-mode the general channel** if volume becomes unmanageable, but keep a
  dedicated incident-questions channel open and monitored — silence reads worse than
  slow-moding the loudest channel.
- **Remove and report phishing immediately.** Active incidents reliably attract copycat
  scams — treat any DM offering to "help recover funds," or any link not in the pinned
  message, as hostile by default.
- **Do not answer questions about compensation, timelines, or attacker identity** —
  redirect to the pinned message; these belong to `recovery.md` and `forensics.md`.
- **Escalate coordinated panic or brigading to the incident commander**, not the
  general community — that's a comms-strategy call, not a moderation one.

---

## Handoff

Once initial public messages across X, Discord, and Telegram are drafted and sent for
human review/approval, this submodule's job is done for the acute phase. Recurring
updates follow the same templates at reduced frequency. Controlled-audience
communication (signers, investors, exchanges, press) is handled separately in
`communications/internal.md`; the full incident report referenced in several templates
above is produced by `postmortem.md`, not here.
