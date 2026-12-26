const express = require('express');
const { Pool } = require('pg');
const { generateToken, authenticateToken } = require('./auth');

const pool = new Pool({
  user: 'knitzone',
  host: 'db',
  database: 'knitzone',
  password: 'knitzone',
  port: 5432,
});

const app = express();
app.use(express.json());

// Simple in-memory user for demo (password not stored)
const USERS = { admin: 'password123' }; // in real app use hashed passwords

app.post('/login', (req, res) => {
  const { username, password } = req.body;
  const storedPassword = USERS[username];
  if (!storedPassword || storedPassword !== password) {
    return res.status(401).json({ error: 'Invalid credentials' });
  }
  const token = generateToken({ username });
  res.json({ token });
});

// Protect routes with JWT middleware
app.use('/jobs', authenticateToken);

// GET /jobs – return all jobs (protected)
app.get('/jobs', async (req, res) => {
  try {
    const { rows } = await pool.query('SELECT * FROM jobs');
    res.json(rows);
  } catch (err) {
    console.error(err);
    res.status(500).json({ error: err.message });
  }
});

// Optional: POST /jobs to create a new job (protected)
app.post('/jobs', async (req, res) => {
  const { job_no, party_id, status, order_date, due_date, total_qty, total_amount, remarks } = req.body;
  if (!job_no || !party_id) {
    return res.status(400).json({ error: 'job_no and party_id are required' });
  }
  const now = new Date();
  try {
    const result = await pool.query(
      `INSERT INTO jobs (job_no, party_id, status, order_date, due_date, total_qty, total_amount, remarks, created_at, updated_at)
       VALUES ($1,$2,$3,$4,$5,$6,$7,$8,$9, NOW())
       RETURNING *`,
      [job_no, party_id, status || 'OPEN', order_date, due_date, total_qty, total_amount, remarks]
    );
    res.status(201).json(result.rows[0]);
  } catch (err) {
    console.error(err);
    res.status(500).json({ error: err.message });
  }
});

const PORT = process.env.PORT || 3000;
app.listen(PORT, () => {
  console.log(`API running on http://localhost:${PORT}`);
});
