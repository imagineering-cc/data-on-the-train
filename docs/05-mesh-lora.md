# Approach 5: Mesh / LoRa Relay Network

**Status:** Blue sky
**Difficulty:** Hard (infrastructure)
**Cost:** $50–100 per node, need many nodes

## Concept

Place solar-powered LoRa relay nodes on hills along the rail corridors to
provide low-bandwidth connectivity in blackspot areas.

## Technology

### Meshtastic

- Open-source LoRa mesh networking
- Range: 10+ km line-of-sight per node
- Bandwidth: ~1–10 kbps (text/telemetry only)
- Hardware: Heltec V3, LILYGO T-Beam, RAK WisBlock (~$30–50 each)
- Solar + battery for remote nodes
- Good for: text messaging, GPS tracking, sensor data
- Not good for: web browsing, email attachments, video

### Amateur Radio Packet

- Requires Foundation licence (easy to get in Australia)
- APRS: 1200 baud position/messaging
- Winlink: email over radio (HF or VHF)
- Legal for personal non-commercial use

### Community WiFi Relays

- More ambitious: directional WiFi links from hilltop to track-side
- Would need community buy-in, site access, power
- Could provide real bandwidth in specific blackspot areas

## Potential Node Locations (Ballarat Line)

Key blackspot areas where relay nodes could help:
- Bacchus Marsh gorge — hills either side have line-of-sight to track
- Between Ballan and Gordon — elevated farmland
- Lethbridge area — flat but sparsely towered

## Verdict

This is a community infrastructure project, not a personal hack. Fun and
worthwhile but requires coordination, permissions, and ongoing maintenance.
Best suited for the Meshtastic community or a local hackerspace project.

## Next Steps

- [ ] Connect with Melbourne Meshtastic community
- [ ] Identify candidate hilltop relay sites along both corridors
- [ ] Prototype a solar-powered relay node
- [ ] Assess legal requirements for fixed radio installations
