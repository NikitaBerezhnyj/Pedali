import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:kolo_app/kolo_app.dart';

class AsyncValueView<T> extends StatelessWidget {
  const AsyncValueView({
    super.key,
    required this.value,
    required this.data,
    required this.errorMessage,
    required this.onRetry,
    this.stateHeight,
  });

  final AsyncValue<T> value;
  final Widget Function(T data) data;
  final String errorMessage;
  final VoidCallback onRetry;
  final double? stateHeight;

  @override
  Widget build(BuildContext context) {
    return value.when(
      loading: () => _frame(const Center(child: CircularProgressIndicator())),
      error: (e, st) {
        debugPrint('AsyncValueView error: $e\n$st');

        return _frame(KoloErrorState(message: errorMessage, onRetry: onRetry));
      },
      data: data,
    );
  }

  Widget _frame(Widget child) =>
      stateHeight == null ? child : SizedBox(height: stateHeight, child: child);
}
