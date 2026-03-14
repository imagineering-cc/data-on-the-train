import 'dart:convert';

import 'package:signal_logger/signal_logger.dart';
import 'package:test/test.dart';

const _sampleCsv = '''
mcc,mnc,lac,cellid,lat,lon,signal,measured_at,rating,speed,direction,act,ta,psc,tac,pci,sid,nid,bid
505,01,0,12345678,-37.8136,144.9631,-75,1710400200000,5,0,0,LTE,0,0,12345,101,0,0,0
505,01,0,12345679,-37.8100,144.9320,-92,1710400260000,3,110,280,LTE,0,0,12345,102,0,0,0
505,01,0,0,-37.7400,144.7000,-140,1710400320000,0,120,270,,0,0,0,0,0,0,0
505,01,0,12345680,-37.7100,144.5800,-108,1710400380000,1,115,265,NR,0,0,12349,110,0,0,0
''';

void main() {
  group('SignalQuality', () {
    test('classifies RSRP values correctly', () {
      expect(SignalQuality.fromRsrp(-70), SignalQuality.good);
      expect(SignalQuality.fromRsrp(-84.9), SignalQuality.good);
      expect(SignalQuality.fromRsrp(-85), SignalQuality.marginal);
      expect(SignalQuality.fromRsrp(-99.9), SignalQuality.marginal);
      expect(SignalQuality.fromRsrp(-100), SignalQuality.poor);
      expect(SignalQuality.fromRsrp(-119), SignalQuality.poor);
      expect(SignalQuality.fromRsrp(-120), SignalQuality.none);
      expect(SignalQuality.fromRsrp(-140), SignalQuality.none);
      expect(SignalQuality.fromRsrp(null), SignalQuality.none);
    });

    test('returns correct colours', () {
      expect(SignalQuality.good.colour, '#22c55e');
      expect(SignalQuality.none.colour, '#1a1a1a');
    });
  });

  group('CsvParser', () {
    test('parses OpenCellID format', () {
      final measurements = CsvParser().parse(_sampleCsv);
      expect(measurements, hasLength(4));
    });

    test('extracts correct fields from first row', () {
      final m = CsvParser().parse(_sampleCsv).first;
      expect(m.lat, -37.8136);
      expect(m.lon, 144.9631);
      expect(m.signalDbm, -75);
      expect(m.mcc, 505);
      expect(m.mnc, 1);
      expect(m.cellId, 12345678);
      expect(m.pci, 101);
      expect(m.tac, 12345);
      expect(m.act, 'LTE');
      expect(m.quality, SignalQuality.good);
      expect(m.carrier, 'Telstra');
    });

    test('handles no-signal rows', () {
      final measurements = CsvParser().parse(_sampleCsv);
      final noSignal = measurements[2];
      expect(noSignal.act, isNull);
      expect(noSignal.connectivityState, 'No service');
      expect(noSignal.quality, SignalQuality.none);
    });

    test('detects NR (5G) technology', () {
      final measurements = CsvParser().parse(_sampleCsv);
      final nr = measurements[3];
      expect(nr.act, 'NR');
      expect(nr.connectivityState, 'NR');
    });

    test('skips rows with zero GPS coordinates', () {
      const csv = '''
mcc,mnc,lac,cellid,lat,lon,signal,measured_at,rating,speed,direction,act,ta,psc,tac,pci,sid,nid,bid
505,01,0,123,0,0,-80,1710400200000,3,0,0,LTE,0,0,100,50,0,0,0
505,01,0,124,-37.8,144.9,-80,1710400260000,3,0,0,LTE,0,0,100,51,0,0,0
''';
      final measurements = CsvParser().parse(csv);
      expect(measurements, hasLength(1));
      expect(measurements.first.cellId, 124);
    });

    test('throws on unrecognised CSV format', () {
      const csv = 'foo,bar,baz\n1,2,3\n';
      expect(() => CsvParser().parse(csv), throwsFormatException);
    });
  });

  group('GeoJsonWriter', () {
    test('produces valid GeoJSON FeatureCollection', () {
      final measurements = CsvParser().parse(_sampleCsv);
      final geojson = GeoJsonWriter().convert(measurements);
      final decoded = jsonDecode(geojson) as Map<String, dynamic>;

      expect(decoded['type'], 'FeatureCollection');
      expect(decoded['features'], hasLength(4));
    });

    test('GeoJSON coordinates are [lon, lat] order', () {
      final measurements = CsvParser().parse(_sampleCsv);
      final map = GeoJsonWriter().toMap(measurements);
      final firstFeature = (map['features'] as List).first as Map;
      final coords =
          (firstFeature['geometry'] as Map)['coordinates'] as List;
      // GeoJSON spec: [longitude, latitude]
      expect(coords[0], 144.9631); // lon
      expect(coords[1], -37.8136); // lat
    });

    test('collection properties contain summary statistics', () {
      final measurements = CsvParser().parse(_sampleCsv);
      final map = GeoJsonWriter().toMap(measurements);
      final props = map['properties'] as Map;

      expect(props['totalPoints'], 4);
      expect(props, containsPair('pctGood', isA<String>()));
      expect(props, containsPair('pctNoSignal', isA<String>()));
    });

    test('feature properties include signal metadata', () {
      final measurements = CsvParser().parse(_sampleCsv);
      final map = GeoJsonWriter().toMap(measurements);
      final firstProps =
          ((map['features'] as List).first as Map)['properties'] as Map;

      expect(firstProps['signal_dbm'], -75);
      expect(firstProps['quality'], 'good');
      expect(firstProps['colour'], '#22c55e');
      expect(firstProps['carrier'], 'Telstra');
      expect(firstProps['act'], 'LTE');
    });
  });
}
