# Approach 3: Store-and-Forward / Delay-Tolerant Networking

**Status:** Research
**Difficulty:** Medium–Hard
**Cost:** Free (open-source software)

## Problem

Some blackspots on both routes are 10–15 minutes long. No amount of antenna or
carrier bonding fixes "no tower in range." For these gaps, we need to handle
disconnection gracefully.

## Strategies

### 1. Aggressive Pre-fetching

When connected, pull down everything you might need:
- `git fetch` / `git pull` all active repos
- Email sync (IMAP IDLE → local cache)
- Browser: save tabs for offline reading (e.g., SingleFile extension)
- Docs: Google Docs offline mode, Notion offline

This is the simplest approach and handles most use cases.

### 2. MQTT with QoS 1/2

For IoT/telemetry or chat-style messaging:
- Messages queue locally during disconnection
- Deliver automatically when connectivity resumes
- QoS 1 = at-least-once, QoS 2 = exactly-once
- Mosquitto broker on a cloud server, client on the train

### 3. Delay-Tolerant Networking (DTN)

For more sophisticated store-and-forward:
- **dtn7-rs** — Rust implementation of Bundle Protocol 7 (RFC 9171)
- **IBR-DTN** — C++ implementation, more mature
- Designed for exactly this scenario (intermittent connectivity)
- Bundles data during blackspots, forwards when a link is available

### 4. Blackspot Mapping

To make pre-fetching smarter, map the blackspots:
- Log GPS + signal strength along the route
- Build a model: "in 2 minutes you'll lose signal for 8 minutes"
- Trigger aggressive sync before entering known blackspots

**Tools for mapping:**
- Android: *Network Cell Info Lite* can log to CSV
- Router API: poll signal metrics + GPS (if router has GPS)
- Custom logger: Python script polling router API + gpsd

## Potential Project: Route Signal Map

Build a signal map for both corridors:

```
Melbourne ━━━━━━━━ Bacchus Marsh ╌╌╌╌╌ Ballan ━━━━━━━━ Ballarat
           strong      ↑ gorge = weak        strong
```

Data to collect per sample:
- Timestamp
- GPS coordinates
- Carrier
- RSRP, RSRQ, SINR
- Cell ID, band

Output: GeoJSON or KML file showing coverage quality along the route.

## Next Steps

- [ ] Decide which strategy fits the use case
- [ ] For mapping: set up logging on a test journey
- [ ] For DTN: evaluate dtn7-rs as a local relay
