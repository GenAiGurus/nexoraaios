import 'package:flutter/foundation.dart';

/// A simple error handler utility that wraps asynchronous operations.
///
/// It logs the error and optionally returns a fallback value.
class ErrorHandler {
  /// Executes the given [operation] and catches any exceptions.
  ///
  /// The [context] string is used for logging to identify the source.
  /// If the operation throws, the error is logged and null is returned
  /// (or the provided [fallback] value if supplied).
  static Future<T?> handle<T>(Future<T> Function() operation, {String? context, T? fallback}) async {
    try {
      return await operation();
    } catch (e, stack) {
      debugPrint('[NEXORA ErrorHandler] $context error: $e');
      debugPrintStack(stackTrace: stack);
      return fallback;
    }
  }
}
