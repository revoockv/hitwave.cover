'use strict';

// Keeps the app in the browser, so that it opens without a network. tool/build_web.sh writes the files of the build
// and their hashes into FILES; a plain `flutter build web` leaves it empty, and then everything comes from the network.
//
// A file is kept under its hash: an update downloads only what changed, and the version in use keeps its own files
// until the new one takes over. The new one waits until flutter_bootstrap.js lets it in at the next start.
const FILES = {/*FILES*/};

const APP_CACHE = 'hitwave-app';
// Letters and symbols missing from the fonts of the app; Flutter loads them from here when a text needs them.
const FONT_CACHE = 'hitwave-fonts';
const FONT_ORIGIN = 'https://fonts.gstatic.com';
const INDEX = 'index.html';

const scope = new URL(self.registration.scope);

const keyOf = (path) => new URL(`${path}?hash=${encodeURIComponent(FILES[path])}`, scope).href;

/** Path of `url` inside the build, or `null` when it is not a file of the app. */
function pathOf(url) {
  if (url.origin !== scope.origin || !url.pathname.startsWith(scope.pathname)) return null;
  const path = decodeURIComponent(url.pathname.slice(scope.pathname.length)) || INDEX;
  return Object.hasOwn(FILES, path) ? path : null;
}

async function install() {
  const cache = await caches.open(APP_CACHE);
  const kept = new Set((await cache.keys()).map((request) => request.url));
  await Promise.all(
    Object.keys(FILES)
      .filter((path) => !kept.has(keyOf(path)))
      .map(async (path) => {
        // The hash refuses a file of another version, when the site is updated during the download. Some hosts add
        // something of their own to the page, so it is not checked.
        const options = path === INDEX ? {} : { integrity: FILES[path] };
        const response = await fetch(new URL(path, scope), { cache: 'no-cache', ...options });
        if (!response.ok) throw new Error(`${path}: ${response.status}`);
        await cache.put(keyOf(path), await withoutRedirect(response));
      }),
  );
}

/** A page load refuses an answer that was redirected (some hosts send index.html to /). */
async function withoutRedirect(response) {
  return response.redirected ? new Response(await response.blob(), { headers: response.headers }) : response;
}

async function activate() {
  const cache = await caches.open(APP_CACHE);
  const current = new Set(Object.keys(FILES).map(keyOf));
  for (const request of await cache.keys()) {
    if (!current.has(request.url)) await cache.delete(request);
  }
  await self.clients.claim();
}

async function fromCache(path, request) {
  const cache = await caches.open(APP_CACHE);
  return (await cache.match(keyOf(path))) ?? fetch(request);
}

async function font(request) {
  const cache = await caches.open(FONT_CACHE);
  const kept = await cache.match(request);
  if (kept) return kept;
  const response = await fetch(request);
  if (response.ok) await cache.put(request, response.clone());
  return response;
}

self.addEventListener('install', (event) => event.waitUntil(install()));

self.addEventListener('activate', (event) => event.waitUntil(activate()));

self.addEventListener('fetch', (event) => {
  const request = event.request;
  if (request.method !== 'GET') return;
  const url = new URL(request.url);
  if (url.origin === FONT_ORIGIN) {
    event.respondWith(font(request));
    return;
  }
  const path = pathOf(url);
  if (path !== null) event.respondWith(fromCache(path, request));
});

// The starting page asks to let the new version in. With the app open in another tab too, it waits: that tab still
// runs the old one. Answers whether the new version takes over.
self.addEventListener('message', (event) => {
  if (event.data !== 'takeOver') return;
  event.waitUntil(
    (async () => {
      const open = await self.clients.matchAll({ type: 'window', includeUncontrolled: true });
      const alone = open.length <= 1;
      event.ports[0].postMessage(alone);
      if (alone) await self.skipWaiting();
    })(),
  );
});
