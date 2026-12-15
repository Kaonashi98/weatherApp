import { test } from 'node:test';
import assert from 'node:assert/strict';
import { readFile } from 'node:fs/promises';

const source = await readFile(
  new URL('../flutter_app/web/storage-migration.js', import.meta.url),
  'utf8',
);
const { migrateLegacyStorage } = await import(
  `data:text/javascript;base64,${Buffer.from(source).toString('base64')}`
);
function storage(entries = {}) {
  const values = new Map(Object.entries(entries));
  return {
    getItem: (key) => values.get(key) ?? null,
    setItem: (key, value) => values.set(key, value),
  };
}
test('migrates saved cities and language without deleting legacy values', () => {
  const city = {
    id: '123',
    name: 'Roma',
    country: 'Italia',
    label: 'Roma, Italia',
    latitude: 41.9,
    longitude: 12.5,
  };
  const saved = storage({
    weatherapp_recent_cities_v1: '["Roma, Italia"]',
    weatherapp_favorite_cities_v2: JSON.stringify([city]),
    weatherapp_language_v2: 'en',
  });
  migrateLegacyStorage(saved);
  assert.deepEqual(JSON.parse(saved.getItem('recent_cities')), ['Roma, Italia']);
  assert.equal(JSON.parse(JSON.parse(saved.getItem('favorite_cities'))[0]).version, 1);
  assert.equal(JSON.parse(saved.getItem('app_language')), 'english');
  assert.equal(saved.getItem('weatherapp_language_v2'), 'en');
});
test('does not restore deleted values on later visits or overwrite new settings', () => {
  const saved = storage({ weatherapp_recent_cities_v1: '["Roma"]', recent_cities: '[]' });
  migrateLegacyStorage(saved);
  assert.equal(saved.getItem('recent_cities'), '[]');
  saved.setItem('recent_cities', '["Milano"]');
  migrateLegacyStorage(saved);
  assert.equal(saved.getItem('recent_cities'), '["Milano"]');
});
test('corrupt or inaccessible storage cannot block startup', () => {
  assert.doesNotThrow(() =>
    migrateLegacyStorage(storage({ weatherapp_favorite_cities_v2: 'bad json' })),
  );
  assert.doesNotThrow(() =>
    migrateLegacyStorage({
      getItem() {
        throw Error('denied');
      },
    }),
  );
});
