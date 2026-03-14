# Data on the Train

## Project Overview

Portable connectivity kit + open-source tools for V/Line regional rail (Melbourne–Ballarat, Melbourne–Bendigo). Build evidence of signal blackspots to win grant funding, then build a full solution.

## Architecture

```
CSV (Network Cell Info Lite) → signal-logger (Dart CLI) → GeoJSON → blackspot-map (Leaflet.js)
```

## Key Directories

- `tools/signal-logger/` — Dart CLI: CSV → GeoJSON conversion
- `tools/blackspot-map/` — Leaflet.js signal map visualizer
- `data/rides/` — raw CSV logs per ride
- `data/processed/` — GeoJSON output files
- `docs/` — hardware/approach research
- `grant/` — grant application materials
- `hardware/` — build guides, router configs

## Development

### Signal Logger (Dart)
```bash
cd tools/signal-logger
dart test           # run tests
dart analyze        # static analysis
dart run bin/signal_logger.dart -i <csv> -o <geojson>
```

### Blackspot Map
Static HTML/JS — open `tools/blackspot-map/index.html` directly in a browser. No build step.

## Conventions

- Dart: follow effective_dart, doc comments on public APIs
- Signal quality thresholds (RSRP): good > -85 dBm, marginal > -100 dBm, poor > -120 dBm, none ≤ -120 dBm
- GeoJSON coordinates are always [longitude, latitude] per spec
- CSV format auto-detected by header row (OpenCellID or CMWF)
- Australian carriers: MCC 505, MNC 01=Telstra, 02=Optus, 03=Vodafone
