const mysql = require('mysql2/promise');
require('dotenv').config();

// Create the connection pool
const pool = mysql.createPool({
  host: process.env.DB_HOST || 'localhost',
  user: process.env.DB_USER || 'root',
  password: process.env.DB_PASSWORD || '',
  database: process.env.DB_NAME || 'whatsapp_clone',
  waitForConnections: true,
  connectionLimit: 10,
  queueLimit: 0
});

// Test connection helper (non-blocking validation on load)
pool.getConnection()
  .then((connection) => {
    console.log('Successfully connected to the MySQL database.');
    connection.release();
  })
  .catch((err) => {
    console.error('Error connecting to the database:', err.message);
  });

module.exports = pool;
