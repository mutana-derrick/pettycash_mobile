import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'features/auth/presentation/providers/auth_provider.dart';
import 'features/auth/presentation/screens/force_password_change_screen.dart';
import 'features/auth/presentation/screens/login_screen.dart';
import 'features/daf/presentation/screens/daf_dashboard_screen.dart';
import 'features/hod/presentation/screens/hod_dashboard_screen.dart';
import 'features/staff/presentation/screens/create_requisition_screen.dart';
import 'features/staff/presentation/screens/my_requests_screen.dart';
import 'features/staff/presentation/screens/request_details_screen.dart';
import 'features/approvals/presentation/screens/approval_list_screen.dart';
import 'features/approvals/presentation/screens/approval_details_screen.dart';
import 'features/staff/presentation/screens/edit_returned_request_screen.dart';
import 'features/staff/presentation/screens/staff_dashboard_screen.dart';

final goRouterProvider = Provider<GoRouter>((ref) {
  return GoRouter(
    initialLocation: '/login',
    refreshListenable: RouterRefreshNotifier(ref),
    redirect: (context, state) {
      final authState = ref.read(authProvider);
      final location = state.matchedLocation;

      final isLoggedOut =
          authState.status == AuthStatus.unauthenticated ||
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
          if (location.startsWith('/staff')) return null;
          return '/staff';
        }
        if (user.role == 'hod') {
          if (location.startsWith('/hod')) return null;
          return '/hod';
        }

        if (user.role == 'daf') {
          if (location.startsWith('/daf')) return null;
          return '/daf';
        }
      }

      return '/login';
    },
    routes: [
      GoRoute(path: '/login', builder: (context, state) => const LoginScreen()),
      GoRoute(
        path: '/force-password-change',
        builder: (context, state) => const ForcePasswordChangeScreen(),
      ),
      GoRoute(
        path: '/staff',
        builder: (context, state) => const StaffDashboardScreen(),
      ),
      GoRoute(
        path: '/staff/create',
        builder: (context, state) => const CreateRequisitionScreen(),
      ),
      GoRoute(
        path: '/staff/requests',
        builder: (context, state) => const MyRequestsScreen(),
      ),
      GoRoute(
        path: '/staff/request/:id',
        builder: (context, state) {
          final id = int.parse(state.pathParameters['id']!);
          return RequestDetailsScreen(requisitionId: id);
        },
      ),
      GoRoute(
        path: '/hod/approvals',
        builder: (context, state) => const ApprovalListScreen(role: 'hod'),
      ),
      GoRoute(
        path: '/hod/request/:id',
        builder: (context, state) {
          final id = int.parse(state.pathParameters['id']!);
          return ApprovalDetailsScreen(requisitionId: id, role: 'hod');
        },
      ),
      GoRoute(
        path: '/daf/approvals',
        builder: (context, state) => const ApprovalListScreen(role: 'daf'),
      ),
      GoRoute(
        path: '/daf/request/:id',
        builder: (context, state) {
          final id = int.parse(state.pathParameters['id']!);
          return ApprovalDetailsScreen(requisitionId: id, role: 'daf');
        },
      ),
      GoRoute(
        path: '/staff/request/:id/edit',
        builder: (context, state) {
          final id = int.parse(state.pathParameters['id']!);
          return EditReturnedRequestScreen(requisitionId: id);
        },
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
