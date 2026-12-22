
require('dotenv').config();

const express = require('express');
const cors = require('cors');
const crypto = require('crypto');

const { admin, db, messaging } = require('./firebase-admin');

const app = express();

app.use(cors());
app.use(express.json());

const PORT = process.env.PORT || 3000;

const FOOTBALL_API_TOKEN = process.env.FOOTBALL_API_TOKEN;
const DAILY_API_KEY = process.env.DAILY_API_KEY;
const DAILY_DOMAIN = (process.env.DAILY_DOMAIN || '').replace(/\/$/, '');

const FOOTBALL_API = 'https://api.football-data.org/v4';
const DAILY_API = 'https://api.daily.co/v1';

// ========================================
// 1. FIREBASE AUTHENTICATION
// ========================================

async function verifyFirebaseToken(req, res, next) {
  try {
    const authHeader = req.headers.authorization || '';

    if (!authHeader.startsWith('Bearer ')) {
      return res.status(401).json({
        error: 'Missing authentication token',
      });
    }

    const idToken = authHeader.substring(7);
    const decoded = await admin.auth().verifyIdToken(idToken);

    req.user = decoded;
    next();
  } catch (error) {
    console.error('Authentication error:', error.message);

    return res.status(401).json({
      error: 'Invalid authentication token',
    });
  }
}

// ========================================
// 2. DAILY API HELPER
// ========================================

async function dailyRequest(endpoint, body) {
  const response = await fetch(`${DAILY_API}${endpoint}`, {
    method: 'POST',
    headers: {
      Authorization: `Bearer ${DAILY_API_KEY}`,
      'Content-Type': 'application/json',
    },
    body: JSON.stringify(body),
  });

  const result = await response.json();

  if (!response.ok) {
    console.error('Daily API error:', result);

    throw new Error(
      result.info || result.error || 'Daily API request failed'
    );
  }

  return result;
}

// ========================================
// 3. HEALTH CHECK
// ========================================

app.get('/health', (req, res) => {
  res.json({
    status: 'Backend is running',
  });
});

// ========================================
// 4. FOOTBALL MATCHES
// ========================================

app.get('/api/matches', async (req, res) => {
  try {
    if (!FOOTBALL_API_TOKEN) {
      return res.status(500).json({
        error: 'Football API token is missing',
      });
    }

    const response = await fetch(`${FOOTBALL_API}/matches`, {
      headers: {
        'X-Auth-Token': FOOTBALL_API_TOKEN,
      },
    });

    const data = await response.json();

    if (!response.ok) {
      return res.status(response.status).json(data);
    }

    res.json(data);
  } catch (error) {
    console.error('Matches error:', error);

    res.status(500).json({
      error: 'Could not load matches',
    });
  }
});

// ========================================
// 5. COMPETITION STANDINGS
// ========================================

app.get('/api/competitions/:code/standings', async (req, res) => {
  try {
    if (!FOOTBALL_API_TOKEN) {
      return res.status(500).json({
        error: 'Football API token is missing',
      });
    }

    const code = encodeURIComponent(req.params.code);

    const response = await fetch(
      `${FOOTBALL_API}/competitions/${code}/standings`,
      {
        headers: {
          'X-Auth-Token': FOOTBALL_API_TOKEN,
        },
      }
    );

    const data = await response.json();

    if (!response.ok) {
      return res.status(response.status).json(data);
    }

    res.json(data);
  } catch (error) {
    console.error('Standings error:', error);

    res.status(500).json({
      error: 'Could not load standings',
    });
  }
});

// ========================================
// 6. CHAT PUSH NOTIFICATIONS
// ========================================

app.post(
  '/api/notifications/chat',
  verifyFirebaseToken,
  async (req, res) => {
    try {
      const senderId = req.user.uid;
      const { chatId, receiverId, message } = req.body;

      if (!chatId || !receiverId || senderId === receiverId) {
        return res.status(400).json({
          error: 'Invalid chat information',
        });
      }

      const chatDoc = await db.collection('chats').doc(chatId).get();

      if (!chatDoc.exists) {
        return res.status(404).json({
          error: 'Chat not found',
        });
      }

      const participants = chatDoc.data().participants || [];

      if (
        !participants.includes(senderId) ||
        !participants.includes(receiverId)
      ) {
        return res.status(403).json({
          error: 'Not a chat participant',
        });
      }

      const receiverDoc = await db
        .collection('users')
        .doc(receiverId)
        .get();

      const fcmToken = receiverDoc.data()?.fcmToken;

      if (!fcmToken) {
        return res.status(404).json({
          error: 'Receiver has no FCM token',
        });
      }

      const senderDoc = await db
        .collection('publicProfiles')
        .doc(senderId)
        .get();

      const senderName = senderDoc.data()?.name || 'New message';

      const messageBody =
        typeof message === 'string' && message.trim()
          ? message.trim()
          : 'You received a new message';

      const response = await messaging.send({
        token: fcmToken,

        notification: {
          title: senderName,
          body: messageBody,
        },

        data: {
          type: 'chat',
          chatId: String(chatId),
          senderId: String(senderId),
        },

        webpush: {
          headers: {
            Urgency: 'high',
          },

          notification: {
            title: senderName,
            body: messageBody,
            icon: '/icons/Icon-192.png',
            badge: '/icons/Icon-192.png',
            tag: `chat-${chatId}`,
            renotify: true,
          },

          fcmOptions: {
            link: '/',
          },
        },
      });

      console.log('Push notification sent:', response);

      res.json({
        success: true,
        messageId: response,
      });
    } catch (error) {
      console.error('Chat notification error:', error);

      res.status(500).json({
        error: 'Could not send notification',
      });
    }
  }
);

