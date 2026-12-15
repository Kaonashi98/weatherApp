import { readFileSync, existsSync } from 'node:fs';
import { resolve } from 'node:path';
import { Script } from 'node:vm';
import assert from 'node:assert/strict';

const root = resolve('dist/weather-app/browser');
const worker = readFileSync(resolve(root, 'sw.js'), 'utf8');
new Script(worker);
const urls = JSON.parse(worker.match(/cache\.addAll\((\[[^\n]*\])\)/)[1]);
for (const url of urls) {
  const file = url === '/' ? 'index.html' : url.slice(1);
  assert.ok(existsSync(resolve(root, file)), `Missing offline dependency: ${url}`);
}
const html = readFileSync(resolve(root, 'index.html'), 'utf8');
const main = readFileSync(resolve(root, 'main.dart.js'), 'utf8');
assert.doesNotMatch(main, /DOM intervals | \/ isolated=/, 'Scroll profiler found in release build');
assert.ok(urls.includes('/home.css') && html.includes('href="home.css"'));
assert.ok(urls.includes('/weather.css') && html.includes('href="weather.css"'));
const brandAssets = ['dawn.webp', 'dawn-banner.webp', 'weatherapp-logo-web.webp'];
for (const name of brandAssets) {
  const url = '/assets/assets/images/' + name;
  assert.ok(urls.includes(url), 'Missing offline brand image ' + name);
  assert.ok(html.includes(url.slice(1)), 'Missing startup image ' + name);
}
assert.ok(!urls.some(url => url.endsWith('.symbols') || url.includes('condizioni_atmosferiche/')));
assert.ok(html.includes('prefers-reduced-motion'));
assert.ok(html.includes('flutter-first-frame'));
assert.ok(html.includes('flutter_bootstrap.js'));
assert.ok(!html.includes('app-root'));
assert.ok(!html.includes('main-TFXBUYEM'));
assert.equal(JSON.parse(readFileSync(resolve(root, 'manifest.json'), 'utf8')).name, 'WeatherApp');
assert.equal(
  readFileSync(resolve(root, 'privacy.html'), 'utf8'),
  readFileSync('public/privacy.html', 'utf8'),
);
assert.equal(
  readFileSync(resolve(root, 'icons/Icon-192.png')).compare(
    readFileSync('flutter_app/assets/branding/v3/weatherapp-icon-web-192.png'),
  ),
  0,
);
console.log(
  `Release web verificata: ${urls.length} risorse offline presenti, privacy e branding coerenti.`,
);
