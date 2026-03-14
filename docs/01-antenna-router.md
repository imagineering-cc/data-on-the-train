# Approach 1: External Antenna + Mobile Router

**Status:** Ready to test
**Difficulty:** Easy
**Cost:** ~$150–250 AUD for antennas (assuming you have a 5G router)

## Why This Works

Train carriages are metal boxes — effectively a Faraday cage that attenuates
mobile signal by 15–25 dB. Your phone's internal antenna is fighting both
distance-to-tower AND the carriage body.

An external antenna mounted on the window sits outside the worst of the
attenuation. Even a window (not roof) mount recovers 10–20 dB, which is the
difference between "no signal" and "usable 4G/5G."

## Architecture

```
┌─────────────────────────────────────────┐
│  Train carriage                         │
│                                         │
│   ┌──────────┐    SMA cables    ┌─────┐ │
│   │ 5G Router│◄────────────────►│Antenna│ ← suction-cupped to window
│   │ (in bag) │    (30-50cm)     │(flat)│ │
│   └────┬─────┘                  └─────┘ │
│        │ WiFi                           │
│        ▼                                │
│   📱 💻 devices                         │
│                                         │
└─────────────────────────────────────────┘
```

## Key Principle: Separate Router from Antenna

The router does NOT go on the window. Only the antennas do.

- **Router** → bag, tray table, seat pocket — wherever is convenient
- **Antennas** → flat/puck antennas on the window glass
- **Connection** → short SMA or TS-9 cables between them

## Window-Mount Antenna Options

| Antenna | Type | Size | Price (AUD) | Notes |
|---------|------|------|-------------|-------|
| Poynting PUCK-2 | 2×2 MIMO puck | ~12cm dia, 2cm thick | ~$150 | Suction cup mount, wideband 698–3800 MHz |
| Taoglas Storm MA411 | 2×2 MIMO panel | ~13×13cm | ~$120 | Flat, adhesive or suction mount |
| Generic LTE window antenna | 2×2 MIMO | varies | ~$40–80 | Search "4G LTE window antenna MIMO SMA" |
| DIY patch antenna | single/MIMO | custom | ~$20 | Fun project, see notes below |

### Antenna Connector Types

Check your router's external antenna ports:
- **SMA female** → most common on prosumer routers (GL.iNet, Peplink, etc.)
- **TS-9** → common on USB dongles and some Netgear/ZTE devices
- Adapters (SMA↔TS-9) are cheap and readily available

### MIMO Matters

Modern 4G/5G uses MIMO (Multiple-Input, Multiple-Output) — typically 2×2 or
4×4. Your antenna should match:
- **2×2 MIMO** = 2 antenna ports, 2 cables → minimum for good performance
- **4×4 MIMO** = 4 antenna ports → ideal for 5G but bulkier and more cables
- A single antenna is better than nothing but won't get MIMO spatial gains

## V/Line Train Window Notes

### VLocity (modern DMU, most services)
- Large windows, lightly tinted
- Tint is NOT metallic — RF passes through reasonably well
- Good candidate for window-mount antennas
- Tray tables available for router placement

### Classic locomotive-hauled carriages (older stock)
- Heavier tint, sometimes metallic coating
- Worse RF transparency — antenna may need to be right against glass
- Consider testing with phone signal meter first

## Setup Steps

1. **Identify your router's antenna ports** — count them, note connector type
2. **Get matching window-mount antennas** — 2×2 MIMO minimum
3. **Get SMA cables** if not included (keep short — every metre of cable = ~1 dB loss)
4. **On the train:**
   - Suction-cup or prop antenna against window
   - Connect SMA cables to router
   - Power router from USB-C battery bank
   - Connect devices to router's WiFi
5. **Test and compare** — use a signal measurement app to compare with/without antenna

## Power

Most 5G routers draw 10–20W. For a 90-minute journey:
- **Minimum:** 30 Wh battery (most 10,000 mAh USB-C banks)
- **Comfortable:** 100 Wh battery (covers return trip + margin)
- Check your router accepts USB-C PD input, or carry its AC adapter + a
  portable inverter (less elegant)

## Signal Measurement

To validate the antenna is helping, measure before and after:

- **Android:** *Network Cell Info Lite* — shows RSRP, RSRQ, SINR
- **iOS:** Field Test mode (`*3001#12345#*` in Phone app) — harder to read
- **Router web UI:** Most 5G routers show signal metrics on their dashboard

### What Good Looks Like

| Metric | Unusable | Marginal | Good | Excellent |
|--------|----------|----------|------|-----------|
| RSRP (dBm) | < -120 | -120 to -105 | -105 to -85 | > -85 |
| SINR (dB) | < 0 | 0 to 5 | 5 to 15 | > 15 |

## Next Steps

- [ ] Identify router model and antenna connector type
- [ ] Source 2×2 MIMO window-mount antenna
- [ ] Test on a Ballarat or Bendigo service
- [ ] Log signal strength along the route (see approach 3 for blackspot mapping)
- [ ] Consider adding a second SIM / carrier (see [02-dual-sim-bonding.md](02-dual-sim-bonding.md))
