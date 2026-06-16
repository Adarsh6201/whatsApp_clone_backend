const mysql = require('mysql2/promise');
const fs = require('fs');
const path = require('path');
require('dotenv').config();

async function setup() {
  // Connect to the server without selecting a database first
  const connection = await mysql.createConnection({
    host: process.env.DB_HOST || 'localhost',
    user: process.env.DB_USER || 'root',
    password: process.env.DB_PASSWORD || '',
    multipleStatements: true // Allows executing the entire schema.sql file at once
  });

  console.log('Connected to MySQL server. Reading schema.sql...');
  
  const schemaPath = path.join(__dirname, 'schema.sql');
  const sql = fs.readFileSync(schemaPath, 'utf8');

  console.log('Initializing database and seeding mock data...');
  await connection.query(sql);
  
  console.log('Database "whatsapp_clone" setup and seeding completed successfully!');
  await connection.end();
}

setup().catch(err => {
  console.error('Failed to set up database:', err);
  process.exit(1);
});
