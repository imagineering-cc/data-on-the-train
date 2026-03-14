# Approach 2: Dual-SIM Bonding / SD-WAN

**Status:** Research
**Difficulty:** Medium
**Cost:** $70–150 AUD/month for dual SIMs + software/hardware

## Problem

Even with a good antenna, single-carrier coverage has gaps. Telstra and Optus
have different tower placements along these corridors — where one drops, the
other may still have signal.

## Options

### Software Bonding (Cheapest)

**Speedify** (~$10 AUD/month)
- Runs on laptop/phone
- Bonds multiple connections (e.g., 2 USB dongles, or phone hotspot + router)
- Channel bonding (not just failover) — aggregates bandwidth
- Handles mid-session switchover without dropping TCP connections

### Hardware Bonding (Most Reliable)

**Peplink MAX Transit Duo** (~$1,200 AUD)
- 2× embedded LTE/5G modems
- Hardware SD-WAN with SpeedFusion bonding
- Automatic failover + bandwidth aggregation
- Overkill for personal use, great for a shared setup

**Multicam M2** (~$600 AUD)
- 2× SIM slots with dual-modem
- Lighter weight option

### DIY Bonding (Nerd Option)

- 2× USB LTE dongles (ZTE MF833U1 or Huawei E3372 — ~$60 each)
- Linux laptop or Raspberry Pi
- `mwan3` (OpenWrt) or `bonding` kernel module
- WireGuard VPN to a cloud server that aggregates the tunnels

## Carrier Strategy for Regional Victoria

| Carrier | Regional Coverage | Notes |
|---------|------------------|-------|
| Telstra | Best | Most towers along both corridors |
| Optus | Good | Complements Telstra in some spots |
| Vodafone/TPG | Weakest | Fewer regional towers, not recommended as primary |

**Recommended combo:** Telstra + Optus prepaid SIMs

## Next Steps

- [ ] Decide software vs hardware bonding
- [ ] Source second SIM card (different carrier to primary)
- [ ] Test failover behaviour in blackspot areas
