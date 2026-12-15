export function migrateLegacyStorage(storage = window.localStorage) {
  try {
    if (storage.getItem('weatherapp_flutter_migrated_v1')) return;
    const copy = (key, value) => {
      if (storage.getItem(key) === null && value !== undefined)
        storage.setItem(key, JSON.stringify(value));
    };
    const read = (key) => {
      try {
        return JSON.parse(storage.getItem(key) ?? 'null');
      } catch {
        return null;
      }
    };
    const recent = read('weatherapp_recent_cities_v1');
    if (Array.isArray(recent))
      copy('recent_cities', recent.filter((x) => typeof x === 'string' && x.trim()).slice(0, 5));
    const favorites = read('weatherapp_favorite_cities_v2');
    if (Array.isArray(favorites)) {
      copy(
        'favorite_cities',
        favorites
          .filter(
            (x) =>
              x &&
              typeof x.name === 'string' &&
              typeof x.label === 'string' &&
              Number.isFinite(x.latitude) &&
              Math.abs(x.latitude) <= 90 &&
              Number.isFinite(x.longitude) &&
              Math.abs(x.longitude) <= 180,
          )
          .slice(0, 8)
          .map((x) => JSON.stringify({ ...x, version: 1 })),
      );
    }
    const language = storage.getItem('weatherapp_language_v2');
    if (['it', 'en', 'system'].includes(language))
      copy('app_language', { it: 'italian', en: 'english', system: 'system' }[language]);
    storage.setItem('weatherapp_flutter_migrated_v1', 'true');
  } catch {
    /* Storage disabled/full must not prevent opening the app. */
  }
}
