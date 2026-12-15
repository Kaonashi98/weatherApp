import { spawnSync } from 'node:child_process';
import {
  cpSync,
  existsSync,
  mkdirSync,
  readFileSync,
  readdirSync,
  writeFileSync,
  rmSync,
} from 'node:fs';
import { resolve, join } from 'node:path';
import { fileURLToPath } from 'node:url';

const root = fileURLToPath(new URL('../', import.meta.url));
const windows = process.platform === 'win32';
const version = '3.44.6';
const sdk = process.env.FLUTTER_ROOT;
let flutter = sdk ? join(sdk, 'bin', windows ? 'flutter.bat' : 'flutter') : 'flutter';
const run = (command, args, cwd = root) => {
  const shell = windows && (command === 'flutter' || /\.(bat|cmd)$/i.test(command));
  const executable = shell && command.includes(' ') ? `"${command}"` : command;
  const result = spawnSync(executable, args, { cwd, stdio: 'inherit', shell });
  if (result.error || result.status !== 0)
    throw result.error ?? new Error(`${command} failed (${result.status})`);
};
const probe = spawnSync(flutter, ['--version'], { shell: windows, encoding: 'utf8' });
if (probe.error || probe.status !== 0) {
  const localSdk = resolve(root, '.flutter-sdk');
  if (!existsSync(join(localSdk, 'bin', 'flutter'))) {
    run('git', [
      'clone',
      '--depth',
      '1',
      '--branch',
      version,
      'https://github.com/flutter/flutter.git',
      localSdk,
    ]);
  }
  flutter = join(localSdk, 'bin', 'flutter');
}
const app = resolve(root, 'flutter_app');
run(flutter, ['pub', 'get', '--enforce-lockfile'], app);
run(
  flutter,
  [
    'build',
    'web',
    '--target=lib/main.dart',
    '--release',
    '--no-wasm-dry-run',
    '--no-web-resources-cdn',
    '--pwa-strategy=none',
  ],
  app,
);
const output = resolve(root, 'dist', 'weather-app', 'browser');
// Only the fixed, regenerable build directory, never source or user data.
rmSync(output, { recursive: true, force: true });
mkdirSync(output, { recursive: true });
cpSync(resolve(app, 'build', 'web'), output, { recursive: true });
cpSync(resolve(root, 'public', 'privacy.html'), join(output, 'privacy.html'));
cpSync(
  resolve(app, 'assets', 'fonts', 'roboto_license.txt'),
  join(output, 'assets', 'roboto-license.txt'),
);
const revision = JSON.parse(readFileSync(join(output, 'version.json'), 'utf8')).build_number;
const stamp = `${revision}-${Date.now()}`;
const files = [
  '/',
  '/index.html',
  '/home.css',
  '/weather.css',
  '/flutter_bootstrap.js',
  '/flutter.js',
  '/main.dart.js',
  '/manifest.json',
  '/icons/Icon-192.png',
  '/canvaskit/canvaskit.js',
  '/canvaskit/canvaskit.wasm',
  '/canvaskit/chromium/canvaskit.js',
  '/canvaskit/chromium/canvaskit.wasm',
  '/assets/FontManifest.json',
  '/assets/fonts/MaterialIcons-Regular.otf',
  '/storage-migration.js',
];
function addFiles(directory, prefix) {
  for (const item of readdirSync(directory, { withFileTypes: true })) {
    // The dashboard never displays the full-size assets of the native scene.
    // Do not download those in parallel with a user's first forecast.
    if (prefix === '/assets/assets' && ['condizioni_atmosferiche', 'branding'].includes(item.name))
      continue;
    if (prefix === '/assets/assets/images' && item.name === 'weatherapp-logo-cropped.png') continue;
    const url = `${prefix}/${item.name}`;
    if (item.isDirectory()) addFiles(join(directory, item.name), url);
    else if (!files.includes(url)) files.push(url);
  }
}
// Cache assets before declaring installation complete, including font weights,
// weather images and Chromium's optimized CanvasKit engine.
addFiles(join(output, 'assets'), '/assets');
writeFileSync(
  join(output, 'sw.js'),
  `
const CACHE = 'weatherapp-${stamp}';
self.addEventListener('install', event => { event.waitUntil(caches.open(CACHE).then(cache => cache.addAll(${JSON.stringify(files)})).then(() => self.skipWaiting())); });
self.addEventListener('activate', event => { event.waitUntil(caches.keys().then(keys => Promise.all(keys.filter(key => key.startsWith('weatherapp-') && key !== CACHE).map(key => caches.delete(key)))).then(() => self.clients.claim())); });
self.addEventListener('fetch', event => {
 const url = new URL(event.request.url);
 if (event.request.method !== 'GET' || url.origin !== self.location.origin || url.pathname.startsWith('/api/')) return;
 if (url.pathname.startsWith('/assets/assets/images/') && url.pathname.endsWith('.webp')) {
  event.respondWith(caches.open(CACHE).then(async cache => (await cache.match(event.request)) || fetch(event.request)));
  return;
 }
 event.respondWith(fetch(event.request).then(response => {
  if (response.ok) { const clone = response.clone(); caches.open(CACHE).then(cache => cache.put(event.request, clone)); }
  return response;
 }).catch(async () => (await caches.match(event.request)) || (event.request.mode === 'navigate' ? caches.match('/index.html') : Response.error())));
});
`,
);
console.log(`WeatherApp web: ${output}`);
run(process.execPath, ['tools/verify-web.mjs']);
