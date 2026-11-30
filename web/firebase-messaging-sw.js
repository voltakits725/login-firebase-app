importScripts("https://www.gstatic.com/firebasejs/10.13.2/firebase-app-compat.js");
importScripts("https://www.gstatic.com/firebasejs/10.13.2/firebase-messaging-compat.js");

firebase.initializeApp({
    apiKey: 'AIzaSyBhOFPhMmuNLsxii5vY_jFOuNrxIioA-6A',
    appId: '1:1077289885627:web:64c65b956b246a9b86ae9e',
    messagingSenderId: '1077289885627',
    projectId: 'login-firebase-app-1798',
    authDomain: 'login-firebase-app-1798.firebaseapp.com',
    storageBucket: 'login-firebase-app-1798.firebasestorage.app',
});

const messaging = firebase.messaging();

messaging.onBackgroundMessage((payload) => {
  console.log("[firebase-messaging-sw.js] Pesan background diterima:", payload);
  const title = payload.notification?.title || "Notifikasi Baru";
  const options = {
    body: payload.notification?.body || "",
    data: payload.data || {}
  };
  self.registration.showNotification(title, options);
});