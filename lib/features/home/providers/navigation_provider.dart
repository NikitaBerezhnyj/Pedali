import 'package:flutter_riverpod/flutter_riverpod.dart';

enum AppTab { home, rides, progress }

enum ProgressView { stats, achievements }

class _Selection<T> extends Notifier<T> {
  _Selection(this._initial);

  final T _initial;

  @override
  T build() => _initial;

  void select(T value) => state = value;
}

final appTabProvider = NotifierProvider<_Selection<AppTab>, AppTab>(
  () => _Selection(AppTab.home),
);

final progressViewProvider =
    NotifierProvider<_Selection<ProgressView>, ProgressView>(
      () => _Selection(ProgressView.stats),
    );
