{{flutter_js}}
{{flutter_build_config}}

// Starts the app, and keeps it in the browser for the next starts without a network (see service_worker.js).
(() => {
  const WORKER = 'service_worker.js';
  const TAKE_OVER_TIMEOUT_MS = 3000;

  /** Lets in a version downloaded earlier; returns whether the page reloads with it. */
  async function updated() {
    const waiting = (await navigator.serviceWorker.getRegistration())?.waiting;
    if (!waiting) return false;
    return new Promise((resolve) => {
      const timeout = setTimeout(() => resolve(false), TAKE_OVER_TIMEOUT_MS);
      const finish = (reload) => {
        clearTimeout(timeout);
        resolve(reload);
      };
      navigator.serviceWorker.addEventListener('controllerchange', () => finish(true), { once: true });
      const channel = new MessageChannel();
      channel.port1.onmessage = (event) => {
        if (!event.data) finish(false);
      };
      waiting.postMessage('takeOver', [channel.port2]);
    });
  }

  /** Asks the browser not to delete the songs when space runs low; only for the installed app, since it may ask. */
  function keepData() {
    navigator.storage?.persist?.().catch(() => {});
  }

  async function start() {
    const hasWorker = 'serviceWorker' in navigator;
    if (hasWorker && (await updated().catch(() => false))) {
      location.reload();
      return;
    }
    _flutter.loader.load();
    if (hasWorker) {
      navigator.serviceWorker
        .register(WORKER, { updateViaCache: 'none' })
        .catch((error) => console.warn('The app is not kept for offline use:', error));
    }
    if (matchMedia('(display-mode: standalone)').matches || navigator.standalone === true) keepData();
    addEventListener('appinstalled', keepData);
  }

  start();
})();
