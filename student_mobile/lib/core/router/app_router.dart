import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../features/auth/application/auth_controller.dart';
import '../../features/auth/domain/auth_state.dart';
import '../../features/auth/presentation/login_screen.dart';
import '../../features/auth/presentation/splash_screen.dart';
import '../../features/canteen/presentation/canteen_selection_screen.dart';
import '../../features/cart/presentation/cart_screen.dart';
import '../../features/checkout/presentation/checkout_screen.dart';
import '../../features/favorites/presentation/favorites_screen.dart';
import '../../features/home/presentation/home_screen.dart';
import '../../features/menu/presentation/explore_screen.dart';
import '../../features/menu/presentation/food_details_screen.dart';
import '../../features/menu/presentation/menu_screen.dart';
import '../../features/menu/presentation/search_screen.dart';
import '../../features/notifications/presentation/notifications_screen.dart';
import '../../features/orders/presentation/order_confirmation_screen.dart';
import '../../features/orders/presentation/order_tracking_screen.dart';
import '../../features/orders/presentation/receipt_screen.dart';
import '../../features/ratings/presentation/rating_screen.dart';
import '../../features/orders/presentation/orders_screen.dart';
import '../../features/profile/presentation/change_password_screen.dart';
import '../../features/profile/presentation/edit_profile_screen.dart';
import '../../features/profile/presentation/profile_screen.dart';
import '../../features/settings/presentation/settings_screen.dart';
import 'app_shell.dart';
import 'route_paths.dart';

/// Router is provided through Riverpod so the auth guard can read session
/// state without a BuildContext and tests can override it.
final appRouterProvider = Provider<GoRouter>((Ref ref) {
  return GoRouter(
    initialLocation: RoutePaths.splash,
    debugLogDiagnostics: false,
    redirect: (BuildContext context, GoRouterState state) {
      final AuthStatus status = ref.read(authControllerProvider).status;
      final bool atSplash = state.matchedLocation == RoutePaths.splash;
      final bool atLogin = state.matchedLocation == RoutePaths.login;

      if (status == AuthStatus.unknown) return null;
      if (status == AuthStatus.unauthenticated && !atLogin && !atSplash) {
        return RoutePaths.login;
      }
      if (status == AuthStatus.authenticated && (atLogin || atSplash)) {
        return RoutePaths.home;
      }
      return null;
    },
    routes: <RouteBase>[
      GoRoute(path: RoutePaths.splash, builder: (_, _) => const SplashScreen()),
      GoRoute(path: RoutePaths.login, builder: (_, _) => const LoginScreen()),
      GoRoute(
        path: RoutePaths.notifications,
        builder: (_, _) => const NotificationsScreen(),
      ),
      GoRoute(path: RoutePaths.cart, builder: (_, _) => const CartScreen()),
      GoRoute(path: RoutePaths.checkout, builder: (_, _) => const CheckoutScreen()),
      GoRoute(
        path: '/orders/confirmation/:id',
        builder: (_, GoRouterState state) => OrderConfirmationScreen(
          orderId: state.pathParameters['id'] ?? '',
        ),
      ),
      StatefulShellRoute.indexedStack(
        builder: (BuildContext context, GoRouterState state, StatefulNavigationShell shell) =>
            AppShell(navigationShell: shell),
        branches: <StatefulShellBranch>[
          StatefulShellBranch(
            routes: <RouteBase>[
              GoRoute(path: RoutePaths.home, builder: (_, _) => const HomeScreen()),
              GoRoute(
                path: RoutePaths.canteens,
                builder: (_, _) => const CanteenSelectionScreen(),
              ),
              GoRoute(path: RoutePaths.menu, builder: (_, _) => const MenuScreen()),
              GoRoute(path: RoutePaths.search, builder: (_, _) => const SearchScreen()),
              GoRoute(
                path: '/foods/:id',
                builder: (_, GoRouterState state) => FoodDetailsScreen(
                  foodId: state.pathParameters['id'] ?? '',
                ),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: <RouteBase>[
              GoRoute(path: RoutePaths.explore, builder: (_, _) => const ExploreScreen()),
            ],
          ),
          StatefulShellBranch(
            routes: <RouteBase>[
              GoRoute(
                path: RoutePaths.orders,
                builder: (_, _) => const OrdersScreen(),
                routes: <RouteBase>[
                  GoRoute(
                    path: ':id/track',
                    builder: (_, GoRouterState state) => OrderTrackingScreen(
                      orderId: state.pathParameters['id'] ?? '',
                    ),
                  ),
                  GoRoute(
                    path: ':id/rate',
                    builder: (_, GoRouterState state) => RatingScreen(
                      orderId: state.pathParameters['id'] ?? '',
                    ),
                  ),
                  GoRoute(
                    path: ':id/receipt',
                    builder: (_, GoRouterState state) => ReceiptScreen(
                      orderId: state.pathParameters['id'] ?? '',
                    ),
                  ),
                ],
              ),
            ],
          ),
          StatefulShellBranch(
            routes: <RouteBase>[
              GoRoute(path: RoutePaths.favorites, builder: (_, _) => const FavoritesScreen()),
            ],
          ),
          StatefulShellBranch(
            routes: <RouteBase>[
              GoRoute(
                path: RoutePaths.profile,
                builder: (_, _) => const ProfileScreen(),
                routes: <RouteBase>[
                  GoRoute(
                    path: 'edit',
                    builder: (_, _) => const EditProfileScreen(),
                  ),
                  GoRoute(
                    path: 'password',
                    builder: (_, _) => const ChangePasswordScreen(),
                  ),
                ],
              ),
              GoRoute(
                path: RoutePaths.settings,
                builder: (_, _) => const SettingsScreen(),
              ),
            ],
          ),
        ],
      ),
    ],
  );
});
