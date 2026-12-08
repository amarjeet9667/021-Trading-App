<img width="1080" height="2400" alt="WhatsApp Image 2026-12-08 at 18 46 24" src="https://github.com/user-attachments/assets/7f0b0dce-e13d-4f49-ad60-e098001032b1" />
<img width="720" height="1600" alt="WhatsApp Image 2026-12-08 at 18 46 25" src="https://github.com/user-attachments/assets/54fddd69-d219-4acf-b9b8-d88fe68a9948" />
<img width="720" height="1600" alt="WhatsApp Image 2026-12-08 at 18 46 25 (1)" src="https://github.com/user-attachments/assets/3ab1ea3f-7490-49c4-97c1-8377a7f78d76" />
<img width="720" height="1600" alt="WhatsApp Image 2026-12-08 at 18 46 26" src="https://github.com/user-attachments/assets/44331c02-59ac-40ec-a802-b79d7e52c647" />
# 021 Trading App (Flutter)

Simulated trading app: **Watchlist**, **Live Prices**, **Buy/Sell Ticket**, **Holdings**.
Mock market-data feed, no backend. State management: **BLoC**. DI: **get_it**.

## Run

```bash
flutter pub get
flutter run                          # DEV flavor (default entry point)
flutter run -t lib/main_staging.dart # STAGING flavor
flutter run -t lib/main_prod.dart    # PROD flavor (no debug tools)
flutter test
```

> First time on a fresh clone without platform folders: `flutter create . --platforms=android,ios` once, then run.

## Flavors (`lib/core/config/app_config.dart`)

| Flavor  | Start tick rate | Debug tick-rate menu | Logs |
| ------- | --------------- | -------------------- | ---- |
| dev     | 1 /s per stock  | yes                  | yes  |
| staging | 2 /s per stock  | yes                  | yes  |
| prod    | 1 /s per stock  | no                   | no   |

Stress test: Market tab -> speed icon -> 10 ticks/s per stock (= 100 ticks/s overall).

## Architecture

```
lib/
  main*.dart, bootstrap.dart, app.dart
  core/        config, constants, di, error, router, storage, theme, utils, widgets
  features/
    market/    data (mock feed) / domain / presentation   -> single source of prices
    watchlist/ data / domain / presentation
    trading/   data / domain / presentation               -> wallet, orders, ticket
    holdings/  data / domain / presentation
    home/      bottom-nav shell
```

Dependency rule: presentation -> domain <- data. Blocs only use use cases.

## Key design decisions

- **Money**: `Money` wraps integer paise. No `double` in any calculation (only for % display).
  Holding cost basis is stored as exact total paise, so partial sells never drift.
- **Realtime**: `MockMarketFeed` has one broadcast stream per symbol. Each row owns a
  `QuoteCubit` for its symbol, so a tick rebuilds only that row. Rows are keyed by symbol,
  so reordering/removing never binds a stale tick to the wrong row.
- **Load**: a fixed 50 ms timer emits `rate x stocks x dt` ticks (fractional carry), so 100+
  ticks/s needs no tiny timers. Holdings uses 250 ms throttled snapshots so rows and the
  summary come from the same data and always add up.
- **Order execution**: `PlaceOrder` reads LTP at submit time, re-validates, updates
  wallet + holdings + history and rolls back if a write fails. Double-submit is guarded.
- **Persistence**: SharedPreferences (JSON). Corrupt data falls back to a clean state.
- **Edge cases**: whole-number-only quantity, zero/negative/huge rejected, insufficient
  balance/holdings blocked inline, empty states everywhere, empty/duplicate watchlist names.

## Walkthrough checklist (for the video)

1. Market tab: flash colours, switch tick rate to 10/s, scroll while ticking.
2. Watchlist: create/rename/delete lists, add via picker, drag to reorder, swipe to remove, restart app.
3. Tap a row -> ticket: watch LTP/value move, try 0, -1, 1.5, too-large buy, over-sell.
4. Buy -> confirmation -> Holdings (live P&L, sort, summary) -> Sell all -> row disappears.
5. Orders tab: history + balance persist after restart.

<img width="1080" height="2400" alt="WhatsApp Image 2026-12-08 at 18 46 24" src="https://github.com/user-attachments/assets/3684a4ee-a06c-42b0-9ef6-dbd43c84781f" />
<img width="720" height="1600" alt="WhatsApp Image 2026-12-08 at 18 46 25" src="https://github.com/user-attachments/assets/7a903d0a-91ba-4c73-b323-87564946be25" />
<img width="720" height="1600" alt="WhatsApp Image 2026-12-08 at 18 46 25 (1)" src="https://github.com/user-attachments/assets/abf4bb52-babd-47d0-ac17-cafd471c5a79" />
<img width="720" height="1600" alt="WhatsApp Image 2026-12-08 at 18 46 26" src="https://github.com/user-attachments/assets/e8f3aeac-4486-4962-afdc-bf4bc75bd934" />
