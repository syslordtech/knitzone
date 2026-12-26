const jwt = require('jsonwebtoken');

const generateToken = (user) => {
  return jwt.sign(user, process.env.JWT_SECRET || 'super-secret-key', { expiresIn: '1h' });
};

const authenticateToken = (req, res, next) => {
  const authHeader = req.headers['authorization'];
  const token = authHeader && authHeader.split(' ')[1]; // Bearer <token>
  if (!token) return res.sendStatus(401); // unauthenticated

  jwt.verify(token, process.env.JWT_SECRET || 'super-secret-key', (err, user) => {
    if (err) return res.sendStatus(403); // forbidden
    req.user = user;
    next();
  });
};

module.exports = { generateToken, authenticateToken };
