{{flutter_js}}
{{flutter_build_config}}

async function startUlush() {
  if ('serviceWorker' in navigator) {
    try {
      const registration = await navigator.serviceWorker.getRegistration(document.baseURI);
      const workerUrl = new URL('flutter_service_worker.js', document.baseURI);
      const isOldFlutterWorker = (worker) => {
        if (!worker) return false;
        const url = new URL(worker.scriptURL);
        return url.origin === workerUrl.origin && url.pathname === workerUrl.pathname;
      };
      if (registration && [registration.active, registration.waiting, registration.installing]
          .some(isOldFlutterWorker)) {
        const controlled = isOldFlutterWorker(navigator.serviceWorker.controller);
        const removed = await registration.unregister();
        if (controlled && removed) {
          window.location.reload();
          return;
        }
      }
    } catch (error) {
      console.error('Could not remove the old Flutter service worker:', error);
    }
  }
  await _flutter.loader.load({
    config: {
      canvasKitBaseUrl: new URL('canvaskit/', document.baseURI).href,
    },
  });
}

startUlush().catch((error) => {
  console.error('Flutter startup failed:', error);
  window.ulushStartupFailed();
});
