/// Signal quality classification based on RSRP (dBm) thresholds.
///
/// These thresholds follow 3GPP standards for LTE/NR signal reporting:
/// - **good**: Reliable streaming, video calls, fast downloads
/// - **marginal**: Basic browsing works, but expect drops under load
/// - **poor**: Text-only, frequent timeouts
/// - **none**: No usable signal — the blackspot we're mapping
enum SignalQuality {
  good,
  marginal,
  poor,
  none;

  /// Classifies an RSRP value (in dBm) into a signal quality category.
  ///
  /// Thresholds:
  /// - good:     > -85 dBm
  /// - marginal: > -100 dBm
  /// - poor:     > -120 dBm
  /// - none:     <= -120 dBm or null (no signal)
  static SignalQuality fromRsrp(double? rsrpDbm) {
    if (rsrpDbm == null || rsrpDbm <= -120) return SignalQuality.none;
    if (rsrpDbm > -85) return SignalQuality.good;
    if (rsrpDbm > -100) return SignalQuality.marginal;
    return SignalQuality.poor;
  }

  /// Returns the hex colour used for map rendering.
  String get colour => switch (this) {
    SignalQuality.good => '#22c55e',     // green
    SignalQuality.marginal => '#eab308', // yellow
    SignalQuality.poor => '#ef4444',     // red
    SignalQuality.none => '#1a1a1a',     // near-black
  };

  /// Human-readable label for legend / tooltips.
  String get label => switch (this) {
    SignalQuality.good => 'Good (> -85 dBm)',
    SignalQuality.marginal => 'Marginal (-85 to -100 dBm)',
    SignalQuality.poor => 'Poor (-100 to -120 dBm)',
    SignalQuality.none => 'No signal (< -120 dBm)',
  };
}
