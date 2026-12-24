# Technical Documentation

## Technology stack

- **Ruby on Rails 8.1** monolith (Ruby 3.4.13), PostgreSQL.
- **Hotwire** (Turbo + Stimulus) via importmap, **Tailwind CSS** for the UI.
- **has_secure_password** for authentication (session-based), **Pundit** for authorization.
- **PaperTrail** for the traceable audit history of monitoring reports.
- **Active Storage** for evidence uploads (local disk in dev, Cloudinary in production).
- **chartkick + Chart.js** for commodity price trend charts.
- Deployed on **Render**; database via `DATABASE_URL` (Neon-compatible).

## Architecture

Business logic lives in small, single-purpose objects rather than controllers or models:

```
app/controllers/prudent/          full access (CRUD)
app/controllers/investor_portal/  read-only, scoped to own investments
app/controllers/investee_portal/  read-only, scoped to own business
app/services/                     PublishReport, RecordRepayment, EvaluateRisk, FetchCommodityPrices
app/finders/                      TransactionsFor, PublishedReports
app/forms/                        TransactionForm (deal + milestones)
app/policies/                     Pundit — the access-control layer
```

**Access control** is enforced in one place: `DealPolicy::Scope`, surfaced through the
`TransactionsFor` finder. Prudent sees everything; an investor sees only deals for their
investor; an investee only deals for their business. Investors cannot see each other's
data, and an investee cannot revoke an investor's access (there is no such action — access
is contractual). Each portal's `show` action also re-authorizes the individual record.

**Draft vs published.** Monitoring reports are draft by default and invisible to investors
and investees (`PublishedReports` finder). Publishing (`PublishReport`) is the only thing
that promotes a report's verified volume onto the deal, so unverified data never affects
verified metrics. PaperTrail records creation, verification and amendments.

**Dynamic calculations.** Outstanding exposure, principal repaid and procurement deviation
are always derived from the underlying records (repayments, volumes) — never stored.

**Automated risk.** `EvaluateRisk` flags a procurement shortfall when the deviation exceeds
the deal's threshold. It is idempotent (no duplicate alerts) and auto-resolves when the
shortfall clears. It runs on report publish, on repayment and at seed time.

## External data sources

- **API Ninjas Commodity Price API** — live daily prices for gold, silver, WTI and Brent
  crude (the free plan's coverage), shown with exchange, currency, unit, 24h change and a
  last-updated timestamp.
- The transaction commodities (sesame, soybeans, lithium) are not covered by the free plan,
  so their prices are **clearly labelled as simulated** (as the brief permits), with a
  back-filled history for the trend charts.
- `FetchCommodityPrices` degrades gracefully: any API failure or missing key falls back to
  labelled simulated data, and prices older than 24h are flagged as outdated.

## AI tools used

Built with **Claude Code (Claude Opus)**. It was used to scaffold the domain model,
services, policies and views, to design the staged build, to debug (e.g. the Rails
reserved-word and namespace collisions below), and to write the tests. All code was
reviewed and verified against the brief's expected figures at each step.

## Actual working hours

_<!-- Fill in your actual hours here, e.g. ~10 hours across the build. -->_

## Key decisions and trade-offs

- **Model named `Deal`, shown as "Transaction".** `Transaction` collides with
  ActiveRecord's reserved `transaction` method; `Deal` avoids it while the UI keeps the
  brief's language.
- **Investor/Investee portal modules** are `investor_portal` / `investee_portal` because the
  model names `Investor` / `Investee` occupy those constants. URLs stay `/investor`, `/investee`.
- **Repayments are records, not a column** — outstanding exposure is recomputed, giving a
  full repayment history for free.
- **has_secure_password over Devise** — fewer moving parts, easier to reason about and explain.
- **Simulated pricing is explicit**, never disguised as live data.

## Known limitations

- Free API Ninjas plan covers only metals/crude, so the sample commodities use simulated prices.
- Seed data resets on first deploy; there is no admin UI for managing users or editing deals
  after creation (create-only for transactions).
- No background jobs — commodity prices refresh via the `commodity:refresh` rake task, not a schedule.
- Minimal test coverage focused on critical workflows (models, services, access control).

## To make production-ready

- Scheduled commodity price refresh (cron/`solid_queue`) and multi-source pricing.
- Full CRUD + edit/soft-delete for transactions, users and organisations with audit on all of them.
- Broader test coverage (controller/integration/system) and CI gating on coverage.
- Email notifications for new risk alerts and published reports.
- Rate-limiting, pagination and observability (error tracking, metrics).
