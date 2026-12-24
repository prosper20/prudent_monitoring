# Prudent Monitoring

Transaction monitoring and portfolio intelligence platform with three role-based
portals: **Prudent** (internal team), **Investor**, and **Investee**. Prudent records
transactions on behalf of investees; those records are compulsorily shared with the
authorised investor.

See [DOCS.md](DOCS.md) for the technology stack, architecture and technical decisions.

## Requirements

- Ruby 3.4.13
- Docker (for local PostgreSQL)

## Getting started

```bash
# 1. Start PostgreSQL
docker compose up -d

# 2. Install dependencies
bundle install

# 3. Create, migrate and seed the database
bin/rails db:prepare db:seed

# 4. Run the app
bin/rails server
```

Visit http://localhost:3000.

### Environment variables

Copy `.env.example` to `.env` (git-ignored) to configure optional settings:

- `DATABASE_URL` - point development at a remote Postgres (e.g. Neon). Leave unset for local Docker.
- `COMMODITY_API_KEY` - [API Ninjas](https://api-ninjas.com) key for live commodity prices. Without it, prices are clearly-labelled simulated data.
- `CLOUDINARY_URL` - Cloudinary credentials for persistent evidence uploads. Without it, uploads use local disk.

## Test credentials

All accounts use the password `password`.

| Role     | Email                       | Sees                                    |
|----------|-----------------------------|-----------------------------------------|
| Prudent  | `admin@prudent.test`        | All transactions                        |
| Investor | `investor.a@prudent.test`   | Alpha (Sesame) + Horizon (Soybeans)     |
| Investor | `investor.b@prudent.test`   | Meridian (Lithium)                      |
| Investee | `alpha@prudent.test`        | Alpha Commodities only                  |
| Investee | `meridian@prudent.test`     | Meridian Minerals only                  |

The two investor accounts demonstrate strict data separation.

## Tests

```bash
bin/rails test
```

## Deployment

Configured for Render via `render.yaml` (PostgreSQL through `DATABASE_URL`, e.g. Neon).
Set `RAILS_MASTER_KEY`, `DATABASE_URL`, `COMMODITY_API_KEY` and `CLOUDINARY_URL` in the
service environment. The build runs migrations and seeds on first deploy.
