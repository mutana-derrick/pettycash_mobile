import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'features/auth/presentation/providers/auth_provider.dart';
import 'features/auth/presentation/screens/force_password_change_screen.dart';
import 'features/auth/presentation/screens/login_screen.dart';
import 'features/daf/presentation/screens/daf_dashboard_screen.dart';
import 'features/hod/presentation/screens/hod_dashboard_screen.dart';
import 'features/staff/presentation/screens/staff_dashboard_screen.dart';

final goRouterProvider = Provider<GoRouter>((ref) {
  return GoRouter(
    initialLocation: '/login',
    refreshListenable: RouterRefreshNotifier(ref),
    redirect: (context, state) { 
      final authState = ref.read(authProvider);
      final location = state.matchedLocation;

      final isLoggedOut = authState.status == AuthStatus.unauthenticated ||
          authState.status == AuthStatus.initial ||
          authState.status == AuthStatus.error;

      if (authState.status == AuthStatus.loading) {
        return null;
      }

      if (isLoggedOut) {
        return location == '/login' ? null : '/login';
      }

      if (authState.status == AuthStatus.passwordChangeRequired) {
        return location == '/force-password-change'
            ? null
            : '/force-password-change';
      }

      final user = authState.user;
      if (user == null) return '/login';

      if (authState.status == AuthStatus.authenticated) {
        if (user.role == 'staff') {
          return location == '/staff' ? null : '/staff';
        }
        if (user.role == 'hod') {
          return location == '/hod' ? null : '/hod';
        }
        if (user.role == 'daf') {
          return location == '/daf' ? null : '/daf';
        }
      }

      return '/login';
    },
    routes: [
      GoRoute(
        path: '/login',
        builder: (context, state) => const LoginScreen(),
      ),
      GoRoute(
        path: '/force-password-change',
        builder: (context, state) => const ForcePasswordChangeScreen(),
      ),
      GoRoute(
        path: '/staff',
        builder: (context, state) => const StaffDashboardScreen(),
      ),
      GoRoute(
        path: '/hod',
        builder: (context, state) => const HodDashboardScreen(),
      ),
      GoRoute(
        path: '/daf',
        builder: (context, state) => const DafDashboardScreen(),
      ),
    ],
  );
});

class RouterRefreshNotifier extends ChangeNotifier {
  RouterRefreshNotifier(this.ref) {
    ref.listen<AuthState>(authProvider, (_, __) {
      notifyListeners();
    });
  }

  final Ref ref;
}