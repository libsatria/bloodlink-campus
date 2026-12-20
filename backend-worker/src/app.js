
/* ============================================================
   app.js - Konfigurasi Express app
   ============================================================ */

const express = require('express');
const cors = require('cors');
const helmet = require('helmet');

const logger = require('./utils/logger');
const errorHandler = require('./middlewares/errorHandler');

// Import routes
const authRoutes = require('./routes/authRoutes');
const userRoutes = require('./routes/userRoutes');
const healthRoutes = require('./routes/healthRoutes');
const bloodRequestRoutes = require('./routes/bloodRequestRoutes');

const app = express();

if (process.env.NODE_ENV === 'production') {
    app.set('trust proxy', 1);
}

// ============================================================
// MIDDLEWARES GLOBAL
// ============================================================

// Security HTTP headers
app.use(helmet());

// ============================================================
// CORS CONFIGURATION
// ============================================================

const allowedOrigins = (process.env.CLIENT_URL || '')
    .split(',')
    .map((origin) => origin.trim())
    .filter(Boolean);

app.use(cors({
    origin: (origin, callback) => {
        // Izinkan aplikasi non-browser seperti Flutter Mobile
        if (!origin) {
            return callback(null, true);
        }

        if (allowedOrigins.includes(origin)) {
            return callback(null, true);
        }

        return callback(new Error('Origin tidak diizinkan oleh CORS'));
    },
    methods: ['GET', 'POST', 'PUT', 'PATCH', 'DELETE', 'OPTIONS'],
    allowedHeaders: ['Content-Type', 'Authorization'],
    credentials: true
}));

// ============================================================
// BODY PARSER
// ============================================================

// Parse JSON body
app.use(express.json({ limit: '1mb' }));

// Parse URL-encoded body
app.use(express.urlencoded({
    extended: true,
    limit: '1mb'
}));

// ============================================================
// REQUEST LOGGING
// ============================================================

app.use((req, res, next) => {
    logger.request(`${req.method} ${req.originalUrl}`);
    next();
});

// ============================================================
// ROUTES
// ============================================================

// Health check
app.use('/api/health', healthRoutes);

// Authentication
app.use('/api/auth', authRoutes);

// User
app.use('/api/users', userRoutes);

// Blood Requests
app.use('/api/blood-requests', bloodRequestRoutes);

// ============================================================
// ROOT ROUTE
// ============================================================

app.get('/', (req, res) => {
    res.json({
        name: 'BloodLink Campus API',
        version: '1.0.0',
        description: 'Backend API untuk aplikasi sharing donor darah kampus',
        documentation: '/api/health',
        endpoints: {
            auth: '/api/auth',
            users: '/api/users',
            bloodRequests: '/api/blood-requests'
        }
    });
});

// ============================================================
// 404 HANDLER
// ============================================================

app.use((req, res) => {
    res.status(404).json({
        success: false,
        message: 'Route tidak ditemukan.'
    });
});

// ============================================================
// GLOBAL ERROR HANDLER
// ============================================================

app.use(errorHandler);

module.exports = app;
