import 'dart:io';

import 'package:args/args.dart';
import 'package:signal_logger/signal_logger.dart';

/// CLI tool that converts Network Cell Info Lite CSV exports to GeoJSON.
///
/// Usage:
///   dart run signal_logger -i ride.csv -o ride.geojson
///   dart run signal_logger -i ride.csv              # prints to stdout
void main(List<String> arguments) {
  final parser = ArgParser()
    ..addOption(
      'input',
      abbr: 'i',
      help: 'Path to Network Cell Info Lite CSV file.',
      mandatory: true,
    )
    ..addOption(
      'output',
      abbr: 'o',
      help: 'Output GeoJSON file path. Prints to stdout if omitted.',
    )
    ..addFlag('stats', help: 'Print summary statistics to stderr.', defaultsTo: true)
    ..addFlag('help', abbr: 'h', negatable: false, help: 'Show usage.');

  final ArgResults args;
  try {
    args = parser.parse(arguments);
  } on FormatException catch (e) {
    stderr.writeln('Error: ${e.message}\n');
    stderr.writeln('Usage: signal_logger -i <csv> [-o <geojson>]');
    stderr.writeln(parser.usage);
    exit(64);
  }

  if (args.flag('help')) {
    stdout.writeln('signal_logger — CSV to GeoJSON for train signal mapping\n');
    stdout.writeln('Usage: signal_logger -i <csv> [-o <geojson>]\n');
    stdout.writeln(parser.usage);
    exit(0);
  }

  final inputPath = args.option('input')!;
  final inputFile = File(inputPath);
  if (!inputFile.existsSync()) {
    stderr.writeln('Error: File not found: $inputPath');
    exit(1);
  }

  // Parse CSV.
  final measurements = CsvParser().parseFile(inputPath);
  if (measurements.isEmpty) {
    stderr.writeln('Warning: No valid measurements found in $inputPath');
    exit(0);
  }

  // Convert to GeoJSON.
  final geojson = GeoJsonWriter().convert(measurements);

  // Write output.
  final outputPath = args.option('output');
  if (outputPath != null) {
    File(outputPath).writeAsStringSync(geojson);
    stderr.writeln('Wrote ${measurements.length} points to $outputPath');
  } else {
    stdout.writeln(geojson);
  }

  // Print summary stats.
  if (args.flag('stats')) {
    final writer = GeoJsonWriter();
    final props = writer.toMap(measurements)['properties'] as Map;
    stderr.writeln('');
    stderr.writeln('── Signal Summary ──────────────────────────');
    stderr.writeln('  Total points:  ${props['totalPoints']}');
    stderr.writeln('  Good signal:   ${props['pctGood']}%');
    stderr.writeln('  Marginal:      ${props['pctMarginal']}%');
    stderr.writeln('  Poor:          ${props['pctPoor']}%');
    stderr.writeln('  No signal:     ${props['pctNoSignal']}%');
    stderr.writeln('  Time range:    ${props['startTime']} → ${props['endTime']}');
    stderr.writeln('────────────────────────────────────────────');
  }
}
