// Jembatan Web Push untuk PWA Catetin.
// Dipanggil dari Dart lewat `push_service_web.dart`; semua hasil dikirim
// sebagai string JSON supaya mudah dibaca di Dart.
(function () {
  var supported =
    'serviceWorker' in navigator &&
    'PushManager' in window &&
    'Notification' in window;

  function urlBase64ToUint8Array(base64String) {
    var padding = '='.repeat((4 - (base64String.length % 4)) % 4);
    var base64 = (base64String + padding)
      .replace(/-/g, '+')
      .replace(/_/g, '/');
    var rawData = window.atob(base64);
    var outputArray = new Uint8Array(rawData.length);
    for (var i = 0; i < rawData.length; ++i) {
      outputArray[i] = rawData.charCodeAt(i);
    }
    return outputArray;
  }

  function requestPermission() {
    return new Promise(function (resolve) {
      try {
        var result = Notification.requestPermission(function (permission) {
          resolve(permission);
        });
        if (result && typeof result.then === 'function') {
          result.then(resolve).catch(function () {
            resolve(Notification.permission);
          });
        }
      } catch (_) {
        resolve(Notification.permission);
      }
    });
  }

  window.catetinPush = {
    get supported() {
      return supported;
    },
    get permission() {
      return supported ? Notification.permission : 'unsupported';
    },
    subscribe: async function (vapidPublicKey) {
      if (!supported) {
        return JSON.stringify({ ok: false, error: 'unsupported' });
      }
      if (!vapidPublicKey) {
        return JSON.stringify({ ok: false, error: 'vapid_missing' });
      }
      try {
        var permission = Notification.permission;
        if (permission === 'default') {
          permission = await requestPermission();
        }
        if (permission !== 'granted') {
          return JSON.stringify({
            ok: false,
            error: permission === 'denied' ? 'denied' : 'default',
          });
        }
        var registration = await navigator.serviceWorker.ready;
        var subscription = await registration.pushManager.getSubscription();
        if (!subscription) {
          subscription = await registration.pushManager.subscribe({
            userVisibleOnly: true,
            applicationServerKey: urlBase64ToUint8Array(vapidPublicKey),
          });
        }
        var json = subscription.toJSON();
        if (
          !json ||
          !json.keys ||
          !json.keys.p256dh ||
          !json.keys.auth ||
          !subscription.endpoint
        ) {
          return JSON.stringify({ ok: false, error: 'no_keys' });
        }
        return JSON.stringify({
          ok: true,
          endpoint: subscription.endpoint,
          p256dh: json.keys.p256dh,
          auth: json.keys.auth,
        });
      } catch (error) {
        return JSON.stringify({
          ok: false,
          error: String((error && error.message) || error),
        });
      }
    },
    unsubscribe: async function () {
      if (!supported) {
        return JSON.stringify({ ok: true, endpoint: null });
      }
      try {
        var registration = await navigator.serviceWorker.ready;
        var subscription = await registration.pushManager.getSubscription();
        if (!subscription) {
          return JSON.stringify({ ok: true, endpoint: null });
        }
        var endpoint = subscription.endpoint;
        await subscription.unsubscribe();
        return JSON.stringify({ ok: true, endpoint: endpoint });
      } catch (error) {
        return JSON.stringify({
          ok: false,
          error: String((error && error.message) || error),
        });
      }
    },
  };
})();
