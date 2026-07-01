# Communications — Ecosystem Partners & Integrators

<!-- ID: COMMS_PARTNERS -->
<!-- ANCHORS:
PARTNERS_TEMPLATE
-->

Submodule of `communications.md` — loaded by the router for any protocol or service
that reads this protocol's state, price, or composes on top of it. Private, direct
outreach — not a public tag. This file produces drafts only; every template is a
starting point for human review, not a publish-ready output.

---

## 1. Ecosystem Partners / Integrators
<!-- #PARTNERS_TEMPLATE -->

For any protocol/service reading this protocol's state, price, or composing on top of
it. Private, direct outreach — not a public tag.

**SEV-1/2 — Active or recently contained:**
> Subject: [Protocol] security incident — action may be needed on your end
>
> Hi [partner team],
>
> We're responding to a security incident affecting [protocol/contract address].
> Status: [active / contained as of HH:MM UTC].
>
> If your protocol reads price/state from [specific contract or feed], we recommend
> pausing that integration until we confirm full containment. We'll follow up the moment
> we have more clarity, target within [X hours].
>
> This is not yet public. Please hold disclosure on your end until we coordinate timing,
> unless your own users are at immediate risk — in that case, protect your users first.
>
> Direct contact: [name, channel]

**SEV-3 — Lower severity, precautionary:**
> Quick heads-up: we identified and contained a [type] issue on [contract]. No confirmed
> impact to integrators, but flagging in case you read from [specific account/feed]. Happy
> to share more detail on a call if useful.

**Integrator pause notice — when a specific dependency must stop reading from this
protocol:**
> Subject: [Protocol] — please pause your integration with [specific contract/feed]
>
> We've identified a security issue affecting [specific contract/feed] and recommend
> you pause any integration reading from it until we confirm containment. This affects:
> [specific data — price feed, LP token valuation, state reads]. We expect to have an
> update within [timeframe]. Direct contact for fast-moving questions: [name, channel].

**Dependency warning — when the *protocol* is the one depending on a third party that's
behaving unexpectedly (oracle, bridge, RPC), rather than the reverse:**
> Internal/partner note: we're seeing unexpected behavior from [oracle/bridge/RPC
> provider] that may be contributing to this incident. We've [contacted them directly /
> are working around it via {action}]. This is being tracked as part of the external
> dependency review in the eventual postmortem, not treated as a separate incident
> unless it independently escalates.

---

## Handoff

Once partner and integrator messages are drafted and sent for human review/approval,
this submodule's job is done for the acute phase. Recurring updates follow the same
templates at reduced frequency. Public-facing and controlled-audience communication are
handled separately in `communications/public.md` and `communications/internal.md`.
