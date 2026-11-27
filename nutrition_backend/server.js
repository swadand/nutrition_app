// server.js
const express = require('express');
const mysql = require('mysql2');
const bcrypt = require('bcryptjs');
const jwt = require('jsonwebtoken');
const cors = require('cors');
require('dotenv').config();

const app = express();
app.use(express.json());
app.use(cors());

// Database Connection
const pool = mysql.createPool({
    host: process.env.DB_HOST,
    user: process.env.DB_USER,
    password: process.env.DB_PASSWORD,
    database: process.env.DB_NAME,
    waitForConnections: true,
    connectionLimit: 10,
    queueLimit: 0
});

const promisePool = pool.promise();

// --- AUTHENTICATION ROUTES ---

// 1. Register (User or Admin)
app.post('/api/auth/register', async (req, res) => {
    try {
        const { name, email, password, role } = req.body;
        
        // Hash password
        const salt = await bcrypt.genSalt(10);
        const hashedPassword = await bcrypt.hash(password, salt);

        // Insert into DB
        const [result] = await promisePool.query(
            'INSERT INTO users (name, email, password_hash, role) VALUES (?, ?, ?, ?)',
            [name, email, hashedPassword, role || 'user']
        );

        // Create default goals for the user
        await promisePool.query(
            'INSERT INTO user_goals (user_id) VALUES (?)',
            [result.insertId]
        );

        res.status(201).json({ message: 'User created successfully' });
    } catch (error) {
        if (error.code === 'ER_DUP_ENTRY') {
            return res.status(400).json({ error: 'Email already exists' });
        }
        res.status(500).json({ error: error.message });
    }
});

// 2. Login
app.post('/api/auth/login', async (req, res) => {
    try {
        const { email, password } = req.body;

        // Find user
        const [users] = await promisePool.query('SELECT * FROM users WHERE email = ?', [email]);
        if (users.length === 0) return res.status(400).json({ error: 'Invalid email or password' });

        const user = users[0];

        // Check password
        const validPassword = await bcrypt.compare(password, user.password_hash);
        if (!validPassword) return res.status(400).json({ error: 'Invalid email or password' });

        // Generate JWT
        const token = jwt.sign(
            { id: user.id, role: user.role }, 
            process.env.JWT_SECRET, 
            { expiresIn: '7d' }
        );

        res.json({ token, user: { id: user.id, name: user.name, email: user.email, role: user.role } });
    } catch (error) {
        res.status(500).json({ error: error.message });
    }
});

// --- MIDDLEWARE ---
// This verifies the token sent from the Flutter app
const authenticateToken = (req, res, next) => {
    const authHeader = req.headers['authorization'];
    const token = authHeader && authHeader.split(' ')[1]; // Bearer <token>

    if (!token) return res.sendStatus(401);

    jwt.verify(token, process.env.JWT_SECRET, (err, user) => {
        if (err) return res.sendStatus(403);
        req.user = user;
        next();
    });
};

// --- PROTECTED ROUTES ---

// Get current user's dashboard data (For Screen 1 in your image)
app.get('/api/dashboard', authenticateToken, async (req, res) => {
    try {
        // 1. Fetch the user's name based on the ID in the token
        const [users] = await promisePool.query('SELECT name FROM users WHERE id = ?', [req.user.id]);
        
        // 2. Get goals
        const [goals] = await promisePool.query('SELECT * FROM user_goals WHERE user_id = ?', [req.user.id]);
        
        // 3. Get today's log
        const today = new Date().toISOString().split('T')[0];
        const [logs] = await promisePool.query('SELECT * FROM daily_logs WHERE user_id = ? AND log_date = ?', [req.user.id, today]);

        res.json({
            userName: users[0]?.name || 'User',
            goals: goals[0],
            todayLog: logs[0] || { calories_burned: 0, water_consumed_ml: 0 }
        });
    } catch (error) {
        res.status(500).json({ error: error.message });
    }
});

// 3. Update Water Intake
app.post('/api/water', authenticateToken, async (req, res) => {
    try {
        const { water_consumed_ml } = req.body;
        const today = new Date().toISOString().split('T')[0];

        // Insert a new log if one doesn't exist for today, otherwise update it
        await promisePool.query(`
            INSERT INTO daily_logs (user_id, log_date, water_consumed_ml) 
            VALUES (?, ?, ?) 
            ON DUPLICATE KEY UPDATE water_consumed_ml = ?
        `, [req.user.id, today, water_consumed_ml, water_consumed_ml]);

        res.json({ message: 'Water updated successfully' });
    } catch (error) {
        res.status(500).json({ error: error.message });
    }
});

// Start Server
const PORT = process.env.PORT || 3000;
app.listen(PORT, () => {
    console.log(`Server running on port ${PORT}`);
});