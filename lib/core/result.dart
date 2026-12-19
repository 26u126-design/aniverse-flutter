import 'dart:async';

/// Typed result wrapper for network & repository operations.
sealed class ApiResult<T> {
  const ApiResult();
}

final class ApiSuccess<T> extends ApiResult<T> {
  final T data;
  final bool fromFallback;
  const ApiSuccess(this.data, {this.fromFallback = false});
}

final class ApiFailure<T> extends ApiResult<T> {
  final String message;
  final T? fallback;
  const ApiFailure(this.message, {this.fallback});
}

/// Retries an async network operation with short exponential backoff.
Future<T> withRetry<T>(
  Future<T> Function() fn, {
  int maxAttempts = 2,
  Duration initialDelay = const Duration(milliseconds: 350),
}) async {
  Object? lastError;
  for (var attempt = 0; attempt < maxAttempts; attempt++) {
    try {
      return await fn();
    } catch (e) {
      lastError = e;
      if (attempt < maxAttempts - 1) {
        await Future<void>.delayed(initialDelay * (attempt + 1));
      }
    }
  }
  throw lastError ?? StateError('Unknown network failure');
}
