const express = require('express');
const db = require('./db');
require('dotenv').config();

const app = express();
const PORT = process.env.PORT || 5001;

// Middleware for JSON parsing
app.use(express.json());

// Custom CORS Middleware (supports cross-origin requests from Flutter app/emulator)
app.use((req, res, next) => {
  res.header('Access-Control-Allow-Origin', '*');
  res.header('Access-Control-Allow-Headers', 'Origin, X-Requested-With, Content-Type, Accept, Authorization');
  res.header('Access-Control-Allow-Methods', 'GET, POST, PUT, DELETE, OPTIONS');
  if (req.method === 'OPTIONS') {
    return res.sendStatus(200);
  }
  next();
});

// Health check endpoint
app.get('/', (req, res) => {
  res.json({
    success: true,
    message: 'WhatsApp Clone Backend is running!'
  });
});

// GET /api/chats
// Retrieve the list of chats/conversations for a specific user ID
app.get('/api/chats', async (req, res) => {
  // Extract userId from query parameters. Defaults to 1 (seeded Current User) if not provided.
  const userIdParam = req.query.userId;
  
  if (!userIdParam) {
    return res.status(400).json({
      success: false,
      message: 'userId query parameter is required. Example: /api/chats?userId=1'
    });
  }

  const userId = parseInt(userIdParam, 10);
  if (isNaN(userId)) {
    return res.status(400).json({
      success: false,
      message: 'userId must be a valid integer.'
    });
  }

  try {
    // Check if the user exists
    const [userCheck] = await db.query('SELECT id, name FROM users WHERE id = ?', [userId]);
    if (userCheck.length === 0) {
      return res.status(404).json({
        success: false,
        message: `User with ID ${userId} not found.`
      });
    }

    // SQL query to fetch conversations where this user is a participant.
    // For each conversation, fetch the other participant's details and the latest message.
    const query = `
      SELECT 
        c.id AS conversation_id,
        other_u.id AS user_id,
        other_u.name AS name,
        other_u.profile_pic AS profile_pic,
        m.text AS last_message,
        m.created_at AS last_message_time
      FROM conversation_participants cp
      JOIN conversations c ON cp.conversation_id = c.id
      JOIN conversation_participants other_cp ON other_cp.conversation_id = c.id AND other_cp.user_id != cp.user_id
      JOIN users other_u ON other_cp.user_id = other_u.id
      LEFT JOIN (
        SELECT m1.*
        FROM messages m1
        INNER JOIN (
          SELECT conversation_id, MAX(id) AS max_id
          FROM messages
          GROUP BY conversation_id
        ) m2 ON m1.id = m2.max_id
      ) m ON m.conversation_id = c.id
      WHERE cp.user_id = ?
      ORDER BY COALESCE(m.created_at, c.created_at) DESC;
    `;

    const [rows] = await db.query(query, [userId]);

    res.json({
      success: true,
      currentUser: userCheck[0],
      data: rows
    });

  } catch (error) {
    console.error('Error fetching chat list:', error);
    res.status(500).json({
      success: false,
      message: 'An error occurred while fetching the chat list.',
      error: error.message
    });
  }
});

// Start server
app.listen(PORT, () => {
  console.log(`Server is running on port ${PORT}`);
});
