import 'package:backstage/core/api/api_exception.dart';
import 'package:flutter/material.dart';

/// A failed load with nothing cached: what went wrong and a Retry button.
class ErrorView extends StatelessWidget {
  const ErrorView({super.key, required this.error, required this.onRetry});

  final ApiException error;
  final VoidCallback onRetry;

  /// The sealed hierarchy makes this switch exhaustive: a new exception
  /// type will not compile until it has a title here.
  String get title => switch (error) {
    NoConnectionException() => 'No connection',
    TimeoutApiException() => 'The festival server is slow',
    NotFoundException() => 'The lineup is gone',
    ServerException() => 'The festival server is down',
    UnauthorizedException() => 'Sign in again',
    BadResponseException() => 'Something went wrong',
  };

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.wifi_off, size: 48),
            const SizedBox(height: 12),
            Text(title, style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 4),
            Text(error.message, textAlign: TextAlign.center),
            const SizedBox(height: 16),
            FilledButton.icon(
              onPressed: onRetry,
              icon: const Icon(Icons.refresh),
              label: const Text('Retry'),
            ),
          ],
        ),
      ),
    );
  }
}
