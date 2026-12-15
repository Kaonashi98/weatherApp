# WeatherApp per il browser

Versione web di WeatherApp basata sui sorgenti Flutter `1.6.1+24`, con schermate
e controlli di scorrimento adattati al browser.

## Avvio

Per compilare e servire la release: dalla radice del repository eseguire
`npm run build` e `npm start`.

Per sviluppo: `flutter pub get` e `flutter run -d chrome` da questa cartella.

Verifica: `flutter analyze --no-pub` e `flutter test --no-pub`.
Il test `test/browser/browser_smoke_test.dart` si esegue separatamente con
`flutter test --platform chrome test/browser/browser_smoke_test.dart` e usa API reali.

Schermate, modelli, archivi, astronomia e validazione dei dati provengono dall'app.
Gli adattamenti sono `http_platform.dart`/`http_browser.dart`, compressione gzip compatibile, geolocalizzazione
browser, testi privacy, font locali, migrazione dei dati web e shell PWA.
Il progetto Android originale non viene modificato. Il widget Home Android
resta una funzione della piattaforma Android.
