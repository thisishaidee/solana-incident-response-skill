# Communications — Internal & Controlled-Audience Templates

<!-- ID: COMMS_INTERNAL -->
<!-- ANCHORS:
SEQUENCING_PRINCIPLE
MULTISIG_SIGNERS_TEMPLATE
INVESTORS_TEMPLATE
EXCHANGE_COORDINATION
MEDIA_PRESS
-->

Submodule of `communications.md` — loaded by the router for audiences where the message
is controlled, gated, or going to a known, named recipient rather than the open public.
This file produces drafts only; every template is a starting point for human review, not
a publish-ready output. See `communications.md` for severity-based disclosure posture
(→ shared-definitions.md → Severity) and the full audience-sequencing rationale.

---

## 0. Sequencing Principle (applies across all audiences)
<!-- #SEQUENCING_PRINCIPLE -->

Order of disclosure matters more than speed alone. Default sequence, adjusted by severity:

1. **Multisig signers** — need to know before anyone, since they may need to act.
2. **Internal team** — engineering, support, leadership aligned before anything external.
3. **Ecosystem partners / integrators** (→ `communications/partners.md`) — privately
   warned before the public, especially if their users or protocol are exposed through
   composability.
4. **Investors** — informed in parallel with or just after partners, before public.
5. **Public** (→ `communications/public.md`) — last, once the above are aligned and the
   holding statement has been reviewed.

**Exception:** if funds are actively draining and public users could still lose money by
not knowing (e.g., a malicious frontend is still live), a minimal public warning to
*stop interacting with the protocol* can jump ahead of investor/partner notification —
protecting users from further loss outranks sequencing norms. State this exception
explicitly when it applies; don't silently skip steps.

---

## 1. Multisig Signers
<!-- #MULTISIG_SIGNERS_TEMPLATE -->

Fastest, most information-dense channel — assume signers are technical and time-pressured.
For the actual signing workflow this message supports, see `multisig-coordination.md` —
this file only covers what gets said, not how signatures get collected.

**Initial page (SEV-1/2):**
> 🚨 SECURITY INCIDENT — [protocol name] — signature needed
> Status: [ACTIVE / CONTAINED / INVESTIGATING]
> What happened: [one-sentence factual summary]
> Action needed: [exact instruction — e.g. "approve pause tx at {link}, 2-of-3 needed"]
> Do NOT: discuss in any public or semi-public channel until cleared.
> Commander: [name/handle], reachable at [channel]

**Follow-up once action is taken:**
> Update: [action] executed, tx {signature}. Current status: [contained/still active].
> Next needed action: [specify, or "standing by, will update in 15 min"].

Keep every signer message factual and action-oriented. Do not include speculation about
root cause or attacker identity in this channel until forensics confirms it — unconfirmed
theories shared even internally can leak and become "confirmed" rumors.

---

## 2. Investors
<!-- #INVESTORS_TEMPLATE -->

Slightly more context than partners get — investors often relay to their own
LPs/stakeholders — but still no speculation beyond what's confirmed.

**SEV-1/2:**
> Subject: [Protocol] — security incident update
>
> Team,
>
> Flagging a security incident in progress / recently contained on [protocol]. Here's
> what we know as of [HH:MM UTC]:
>
> - What happened: [factual, one paragraph max]
> - Status: [active / contained]
> - Estimated exposure: [confirmed figure, or "still being assessed — will not speculate"]
> - User impact: [yes/no, and how]
> - What we've done: [containment actions taken]
> - What's next: [forensics / recovery / postmortem, with rough timing if known]
>
> We will send another update by [specific time — commit to a cadence, even if the
> update is "no material change"]. Please hold this confidential until we coordinate
> public timing — happy to get on a call if useful.
>
> [Name], on behalf of the incident response team

**SEV-3/4:** A shorter version of the above is usually sufficient; omit the cadence
commitment if the issue is already fully resolved with no ongoing risk.

---

## 3. Exchange Coordination
<!-- #EXCHANGE_COORDINATION -->

Used once `forensics.md` has traced attacker funds toward an identifiable centralized
exchange deposit address. This is a Tier 3 escalation per `containment.md`'s escalation
tree — initiate only through that tier, with the incident commander's awareness, not as
a unilateral action by whoever is handling comms. This template covers what gets
communicated to the exchange; the decision to escalate to Tier 3 belongs to
`containment.md`, not to this file.

**Template — exchange security/compliance contact:**
> Subject: Urgent — stolen funds traced to your platform, freeze/flag request
>
> This is [name/role] from [protocol] security response team, contact: [verified
> channel].
>
> We are responding to an active exploit of [protocol] on Solana. Forensic tracing
> ([source: forensics.md record]) shows funds moving toward what we believe is a
> deposit address on your platform.
>
> - **Suspected attacker wallet(s):** [address(es)]
> - **Asset(s) involved:** [token/mint, amount]
> - **Transaction signature(s):** [signature(s), with explorer links]
> - **Destination address on your platform (if identified):** [address]
> - **Urgency:** [HIGH — funds may convert/withdraw imminently / MODERATE — funds
>   stationary as of {time}]
>
> **Request:** Please flag and, if your policy allows, freeze the receiving account
> pending further information, and let us know what documentation you require to
> proceed (law enforcement report, sworn statement, etc.).
>
> We can provide the full forensic record on request. Please treat this as time-
> sensitive — happy to get on a call immediately.

**Notes:**
- Send only confirmed data from `forensics.md` — no inferred wallet attribution; an
  exchange acting on a wrong address escalates harm rather than containing it.
- Most exchanges require a law enforcement contact or case number to freeze funds, not
  just a protocol request — loop in legal/law enforcement (`containment.md` Tier 3) in
  parallel, not after.
- One outbound message per exchange, from one designated contact — duplicate emails
  from different team members create inconsistent threads.

---

## 4. Media / Press
<!-- #MEDIA_PRESS -->

For inbound journalist requests during an active incident. Purpose is consistency — one
person, one set of facts, rather than team members improvising independently.

**Standard holding response (any inbound press inquiry during an active or recently
contained incident):**
> Thank you for reaching out. We're aware of [protocol]'s security incident and are
> actively responding. Here's what we can confirm as of [time UTC]:
>
> - [1–2 confirmed facts only — status, whether it's contained, nothing else]
>
> We're not able to speculate beyond what's confirmed above. We'll share a full incident
> report at [link/ETA] once our investigation is complete. For further comment, please
> reach [single named contact / email] — we're routing all press through one channel to
> keep information accurate and consistent.

**Rules:**
- **One spokesperson, named explicitly internally**, even if informally — every other
  team member's correct response to a reporter is to redirect to that person, not to
  answer themselves, even with good intentions.
- **Never go off the confirmed-facts script**, even on background or "off the record" —
  off-the-record incident details have a way of becoming on-the-record, and an incident
  is the worst time to discover that the hard way.
- **Do not confirm or deny attacker identity, exact loss figures, or compensation plans**
  to press before those are confirmed and approved per `recovery.md` and the relevant
  severity posture in `communications.md` → Severity-Based Disclosure Posture — this
  holds even if the reporter claims to already have the information from another source.

---

## Handoff

Once initial messages across all controlled-audience channels are drafted and sent for
human review/approval, this submodule's job is done for the acute phase. Recurring
updates follow the same templates at reduced frequency. Public-facing communication is
handled separately in `communications/public.md`; the full incident report referenced
in several templates above is produced by `postmortem.md`, not here.
