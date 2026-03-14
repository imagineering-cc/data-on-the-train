# Data on the Train

Exploring hardware and software approaches to get reliable data connectivity on
V/Line regional rail corridors in Victoria, Australia.

## Target Routes

| Route | Distance | Duration | Key Blackspots |
|-------|----------|----------|----------------|
| Melbourne – Ballarat | ~115 km | ~75 min | Bacchus Marsh gorge, Ballan area |
| Melbourne – Bendigo | ~150 km | ~95 min | Past Kyneton, Ravenswood area |

## Approaches

See [`docs/`](docs/) for detailed research on each approach:

1. **[External Antenna + Mobile Router](docs/01-antenna-router.md)** — biggest bang for buck
2. **[Dual-SIM Bonding](docs/02-dual-sim-bonding.md)** — carrier redundancy
3. **[Store-and-Forward / DTN](docs/03-store-and-forward.md)** — surviving blackspots
4. **[Satellite](docs/04-satellite.md)** — nuclear option
5. **[Mesh / LoRa Relay](docs/05-mesh-lora.md)** — community infrastructure

## Hardware

See [`docs/hardware-inventory.md`](docs/hardware-inventory.md) for full BOM, including:
- What we have on hand (Linksys WRT1900ACS — WiFi AP only)
- Recommended cellular gateway (Peplink MAX Transit Duo)
- Antenna, power, and accessory options
- Costed bill of materials (~$1,790 recommended build)

## Tools

### Signal Logger

Dart CLI that converts [Network Cell Info Lite](https://play.google.com/store/apps/details?id=com.wilysis.cellinfolite) CSV exports to GeoJSON for signal coverage mapping.

```bash
cd tools/signal-logger
dart run bin/signal_logger.dart -i ../../data/rides/ride.csv -o ../../data/processed/ride.geojson
```

### Blackspot Map

Leaflet.js web page that renders GeoJSON route data on a map, colour-coded by signal quality. Open `tools/blackspot-map/index.html` in a browser and load a GeoJSON file (or drag and drop).

## Quick Start

**For internet on the train tomorrow:** a window-mount antenna connected to a 5G/4G router in your bag. See [docs/01-antenna-router.md](docs/01-antenna-router.md).

**To map signal coverage:**

1. Install [Network Cell Info Lite](https://play.google.com/store/apps/details?id=com.wilysis.cellinfolite) on an Android phone
2. Record a ride, export as CSV (OpenCellID format)
3. Convert to GeoJSON: `cd tools/signal-logger && dart run bin/signal_logger.dart -i ride.csv -o ride.geojson`
4. Open `tools/blackspot-map/index.html` and load the GeoJSON file
