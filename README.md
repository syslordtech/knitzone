# knitzone

Knitting‑job migration from VB6/Access to PostgreSQL + modern web UI.

## Milestone 1 – Completed ✅

| File | Description | Status |
|------|-------------|--------|
| **`knitzone-dashboard.html`** | Self‑contained React 18 dashboard (Tailwind CDN, `clsx`) with a sortable table of mock jobs. | ✅ |
| **`scripts/ExportAccessSchema.vba`** | VBA macro that extracts tables, fields, indexes, relations and queries from the legacy `.mdb`. | ✅ |
| **`db/schema.sql`** | Normalised PostgreSQL target schema (tables, columns, constraints, indexes). | ✅ |
| **`docker-compose.yml`** | Brings up a Postgres container (schema + seed data) and a Node/Express API. | ✅ |
| **`README.md`** | This file – project overview and next‑step guide. | ✅ |
| **`db/seed.sql`** | Sample data to populate the schema after Docker init. | ✅ |
| **`api/server.js`** | Minimal Express + pg API that serves `GET /jobs`. | ✅ |
| **`api/package.json`** | Dependencies (`express`, `pg`) and npm scripts. | ✅ |
| **`api/Dockerfile`** | Build the API service. | ✅ |
| **`scripts/import_access_schema.py`** | Helper to convert Access CSV exports into PostgreSQL `CREATE TABLE` statements. | ✅ |
| **`.github/workflows/ci.yml`** | Basic CI workflow: lint, test, docker compose up, smoke test API. | ✅ |

---

## Database schema (`db/schema.sql`)

| Table | Purpose | Key columns |
|-------|---------|--------------|
| `parties` | Suppliers / customers | `id`, `party_code`, `party_name`, `address`, `phone`, `email`, `gstin`, `created_at` |
| `yarns` | Stocked yarn types | `id`, `yarn_code`, `yarn_name`, `yarn_count`, `color`, `rate_per_kg`, `created_at` |
| `jobs` | Production orders | `id`, `job_no` (unique), `party_id → parties`, `status` (`OPEN`/`IN_PROGRESS`/`CLOSED`/`CANCELLED`), `order_date`, `due_date`, `total_qty`, `total_amount`, `remarks`, `created_at`, `updated_at` |
| `job_items` | Line‑items linking a job to yarns | `id`, `job_id → jobs`, `description`, `yarn_id → yarns`, `quantity`, `rate`, `amount` |
| `deliveries` | Physical delivery records | `id`, `job_id → jobs`, `delivery_date`, `quantity`, `received_by`, `notes`, `created_at` |
| `invoices` | Billing documents | `id`, `invoice_no` (unique), `job_id → jobs`, `party_id → parties`, `invoice_date`, `amount`, `tax_amount`, `total_amount`, `status` (`DRAFT`/`ISSUED`/`PAID`/`CANCELLED`), `created_at` |
| `payments` | Received payments | `id`, `invoice_id → invoices`, `payment_date`, `amount`, `method` (`CASH`/`BANK`/`CHEQUE`/`UPI`), `reference_no`, `notes`, `created_at` |

Indexes are created on foreign‑key columns and frequently‑filtered columns (`status`, `party_id`, etc.) to keep look‑ups fast.

---

## Docker / local development

1. **Prerequisites** – Docker & Docker‑Compose installed.

2. **Start the stack**

```bash
docker compose up -d
```

This does the following:

* Spins up `knitzone-db` (Postgres 16) with the schema and seed data (the `seed.sql` file is copied into Docker’s init directory).
* Builds the `knitzone-api` service from `./api/` and runs `node server.js`.
* The API listens on `http://localhost:3000` and exposes `GET /jobs`.

3. **Verify**

```bash
curl http://localhost:3000/jobs
# → JSON array of the three mock jobs
```

4. **Open the dashboard**

Point a browser to `http://localhost:3000` (the dashboard HTML can be served static or opened directly; it reads `/jobs` from the API).

---

## API (`api/`)

A minimal Express + `pg` service:

* **`server.js`** – connects to the `db` service via `DATABASE_URL`, serves `GET /jobs`.
* **`package.json`** – declares `express` and `pg` dependencies; scripts `npm start` / `npm run dev`.
* **`Dockerfile`** – builds the API image.

The API is deliberately simple so the dashboard can fetch data without authentication for the migration assessment. Later steps can add JWT auth, rate‑limiting, etc.

---

## Running the full flow

```bash
# 1. Bring up infra
docker compose up -d

# 2. (optional) tinker with the DB
docker exec -it knitzone-db psql -U knitzone -d knitzone -c "SELECT * FROM jobs;"

# 3. Test the API
curl http://localhost:3000/jobs

# 4. Open the dashboard
#   - If you have a static server: serve the folder containing knitzone-dashboard.html
#   - Or just open the file; it will try to hit localhost:3000/api/jobs
```

---

## Next steps (Milestone 2 +)

| Goal | What to add |
|------|--------------|
| **Data import from the real Access file** | Run the VBA macro on the `.mdb`, generate `tables.csv` / `indexes.csv`, then use `scripts/import_access_schema.py` to produce a PostgreSQL schema, and bulk‑insert the data. |
| **Full CRUD API** | Extend `server.js` with endpoints for parties, yarns, jobs, invoices, etc., plus validation & error handling. |
| **Authentication** | Add JWT or GitHub‑OAuth middleware to protect the API. |
| **React front‑end enhancements** | Replace the hard‑coded mock data with `fetch('/jobs')`, add forms to create/edit jobs, pagination, filtering. |
| **CI/CD improvements** | Enhance the GitHub Actions workflow with caching, test suites, and deployment steps. |
| **Testing** | Jest + Supertest for the API, Cypress end‑to‑end tests for the dashboard. |

---

## Contributing

1. Fork the repo.
2. Create a branch (`git checkout -b feature/xyz`).
3. Commit your changes (`git commit -m "Add ..."`).
4. Push and open a Pull Request.
