import 'dart:io';

import 'package:csv/csv.dart';

import 'signal_quality.dart';

/// A single signal measurement point parsed from a Network Cell Info Lite CSV.
class SignalMeasurement {
  /// GPS latitude.
  final double lat;

  /// GPS longitude.
  final double lon;

  /// Speed in km/h (from GPS).
  final double? speed;

  /// Bearing in degrees (from GPS).
  final double? direction;

  /// Measurement timestamp (milliseconds since epoch).
  final int timestampMs;

  /// Signal strength in dBm (RSRP for LTE/NR, RSSI for older tech).
  final double? signalDbm;

  /// Mobile Country Code (e.g. 505 for Australia).
  final int? mcc;

  /// Mobile Network Code (e.g. 01 = Telstra, 02 = Optus).
  final int? mnc;

  /// Cell ID.
  final int? cellId;

  /// Physical Cell ID (LTE/NR).
  final int? pci;

  /// Tracking Area Code (LTE/NR).
  final int? tac;

  /// Radio access technology (e.g. "LTE", "NR", "GSM").
  final String? act;

  /// Derived signal quality classification.
  final SignalQuality quality;

  SignalMeasurement({
    required this.lat,
    required this.lon,
    this.speed,
    this.direction,
    required this.timestampMs,
    this.signalDbm,
    this.mcc,
    this.mnc,
    this.cellId,
    this.pci,
    this.tac,
    this.act,
  }) : quality = SignalQuality.fromRsrp(signalDbm);

  /// The carrier name derived from MCC/MNC, for common Australian carriers.
  String get carrier {
    if (mcc != 505) return 'MCC $mcc / MNC $mnc';
    return switch (mnc) {
      01 => 'Telstra',
      02 => 'Optus',
      03 => 'Vodafone',
      _ => 'Unknown ($mnc)',
    };
  }

  /// The connectivity state as a human-readable string.
  String get connectivityState {
    if (act == null || act!.isEmpty) return 'No service';
    return act!;
  }

  /// ISO 8601 timestamp.
  String get timestamp =>
      DateTime.fromMillisecondsSinceEpoch(timestampMs, isUtc: true)
          .toIso8601String();
}

/// Parses Network Cell Info Lite CSV exports into [SignalMeasurement] records.
///
/// Supports the OpenCellID CSV format (free export from the app).
/// Auto-detects format by inspecting the header row.
class CsvParser {
  /// Parses a CSV file at [path] and returns a list of measurements.
  ///
  /// Skips rows with invalid/missing GPS coordinates.
  List<SignalMeasurement> parseFile(String path) {
    final content = File(path).readAsStringSync();
    return parse(content);
  }

  /// Parses CSV content string and returns a list of measurements.
  List<SignalMeasurement> parse(String csvContent) {
    final rows = const CsvToListConverter().convert(
      csvContent,
      eol: '\n',
      shouldParseNumbers: false,
    );

    if (rows.isEmpty) return [];

    final headers =
        rows.first.map((h) => h.toString().trim().toLowerCase()).toList();
    final format = _detectFormat(headers);

    return rows
        .skip(1) // skip header
        .map((row) => _parseRow(row, headers, format))
        .whereType<SignalMeasurement>() // filter nulls
        .toList();
  }

  _CsvFormat _detectFormat(List<String> headers) {
    if (headers.contains('mcc') &&
        headers.contains('cellid') &&
        headers.contains('act')) {
      return _CsvFormat.openCellId;
    }
    if (headers.contains('radiotype') && headers.contains('radio')) {
      return _CsvFormat.cmwf;
    }
    throw FormatException(
      'Unrecognised CSV format. Expected OpenCellID or CMWF headers.\n'
      'Got: ${headers.join(', ')}',
    );
  }

  SignalMeasurement? _parseRow(
    List<dynamic> row,
    List<String> headers,
    _CsvFormat format,
  ) {
    String field(String name) {
      final idx = headers.indexOf(name);
      if (idx < 0 || idx >= row.length) return '';
      return row[idx].toString().trim();
    }

    double? toDouble(String name) {
      final v = field(name);
      if (v.isEmpty) return null;
      return double.tryParse(v);
    }

    int? toInt(String name) {
      final v = field(name);
      if (v.isEmpty) return null;
      return int.tryParse(v);
    }

    switch (format) {
      case _CsvFormat.openCellId:
        final lat = toDouble('lat');
        final lon = toDouble('lon');
        if (lat == null || lon == null) return null;
        // Skip zero coordinates (no GPS fix).
        if (lat == 0 && lon == 0) return null;

        final signal = toDouble('signal');
        final act = field('act');

        return SignalMeasurement(
          lat: lat,
          lon: lon,
          speed: toDouble('speed'),
          direction: toDouble('direction'),
          timestampMs: toInt('measured_at') ?? 0,
          signalDbm: signal,
          mcc: toInt('mcc'),
          mnc: toInt('mnc'),
          cellId: toInt('cellid'),
          pci: toInt('pci'),
          tac: toInt('tac'),
          act: act.isEmpty ? null : act,
        );

      case _CsvFormat.cmwf:
        final lat = toDouble('lat');
        final lon = toDouble('lon');
        if (lat == null || lon == null) return null;
        if (lat == 0 && lon == 0) return null;

        return SignalMeasurement(
          lat: lat,
          lon: lon,
          speed: toDouble('speed'),
          direction: toDouble('bearing'),
          timestampMs: toInt('time') ?? 0,
          signalDbm: toDouble('signal'),
          mcc: toInt('mcc'),
          mnc: toInt('mnc'),
          cellId: toInt('cellid'),
          act: field('radiotype').isEmpty ? null : field('radiotype'),
        );
    }
  }
}

enum _CsvFormat { openCellId, cmwf }
