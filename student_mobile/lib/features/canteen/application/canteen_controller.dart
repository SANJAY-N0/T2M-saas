import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/providers/core_providers.dart';
import '../../../core/storage/app_preferences.dart';
import '../data/api_canteen_repository.dart';
import '../domain/canteen.dart';
import '../domain/canteen_repository.dart';

final canteenRepositoryProvider = Provider<CanteenRepository>((Ref ref) {
  return ApiCanteenRepository(ref.read(apiClientProvider));
});

final canteensProvider = FutureProvider<List<Canteen>>((Ref ref) async {
  return ref.read(canteenRepositoryProvider).getCanteens();
});

/// Selected canteen id. Persisted for the authenticated student, and affects
/// menu, cart, orders and pickup token in later phases.
final selectedCanteenIdProvider =
    NotifierProvider<SelectedCanteenController, int>(SelectedCanteenController.new);

class SelectedCanteenController extends Notifier<int> {
  @override
  int build() => 1;

  Future<void> restore() async {
    final PreferencesStorage prefs = await ref.read(preferencesProvider.future);
    final String? stored = await prefs.read(PreferenceKeys.selectedCanteenId);
    if (stored != null) state = int.tryParse(stored) ?? 1;
  }

  Future<void> select(int id) async {
    state = id;
    final PreferencesStorage prefs = await ref.read(preferencesProvider.future);
    await prefs.write(PreferenceKeys.selectedCanteenId, '$id');
  }
}

final selectedCanteenProvider = FutureProvider<Canteen?>((Ref ref) async {
  final int id = ref.watch(selectedCanteenIdProvider);
  final List<Canteen> canteens = await ref.watch(canteensProvider.future);
  for (final Canteen canteen in canteens) {
    if (canteen.id == id) return canteen;
  }
  return canteens.isEmpty ? null : canteens.first;
});
