import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../models/calculation_entry.dart';
import '../../../../services/core_providers.dart';
import '../../../../services/local_storage_service.dart';

/// Preserves local Rainwater & Eco-Resource calculation history via Riverpod.
class CalculatorHistoryController extends StateNotifier<List<CalculationEntry>> {
  CalculatorHistoryController(this._storage) : super(const []);

  static const _cacheKey = 'assetra_calculation_history_v1';
  final LocalStorageService _storage;

  Future<void> initialize() async {
    final raw = await _storage.readMapList(_cacheKey);
    state = raw.map(CalculationEntry.fromMap).toList();
  }

  Future<void> addEntry(CalculationEntry entry) async {
    final updated = [entry, ...state];
    state = updated;
    await _storage.writeMapList(
      _cacheKey,
      updated.map((e) => e.toMap()).toList(),
    );
  }

  Future<void> removeEntry(String id) async {
    final updated = state.where((e) => e.id != id).toList();
    state = updated;
    await _storage.writeMapList(
      _cacheKey,
      updated.map((e) => e.toMap()).toList(),
    );
  }

  Future<void> clearAll() async {
    state = const [];
    await _storage.writeMapList(_cacheKey, const []);
  }
}

final calculatorHistoryProvider =
    StateNotifierProvider<CalculatorHistoryController, List<CalculationEntry>>(
        (ref) {
  return CalculatorHistoryController(ref.watch(localStorageServiceProvider));
});
