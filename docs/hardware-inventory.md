# Hardware Inventory

## On Hand

| Item | Model | Role | Notes |
|------|-------|------|-------|
| WiFi Router | Linksys WRT1900ACS | WiFi AP | 4× external antennas, 1.6 GHz dual-core, AC1900. **WiFi only — no cellular modem.** Could serve as a high-power WiFi AP downstream of a cellular gateway. Supports OpenWrt. |

## To Acquire

### Tier 1: Cellular Gateway (Required)

The core piece — connects to 4G/5G cell towers via SIM card.

| Option | Price (AUD) | Cellular | SIM Slots | Ext. Antenna Ports | Battery | Power | Notes |
|--------|------------|----------|-----------|-------------------|---------|-------|-------|
| **Peplink MAX Transit Duo** | ~$1,200 | Dual 4G/5G | 2 | 4× SMA | No | 12V DC | Best for group use. Dual-modem SD-WAN bonding built in. Robust, carrier-grade. |
| **Peplink MAX BR1 Pro 5G** | ~$900 | 5G | 1 | 4× SMA | No | 12V DC | Single modem, still excellent. |
| **GL.iNet GL-X3000 (Spitz AX)** | ~$400 | 5G | 2 | 4× SMA | No | USB-C PD | Good balance of price/features. OpenWrt-based. Dual SIM (single modem). |
| **GL.iNet GL-XE3000 (Puli AX)** | ~$450 | 5G | 2 | 4× SMA | 7000mAh | Built-in | Same as X3000 but with built-in battery. |
| **Netgear MR6450** | ~$500 | 5G | 1 | 2× TS-9 | Built-in | USB-C | Portable, simple. Fewer antenna ports. |
| **Teltonika RUTX50** | ~$600 | 5G | 2 | 4× SMA | No | 9–50V DC | Industrial grade, very configurable. |

**Recommendation for grant-funded group use: Peplink MAX Transit Duo**
- Dual modems = two carriers simultaneously (Telstra + Optus)
- SpeedFusion bonding built in (no extra software)
- Designed for vehicle/transit use
- Well-supported, enterprise warranty

### Tier 2: Window Antennas (Required)

| Option | Price (AUD) | Type | Bands | Mount | Notes |
|--------|------------|------|-------|-------|-------|
| **Poynting PUCK-5** | ~$250 | 4×4 MIMO | 5G/4G 617–6000 MHz | Adhesive/magnetic | Best option — 4×4 MIMO for full 5G performance |
| **Poynting PUCK-2** | ~$150 | 2×2 MIMO | 4G/5G 698–3800 MHz | Suction cup | Simpler, adequate for 4G |
| **Panorama B4BE-7-27-5SP** | ~$200 | 4×4 MIMO | 698–3800 MHz | Bracket/adhesive | Panel form factor |
| **Taoglas Storm MA411** | ~$120 | 2×2 MIMO | 698–3800 MHz | Adhesive | Flat, low-profile |
| **Generic MIMO window antenna** | ~$40–80 | 2×2 MIMO | Varies | Suction | Budget testing option |

**Recommendation: Poynting PUCK-5** — matches the 4×4 MIMO on higher-end routers.

If using Peplink Transit Duo (dual modem), consider **2× PUCK-2** — one per modem,
potentially on different windows for spatial diversity.

### Tier 3: Power (Required if no built-in battery)

| Option | Price (AUD) | Capacity | Output | Notes |
|--------|------------|----------|--------|-------|
| **EcoFlow River 2** | ~$400 | 256 Wh | AC + USB-C PD + 12V | Powers everything, 3+ hours |
| **Anker 737 PowerCore** | ~$250 | 140 Wh (24,000mAh) | USB-C 140W PD | Enough for a single trip if router uses USB-C |
| **12V LiFePO4 pack** | ~$150 | 100–200 Wh | 12V DC | Direct 12V for Peplink/Teltonika, no inverter loss |

### Tier 4: Software / Bonding (Optional but Recommended)

| Option | Price (AUD) | Type | Notes |
|--------|------------|------|-------|
| **Peplink SpeedFusion** | Included with Peplink | Hardware bonding | Built into Transit Duo |
| **Speedify** | ~$10/mo | Software bonding | Alternative if not using Peplink |
| **OpenMPTCProuter** | Free | DIY bonding | Needs a VPS, more setup |

### Tier 5: Nice-to-Haves

| Option | Price (AUD) | Role | Notes |
|--------|------------|------|-------|
| **Linksys WRT1900ACS** (on hand) | $0 | WiFi AP | Chain behind cellular router for stronger WiFi coverage to the group |
| **Starlink Mini** | ~$600 + $135/mo | Satellite fallback | Backup for total blackspots, if sky view works through window |
| **Meshtastic nodes** (3–5×) | ~$200 total | Text mesh | Low-bandwidth backup + fun demo for grant reporting |

## Bill of Materials — Recommended Build

For a robust, grant-justifiable group connectivity kit:

| # | Item | Qty | Unit (AUD) | Total (AUD) | Justification |
|---|------|-----|-----------|-------------|---------------|
| 1 | Peplink MAX Transit Duo | 1 | $1,200 | $1,200 | Dual-modem cellular gateway with bonding |
| 2 | Poynting PUCK-2 antenna | 2 | $150 | $300 | 2×2 MIMO window antennas (one per modem) |
| 3 | SMA cables (0.5m, low-loss) | 4 | $15 | $60 | Connect antennas to router |
| 4 | Telstra prepaid SIM | 1 | $30/mo | — | Primary carrier (best regional) |
| 5 | Optus prepaid SIM | 1 | $30/mo | — | Secondary carrier (redundancy) |
| 6 | 12V LiFePO4 battery | 1 | $150 | $150 | Power supply for 3+ hour runtime |
| 7 | Linksys WRT1900ACS | 1 | $0 | $0 | WiFi AP for group (on hand) |
| 8 | Pelican/hard case | 1 | $80 | $80 | Transport and protection |
| **Total hardware** | | | | **~$1,790** | |
| **Monthly recurring** | | | | **~$60/mo** | Dual SIM plans |

### Budget Build (if testing first)

| # | Item | Qty | Unit (AUD) | Total (AUD) |
|---|------|-----|-----------|-------------|
| 1 | GL.iNet GL-X3000 | 1 | $400 | $400 |
| 2 | Generic MIMO window antenna | 1 | $60 | $60 |
| 3 | SMA cables (0.5m) | 2 | $15 | $30 |
| 4 | Telstra prepaid SIM | 1 | $30/mo | — |
| 5 | USB-C PD battery (100Wh) | 1 | $100 | $100 |
| **Total** | | | | **~$590** |
