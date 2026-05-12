/// Logger utility for application-wide logging
/// Provides different log levels and can be extended to write to files or external services
class Logger {
  static bool _isDebug = true; // Set to false in production

  /// Enable/disable debug logging
  static void setDebug(bool value) {
    _isDebug = value;
  }

  /// Log debug message (only in debug mode)
  static void debug(String message, [String? tag]) {
    if (_isDebug) {
      _log('DEBUG', message, tag);
    }
  }

  /// Log info message
  static void info(String message, [String? tag]) {
    _log('INFO', message, tag);
  }

  /// Log warning message
  static void warning(String message, [String? tag]) {
    _log('WARNING', message, tag);
  }

  /// Log error message
  static void error(String message, [String? tag, Object? error, StackTrace? stackTrace]) {
    _log('ERROR', message, tag);
    if (error != null) {
      print('└─ Error: $error');
      if (stackTrace != null) {
        print('└─ Stack trace: $stackTrace');
      }
    }
  }

  /// Internal log method
  static void _log(String level, String message, [String? tag]) {
    final timestamp = DateTime.now().toIso8601String().substring(11, 23);
    final tagStr = tag != null ? '[$tag]' : '';
    print('$timestamp $level$tagStr: $message');
  }

  /// Log network request details
  static void network(String method, String url, int? statusCode, Duration duration) {
    debug('$method $url - ${statusCode ?? 'N/A'} (${duration.inMilliseconds}ms)', 'NETWORK');
  }
}
