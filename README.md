# WeatherApp

[Apri WeatherApp](https://weather-app-blond-six-70.vercel.app/) · [Informativa privacy](https://weather-app-blond-six-70.vercel.app/privacy.html)

WeatherApp mostra il meteo attuale e le previsioni su PC e smartphone. Puoi cercare una città, scegliere una località salvata o consentire al browser di usare la posizione. L’interfaccia è disponibile in italiano e inglese.

## Funzionalità

- Riepilogo della giornata, temperatura percepita, precipitazioni, umidità, vento e visibilità.
- Previsioni a 24, 48 e 72 ore, grafici interattivi, sette giorni con riepilogo e dettaglio orario.
- Percorso di sole e luna, qualità dell’aria e pollini, quando disponibili.
- Recenti, preferiti, confronto delle località, città di avvio e unità metriche o imperiali.
- Installazione come PWA e consultazione offline delle previsioni salvate per 24 ore.

Il browser gestisce lo scorrimento delle pagine, della fascia delle ore e dei pannelli. La webapp rispetta la preferenza di movimento ridotto. Le preferenze e i dati salvati restano nel browser. Al primo avvio, la webapp importa i valori compatibili della versione precedente senza sovrascrivere le nuove preferenze.

## Struttura

- `flutter_app/lib/` contiene i servizi meteo, i modelli, le traduzioni e le schermate della versione web basata su WeatherApp 1.6.1+24. La versione Android è mantenuta separatamente.
- `flutter_app/web/` contiene l’avvio della PWA, gli stili per i componenti del browser e la migrazione dei dati.
- `tools/` contiene gli script di compilazione, verifica, test e avvio locale.
- `public/privacy.html` contiene l’informativa bilingue. La build la pubblica allo stesso indirizzo della versione precedente.
- `src/` conserva la versione Angular precedente. Per avviarla o verificarla sono disponibili `npm run start:angular`, `npm run build:angular` e `npm run test:angular`.

## Avvio locale

Usa Node.js 22 e Flutter 3.44.6. Se Flutter è assente, la build scarica il relativo SDK in `.flutter-sdk/`. Per usare un SDK esistente puoi impostare `FLUTTER_ROOT`.

```sh
npm ci
npm run build
npm start
```

Apri [127.0.0.1:4200](http://127.0.0.1:4200/). Il server locale distribuisce il contenuto di `dist/weather-app/browser`. Dopo una modifica, ricompila la webapp e aggiorna la pagina.

## Verifiche

```sh
npm run format:check
npm test
npm audit
npm ls
cd flutter_app
flutter analyze --no-pub
```

La suite include i test di migrazione dei dati Angular e quelli dei servizi e dei widget Flutter. I test nel browser con API reali si eseguono separatamente da `flutter_app/` con `flutter test --platform chrome test/browser/browser_smoke_test.dart`.

Per verificare lo scorrimento, apri le previsioni, scorri le ore, consulta il dettaglio di un giorno e torna alla settimana. Entrambe le posizioni devono essere conservate.

## Pubblicazione

GitHub Actions esegue i controlli su push a `main` e sulle pull request. Il progetto Vercel collegato a GitHub pubblica la build web di `lib/main.dart`. Il service worker conserva le risorse necessarie all’avvio offline. Disponibilità e precisione delle previsioni dipendono dai servizi esterni e dalla copertura della località.
