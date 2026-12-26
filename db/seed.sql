-- Seed data for the KnitZone PostgreSQL schema
-- Run after the schema has been applied

-- Insert parties (required by jobs foreign key)
INSERT INTO parties (party_code, party_name, address, phone, email, gstin) VALUES
  ('PSR01', 'P.S.R GARMENTS', '123 Textile Street', '555-1234', 'contact@psrgarments.com', 'GST1234567890'),
  ('VIK02', 'VIKAS KNITWEAR', '45 Wool Road', '555-5678', 'info@vikasknitwear.com', 'GST9876543210'),
  ('JMH03', 'J.M. HOSIERY FACTORY', '78 Cotton Ave', '555-8765', 'sales@jmhosiery.com', 'GST5555555555');

-- Insert jobs (references parties.id)
INSERT INTO jobs (job_no, party_id, status, order_date, due_date, total_qty, total_amount, remarks) VALUES
  ('JOB-001', 1, 'OPEN', '2025-04-10', '2025-05-10', 1500.00, 4500.00, 'First sample run'),
  ('JOB-002', 2, 'IN_PROGRESS', '2025-04-12', '2025-05-20', 2300.00, 6900.00, 'Mid‑season order'),
  ('JOB-003', 3, 'CLOSED', '2025-03-28', '2025-04-15', 1200.00, 3600.00, 'Completed delivery');

-- Insert yarns (optional, can be used by job_items)
INSERT INTO yarns (yarn_code, yarn_name, yarn_count, color, rate_per_kg) VALUES
  ('YC01', 'Cotton Count 20s', '20s', 'White', 180.50),
  ('YC02', 'Polyester blend', '10s', 'Black', 220.00),
  ('YC03', 'Merino wool', '15s', 'Grey', 310.75);

-- Insert job_items (links jobs and yarns)
INSERT INTO job_items (job_id, description, yarn_id, quantity, rate, amount) VALUES
  (1, 'Basic T‑shirt', 1, 500.00, 180.50, 90250.00),
  (1, 'Polo shirt', 2, 300.00, 220.00, 66000.00),
  (2, 'Sweater', 3, 400.00, 310.75, 124300.00),
  (3, 'Socks', NULL, 2000.00, 0, 0);
