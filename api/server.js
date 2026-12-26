const express = require('express');
const { Pool } = require('pg');

const pool = new Pool({
  user: 'knitzone',
  host: 'db',
  database: 'knitzone',
  password: 'knitzone',
  port: 5432,
});

const app = express();
app.use(express.json());

app.get('/jobs', async (req, res) => {
  try {
    const { rows } = await pool.query('SELECT * FROM jobs');
    res.json(rows);
  } catch (err) {
    console.error(err);
    res.status(500).json({ error: err.message });
  }
});

const PORT = process.env.PORT || 3000;
app.listen(PORT, () => {
  console.log(`API running on http://localhost:${PORT}`);
});
