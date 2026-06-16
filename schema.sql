-- Create Database if not exists
CREATE DATABASE IF NOT EXISTS whatsapp_clone;
USE whatsapp_clone;

-- Drop tables if they exist in reverse order of dependencies
DROP TABLE IF EXISTS messages;
DROP TABLE IF EXISTS conversation_participants;
DROP TABLE IF EXISTS conversations;
DROP TABLE IF EXISTS users;

-- 1. Users Table
CREATE TABLE users (
    id INT AUTO_INCREMENT PRIMARY KEY,
    name VARCHAR(100) NOT NULL,
    phone VARCHAR(20) NOT NULL UNIQUE,
    profile_pic VARCHAR(500) DEFAULT NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- 2. Conversations Table
CREATE TABLE conversations (
    id INT AUTO_INCREMENT PRIMARY KEY,
    is_group BOOLEAN DEFAULT FALSE,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- 3. Conversation Participants Table
CREATE TABLE conversation_participants (
    conversation_id INT NOT NULL,
    user_id INT NOT NULL,
    PRIMARY KEY (conversation_id, user_id),
    FOREIGN KEY (conversation_id) REFERENCES conversations(id) ON DELETE CASCADE,
    FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE
);

-- 4. Messages Table
CREATE TABLE messages (
    id INT AUTO_INCREMENT PRIMARY KEY,
    conversation_id INT NOT NULL,
    sender_id INT NOT NULL,
    text TEXT NOT NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (conversation_id) REFERENCES conversations(id) ON DELETE CASCADE,
    FOREIGN KEY (sender_id) REFERENCES users(id) ON DELETE CASCADE
);

-- -------------------------------------------------------------
-- Seed Data
-- -------------------------------------------------------------

-- Insert Users (User ID 1 will be the Current User for testing)
INSERT INTO users (id, name, phone, profile_pic) VALUES
(1, 'Current User', '+919000000000', 'https://images.unsplash.com/photo-1535713875002-d1d0cf377fde?auto=format&fit=crop&w=150&h=150&q=80'),
(2, 'Brother', '+919876543210', 'https://images.unsplash.com/photo-1599566150163-29194dcaad36?auto=format&fit=crop&w=150&h=150&q=80'),
(3, 'Sister', '+919876543211', 'https://images.unsplash.com/photo-1494790108377-be9c29b29330?auto=format&fit=crop&w=150&h=150&q=80'),
(4, 'Mother', '+919876543212', 'https://images.unsplash.com/photo-1544005313-94ddf0286df2?auto=format&fit=crop&w=150&h=150&q=80'),
(5, 'Father', '+919876543213', 'https://images.unsplash.com/photo-1507003211169-0a1dd7228f2d?auto=format&fit=crop&w=150&h=150&q=80'),
(6, 'Friend', '+919876543214', 'https://images.unsplash.com/photo-1522075469751-3a6694fb2f61?auto=format&fit=crop&w=150&h=150&q=80');

-- Create Conversations
-- Conversation 1: Current User (1) and Brother (2)
-- Conversation 2: Current User (1) and Sister (3)
-- Conversation 3: Current User (1) and Mother (4)
-- Conversation 4: Current User (1) and Father (5)
-- Conversation 5: Current User (1) and Friend (6)
INSERT INTO conversations (id, is_group) VALUES
(1, FALSE),
(2, FALSE),
(3, FALSE),
(4, FALSE),
(5, FALSE);

-- Assign Participants to Conversations
INSERT INTO conversation_participants (conversation_id, user_id) VALUES
-- Conversation 1
(1, 1), (1, 2),
-- Conversation 2
(2, 1), (2, 3),
-- Conversation 3
(3, 1), (3, 4),
-- Conversation 4
(4, 1), (4, 5),
-- Conversation 5
(5, 1), (5, 6);

-- Insert Messages for Conversations
-- Message timestamps are staggered to check ordering
INSERT INTO messages (conversation_id, sender_id, text, created_at) VALUES
-- Conversation 1 (Brother)
(1, 2, 'Hey, did you finish the assignment?', '2026-06-16 10:00:00'),
(1, 1, 'Not yet, working on it.', '2026-06-16 10:05:00'),
(1, 2, 'Let me know if you need help!', '2026-06-16 10:10:00'),

-- Conversation 2 (Sister)
(2, 3, 'Are we still going out today?', '2026-06-16 11:30:00'),
(2, 1, 'Yes, around 6 PM.', '2026-06-16 11:32:00'),
(2, 3, 'Great, see you then!', '2026-06-16 11:35:00'),

-- Conversation 3 (Mother)
(3, 4, 'Call me when you are free.', '2026-06-16 12:15:00'),

-- Conversation 4 (Father)
(4, 5, 'Send me the document please.', '2026-06-16 09:00:00'),
(4, 1, 'Sent on mail.', '2026-06-16 09:15:00'),

-- Conversation 5 (Friend)
(5, 6, 'Hey! Let\'s play games tonight.', '2026-06-16 14:00:00');