// ========================================
// 7. START VIDEO CALL
// ========================================

app.post(
  '/api/video-calls/start',
  verifyFirebaseToken,
  async (req, res) => {
    try {
      if (!DAILY_API_KEY || !DAILY_DOMAIN) {
        return res.status(500).json({
          error: 'Daily configuration is missing',
        });
      }

      const callerId = req.user.uid;

      const {
        receiverId,
        chatId,
        callerName,
        receiverName,
      } = req.body;

      if (!receiverId || !chatId || callerId === receiverId) {
        return res.status(400).json({
          error: 'Invalid call information',
        });
      }

      // Verify that both users belong to this chat.
      const chatDoc = await db.collection('chats').doc(chatId).get();

      if (!chatDoc.exists) {
        return res.status(404).json({
          error: 'Chat not found',
        });
      }

      const participants = chatDoc.data().participants || [];

      if (
        !participants.includes(callerId) ||
        !participants.includes(receiverId)
      ) {
        return res.status(403).json({
          error: 'Not a chat participant',
        });
      }

      // Generate a unique room.
      const callId = crypto.randomUUID();
      const roomName = `matchday-${callId}`;

      const now = Math.floor(Date.now() / 1000);
      const expiresAt = now + 2 * 60 * 60;

      // Create a private Daily room.
      const room = await dailyRequest('/rooms', {
        name: roomName,
        privacy: 'private',

        properties: {
          exp: expiresAt,
          max_participants: 2,
        },
      });

      // Generate caller token.
      const callerTokenResult = await dailyRequest(
        '/meeting-tokens',
        {
          properties: {
            room_name: roomName,
            user_name: callerName || 'MatchDay User',
            user_id: callerId,
            exp: expiresAt,
          },
        }
      );

      // Generate receiver token.
      const receiverTokenResult = await dailyRequest(
        '/meeting-tokens',
        {
          properties: {
            room_name: roomName,
            user_name: receiverName || 'MatchDay User',
            user_id: receiverId,
            exp: expiresAt,
          },
        }
      );

      // Save public call invitation.
      const callRef = db
        .collection('chats')
        .doc(chatId)
        .collection('calls')
        .doc(callId);

      await callRef.set({
        callerId,
        receiverId,
        callerName: callerName || 'MatchDay User',
        roomUrl: room.url,
        status: 'ringing',
        createdAt: new Date(),
        expiresAt,
      });

      // Save receiver token separately.
      // Flutter clients must not be allowed to read this collection.
      await db.collection('videoCallSecrets').doc(callId).set({
        receiverId,
        receiverToken: receiverTokenResult.token,
        expiresAt,
      });

      console.log('Daily room created:', roomName);

      res.json({
        success: true,
        callId,
        roomUrl: room.url,
        callerToken: callerTokenResult.token,
      });
    } catch (error) {
      console.error('Video call start error:', error);

      res.status(500).json({
        error: 'Could not start video call',
        details: error.message,
      });
    }
  }
);

// ========================================
// 8. JOIN VIDEO CALL
// ========================================

app.post(
  '/api/video-calls/join',
  verifyFirebaseToken,
  async (req, res) => {
    try {
      const receiverId = req.user.uid;
      const { chatId, callId } = req.body;

      if (!chatId || !callId) {
        return res.status(400).json({
          error: 'Missing call information',
        });
      }

      const callRef = db
        .collection('chats')
        .doc(chatId)
        .collection('calls')
        .doc(callId);

      const callDoc = await callRef.get();

      if (!callDoc.exists) {
        return res.status(404).json({
          error: 'Call not found',
        });
      }

      const call = callDoc.data();

      if (
        call.receiverId !== receiverId ||
        call.status !== 'ringing'
      ) {
        return res.status(403).json({
          error: 'You cannot join this call',
        });
      }

      const now = Math.floor(Date.now() / 1000);

      if (call.expiresAt <= now) {
        await callRef.update({
          status: 'expired',
        });

        return res.status(410).json({
          error: 'Call has expired',
        });
      }

      const secretDoc = await db
        .collection('videoCallSecrets')
        .doc(callId)
        .get();

      if (!secretDoc.exists) {
        return res.status(404).json({
          error: 'Call token not found',
        });
      }

      const secret = secretDoc.data();

      if (secret.receiverId !== receiverId) {
        return res.status(403).json({
          error: 'Invalid receiver token',
        });
      }

      await callRef.update({
        status: 'accepted',
        acceptedAt: new Date(),
      });

      res.json({
        success: true,
        roomUrl: call.roomUrl,
        receiverToken: secret.receiverToken,
      });
    } catch (error) {
      console.error('Video call join error:', error);

      res.status(500).json({
        error: 'Could not join video call',
      });
    }
  }
);

// ========================================
// 9. START SERVER
// ========================================

app.listen(PORT, () => {
  console.log(`MatchDay backend running at http://localhost:${PORT}`);
});
