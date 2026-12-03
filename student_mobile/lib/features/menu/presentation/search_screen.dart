import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/error/app_exception.dart';
import '../../../core/router/route_paths.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/utils/debouncer.dart';
import '../../../shared/widgets/empty_state.dart';
import '../../../shared/widgets/error_state.dart';
import '../../../shared/widgets/food_card.dart';
import '../../../shared/widgets/loading_state.dart';
import '../../canteen/application/canteen_controller.dart';
import '../application/menu_controller.dart';
import '../domain/food_item.dart';

class SearchScreen extends ConsumerStatefulWidget {
  const SearchScreen({super.key});

  @override
  ConsumerState<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends ConsumerState<SearchScreen> {
  final TextEditingController _controller = TextEditingController();
  final Debouncer _debouncer = Debouncer(const Duration(milliseconds: 350));

  @override
  void initState() {
    super.initState();
    _controller.addListener(() {
      final String text = _controller.text;
      _debouncer(() {
        if (mounted) ref.read(searchQueryProvider.notifier).set(text);
      });
    });
  }

  @override
  void dispose() {
    _debouncer.dispose();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final int canteenId = ref.watch(selectedCanteenIdProvider);
    final String query = ref.watch(searchQueryProvider).trim();
    final String key = '$canteenId|All|$query';

    return Scaffold(
      appBar: AppBar(
        title: TextField(
          controller: _controller,
          autofocus: true,
          decoration: InputDecoration(
            hintText: 'Search food or category',
            border: InputBorder.none,
            suffixIcon: _controller.text.isEmpty
                ? const Icon(Icons.search, size: 20)
                : IconButton(
                    icon: const Icon(Icons.clear),
                    tooltip: 'Clear search',
                    onPressed: () {
                      _debouncer.cancel();
                      _controller.clear();
                      ref.read(searchQueryProvider.notifier).set('');
                    },
                  ),
          ),
        ),
      ),
      body: query.isEmpty
          ? const EmptyState(
              icon: Icons.search,
              title: 'Find your next meal',
              message: 'Type a food name or category, e.g. "burger" or "Lunch".',
            )
          : ref.watch(searchResultsProvider(key)).when(
                loading: () => const Padding(
                  padding: EdgeInsets.all(AppSpacing.l),
                  child: LoadingState(items: 5),
                ),
                error: (Object error, StackTrace stack) => ErrorState(
                  title: 'Search failed',
                  message: error is AppException ? error.message : 'Please try again.',
                  onRetry: () => ref.invalidate(searchResultsProvider(key)),
                ),
                data: (List<FoodItem> results) {
                  if (results.isEmpty) {
                    return EmptyState(
                      icon: Icons.search_off,
                      title: 'No results for "$query"',
                      message: 'Try a different name or category.',
                    );
                  }
                  return ListView.separated(
                    padding: const EdgeInsets.all(AppSpacing.l),
                    itemCount: results.length,
                    separatorBuilder: (_, _) => const SizedBox(height: AppSpacing.s),
                    itemBuilder: (BuildContext context, int index) {
                      final FoodItem food = results[index];
                      return FoodCard(
                        food: food,
                        onTap: () => context.push(RoutePaths.foodDetails('${food.id}')),
                      );
                    },
                  );
                },
              ),
    );
  }
}
