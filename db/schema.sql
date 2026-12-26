-- ============================================================
-- KnitZone – PostgreSQL target schema
-- Converted from the legacy Access (VB6) schema export.
-- ============================================================

CREATE TABLE parties (
    id              SERIAL PRIMARY KEY,
    party_code      VARCHAR(20)  NOT NULL UNIQUE,
    party_name      VARCHAR(200) NOT NULL,
    address         TEXT,
    phone           VARCHAR(50),
    email           VARCHAR(100),
    gstin           VARCHAR(20),
    created_at      TIMESTAMPTZ  NOT NULL DEFAULT NOW()
);

CREATE TABLE yarns (
    id              SERIAL PRIMARY KEY,
    yarn_code       VARCHAR(20)  NOT NULL UNIQUE,
    yarn_name       VARCHAR(200) NOT NULL,
    yarn_count      VARCHAR(50),
    color           VARCHAR(50),
    rate_per_kg     NUMERIC(12,2),
    created_at      TIMESTAMPTZ  NOT NULL DEFAULT NOW()
);

CREATE TABLE jobs (
    id              SERIAL PRIMARY KEY,
    job_no          VARCHAR(30)  NOT NULL UNIQUE,
    party_id        INTEGER      NOT NULL REFERENCES parties(id),
    status          VARCHAR(20)  NOT NULL DEFAULT 'OPEN'
                    CHECK (status IN ('OPEN', 'IN_PROGRESS', 'CLOSED', 'CANCELLED')),
    order_date      DATE         NOT NULL DEFAULT CURRENT_DATE,
    due_date        DATE,
    total_qty       NUMERIC(14,2) NOT NULL DEFAULT 0,
    total_amount    NUMERIC(14,2) NOT NULL DEFAULT 0,
    remarks         TEXT,
    created_at      TIMESTAMPTZ  NOT NULL DEFAULT NOW(),
    updated_at      TIMESTAMPTZ  NOT NULL DEFAULT NOW()
);

CREATE TABLE job_items (
    id              SERIAL PRIMARY KEY,
    job_id          INTEGER      NOT NULL REFERENCES jobs(id) ON DELETE CASCADE,
    description     VARCHAR(200) NOT NULL,
    yarn_id         INTEGER      REFERENCES yarns(id),
    quantity        NUMERIC(14,2) NOT NULL DEFAULT 0,
    rate            NUMERIC(12,2) NOT NULL DEFAULT 0,
    amount          NUMERIC(14,2) NOT NULL DEFAULT 0,
    created_at      TIMESTAMPTZ  NOT NULL DEFAULT NOW()
);

CREATE TABLE deliveries (
    id              SERIAL PRIMARY KEY,
    job_id          INTEGER      NOT NULL REFERENCES jobs(id) ON DELETE CASCADE,
    delivery_date   DATE         NOT NULL DEFAULT CURRENT_DATE,
    quantity        NUMERIC(14,2) NOT NULL DEFAULT 0,
    received_by     VARCHAR(100),
    notes           TEXT,
    created_at      TIMESTAMPTZ  NOT NULL DEFAULT NOW()
);

CREATE TABLE invoices (
    id              SERIAL PRIMARY KEY,
    invoice_no      VARCHAR(30)  NOT NULL UNIQUE,
    job_id          INTEGER      REFERENCES jobs(id),
    party_id        INTEGER      NOT NULL REFERENCES parties(id),
    invoice_date    DATE         NOT NULL DEFAULT CURRENT_DATE,
    amount          NUMERIC(14,2) NOT NULL DEFAULT 0,
    tax_amount      NUMERIC(14,2) NOT NULL DEFAULT 0,
    total_amount    NUMERIC(14,2) NOT NULL DEFAULT 0,
    status          VARCHAR(20)  NOT NULL DEFAULT 'DRAFT'
                    CHECK (status IN ('DRAFT', 'ISSUED', 'PAID', 'CANCELLED')),
    created_at      TIMESTAMPTZ  NOT NULL DEFAULT NOW()
);

CREATE TABLE payments (
    id              SERIAL PRIMARY KEY,
    invoice_id      INTEGER      NOT NULL REFERENCES invoices(id) ON DELETE CASCADE,
    payment_date    DATE         NOT NULL DEFAULT CURRENT_DATE,
    amount          NUMERIC(14,2) NOT NULL DEFAULT 0,
    method          VARCHAR(20)  NOT NULL DEFAULT 'CASH'
                    CHECK (method IN ('CASH', 'BANK', 'CHEQUE', 'UPI')),
    reference_no    VARCHAR(50),
    notes           TEXT,
    created_at      TIMESTAMPTZ  NOT NULL DEFAULT NOW()
);

CREATE INDEX idx_jobs_party      ON jobs(party_id);
CREATE INDEX idx_jobs_status     ON jobs(status);
CREATE INDEX idx_job_items_job   ON job_items(job_id);
CREATE INDEX idx_deliveries_job  ON deliveries(job_id);
CREATE INDEX idx_invoices_party  ON invoices(party_id);
CREATE INDEX idx_payments_invoice ON payments(invoice_id);
