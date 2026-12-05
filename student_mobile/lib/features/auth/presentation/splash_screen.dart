import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/router/route_paths.dart';
import '../../../core/network/realtime_service.dart';
import '../../../core/providers/core_providers.dart';
import '../../../core/theme/app_colors.dart';
import '../../canteen/application/canteen_controller.dart';
import '../../menu/application/menu_controller.dart';
import '../../notifications/application/notification_controller.dart';
import '../application/auth_controller.dart';
import '../domain/auth_state.dart';

class SplashScreen extends ConsumerStatefulWidget {
  const SplashScreen({super.key});

  @override
  ConsumerState<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends ConsumerState<SplashScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(authControllerProvider.notifier).restoreSession();
      ref.read(selectedCanteenIdProvider.notifier).restore().then((_) {
        if (mounted) {
          final int id = ref.read(selectedCanteenIdProvider);
          ref.read(realtimeServiceProvider).joinRoom('canteen:$id');
        }
      });
      final RealtimeService realtime = ref.read(realtimeServiceProvider);
      realtime.on('notification', (dynamic payload) {
        if (payload is Map<String, dynamic>) {
          ref.read(notificationsProvider.notifier)
              .handleRealtimeNotification(payload);
        }
      });
      // Live availability: owner menu edits invalidate the selected canteen's
      // menu and any open food detail, so students never see stale stock.
      realtime.on('food:availability', (dynamic payload) {
        if (payload is! Map<String, dynamic>) return;
        final Object? canteenId = payload['canteenId'];
        final Object? foodId = payload['foodId'];
        ref.invalidate(canteensProvider);
        if (canteenId is num) ref.invalidate(menuProvider(canteenId.toInt()));
        if (foodId is num) ref.invalidate(foodDetailProvider(foodId.toInt()));
      });
      realtime.connect();
    });
  }

  @override
  Widget build(BuildContext context) {
    ref.listen<AuthState>(authControllerProvider, (AuthState? previous, AuthState next) {
      switch (next.status) {
        case AuthStatus.authenticated:
          context.go(RoutePaths.home);
        case AuthStatus.unauthenticated:
          context.go(RoutePaths.login);
        case AuthStatus.unknown:
          break;
      }
    });

    return const Scaffold(
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            Icon(Icons.restaurant, size: 64, color: AppColors.primary),
            SizedBox(height: 24),
            CircularProgressIndicator(),
          ],
        ),
      ),
    );
  }
}
