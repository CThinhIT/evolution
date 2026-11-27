/// Thrown when the bundled game configuration cannot be read or is invalid.
class ConfigException implements Exception {
  const ConfigException(this.message, {this.details = const [], this.cause});

  final String message;

  /// One entry per problem found, used when validation reports several at once.
  final List<String> details;

  final Object? cause;

  @override
  String toString() {
    final buffer = StringBuffer('ConfigException: $message');
    for (final detail in details) {
      buffer.write('\n  - $detail');
    }
    if (cause != null) {
      buffer.write('\n  cause: $cause');
    }
    return buffer.toString();
  }
}
