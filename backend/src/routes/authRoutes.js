
const express = require('express');

const router = express.Router();

const {
    register,
    login,
    getMe
} = require('../controllers/authController');

const authenticateToken = require('../middlewares/authMiddleware');

const {
    loginLimiter,
    registerLimiter
} = require('../middlewares/rateLimitMiddleware');

// POST /api/auth/register
router.post('/register', registerLimiter, register);

// POST /api/auth/login
router.post('/login', loginLimiter, login);

// GET /api/auth/me (memerlukan JWT)
router.get('/me', authenticateToken, getMe);

module.exports = router;
