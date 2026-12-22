
importScripts(
  'https://www.gstatic.com/firebasejs/10.13.2/firebase-app-compat.js'
);

importScripts(
  'https://www.gstatic.com/firebasejs/10.13.2/firebase-messaging-compat.js'
);

firebase.initializeApp({
  apiKey: 'YOUR_EXISTING_FIREBASE_WEB_API_KEY',
  authDomain: 'matchday-4979d.firebaseapp.com',
  projectId: 'matchday-4979d',
  storageBucket: 'matchday-4979d.firebasestorage.app',
  messagingSenderId: '850081344172',
  appId: '1:850081344172:web:4784a7033c2749988b4d09',
});

const messaging = firebase.messaging();

messaging.onBackgroundMessage((payload) => {
  console.log('Background message received:', payload);

  const title =
    payload.notification?.title ||
    payload.data?.title ||
    'MatchDay';

  const options = {
    body:
      payload.notification?.body ||
      payload.data?.body ||
      'You have a new message',
    icon: '/icons/Icon-192.png',
    badge: '/icons/Icon-192.png',
    data: payload.data || {},
    tag: payload.data?.chatId || 'matchday-message',
  };

  return self.registration.showNotification(title, options);
});

self.addEventListener('notificationclick', (event) => {
  event.notification.close();

  event.waitUntil(
    clients.openWindow('/')
  );
});
