import 'package:logger/logger.dart';

/// Global logger instance for the application.
///
/// Centralised here so log configuration (level, printer, output) can be
/// changed in one place without touching call-sites.
final appLogger = Logger(
  printer: PrettyPrinter(
    methodCount: 0,
    printEmojis: false,
    dateTimeFormat: DateTimeFormat.onlyTimeAndSinceStart,
  ),
);
