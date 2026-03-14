import 'dart:convert';

import 'csv_parser.dart';
import 'signal_quality.dart';

/// Converts a list of [SignalMeasurement]s to a GeoJSON FeatureCollection.
///
/// Each measurement becomes a GeoJSON Point feature with signal properties
/// that the blackspot map visualizer can render.
class GeoJsonWriter {
  /// Converts measurements to a GeoJSON string.
  String convert(List<SignalMeasurement> measurements) {
    final encoder = const JsonEncoder.withIndent('  ');
    return encoder.convert(toMap(measurements));
  }

  /// Converts measurements to a GeoJSON-compatible Map.
  Map<String, dynamic> toMap(List<SignalMeasurement> measurements) {
    return {
      'type': 'FeatureCollection',
      'properties': _collectionProperties(measurements),
      'features': measurements.map(_featureFromMeasurement).toList(),
    };
  }

  /// Summary statistics for the whole ride — the key grant evidence numbers.
  Map<String, dynamic> _collectionProperties(
    List<SignalMeasurement> measurements,
  ) {
    if (measurements.isEmpty) return {'totalPoints': 0};

    final qualityCounts = <SignalQuality, int>{};
    for (final m in measurements) {
      qualityCounts[m.quality] = (qualityCounts[m.quality] ?? 0) + 1;
    }

    final total = measurements.length;
    String pct(SignalQuality q) =>
        ((qualityCounts[q] ?? 0) / total * 100).toStringAsFixed(1);

    return {
      'totalPoints': total,
      'pctGood': pct(SignalQuality.good),
      'pctMarginal': pct(SignalQuality.marginal),
      'pctPoor': pct(SignalQuality.poor),
      'pctNoSignal': pct(SignalQuality.none),
      'startTime': measurements.first.timestamp,
      'endTime': measurements.last.timestamp,
    };
  }

  Map<String, dynamic> _featureFromMeasurement(SignalMeasurement m) {
    return {
      'type': 'Feature',
      'geometry': {
        'type': 'Point',
        'coordinates': [m.lon, m.lat], // GeoJSON is [lon, lat]
      },
      'properties': {
        'timestamp': m.timestamp,
        'signal_dbm': m.signalDbm,
        'quality': m.quality.name,
        'colour': m.quality.colour,
        'carrier': m.carrier,
        'cell_id': m.cellId,
        'pci': m.pci,
        'tac': m.tac,
        'act': m.connectivityState,
        'speed_kmh': m.speed,
        'direction': m.direction,
      },
    };
  }
}
