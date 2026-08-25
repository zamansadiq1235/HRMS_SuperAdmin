import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../features/auth/provider/auth_provider.dart';
import '../../features/auth/view/login_screen.dart';
import '../../features/companies/view/companies_list_screen.dart';
import '../../features/dashboard/view/dashboard_screen.dart';
import '../../features/dashboard/view/owner_shell.dart';

class OwnerDestination {
  const OwnerDestination({required this.path, required this.label, required this.icon, required this.selectedIcon, required this.builder});
  final String path;
  final String label;
  final IconData icon;
  final IconData selectedIcon;
  final WidgetBuilder builder;
}

final ownerDestinations = <OwnerDestination>[
  OwnerDestination(
    path: 'overview',
    label: 'Overview',
    icon: Icons.space_dashboard_outlined,
    selectedIcon: Icons.space_dashboard,
    builder: (context) => const PlatformDashboardScreen(),
  ),
  OwnerDestination(
    path: 'companies',
    label: 'Companies',
    icon: Icons.business_outlined,
    selectedIcon: Icons.business,
    builder: (context) => const CompaniesScreen(),
  ),
];

final routerProvider = Provider<GoRouter>((ref) {
  return GoRouter(
    initialLocation: '/login',
    refreshListenable: _AuthListenable(ref),
    redirect: (context, state) {
      final auth = ref.read(authProvider);
      if (auth.isRestoring) return null;

      final isAuthenticated = auth.isAuthenticated;
      final isGoingToLogin = state.matchedLocation == '/login';

      if (!isAuthenticated && !isGoingToLogin) return '/login';
      if (isAuthenticated && isGoingToLogin) return '/owner/overview';
      if (isAuthenticated && state.matchedLocation == '/owner') return '/owner/overview';
      return null;
    },
    routes: [
      GoRoute(path: '/login', builder: (context, state) => const LoginScreen()),
      ShellRoute(
        builder: (context, state, child) => OwnerShell(child: child),
        routes: [
          for (final d in ownerDestinations)
            GoRoute(path: '/owner/${d.path}', builder: (context, state) => d.builder(context)),
        ],
      ),
    ],
  );
});

class _AuthListenable extends ChangeNotifier {
  _AuthListenable(this._ref) {
    _ref.listen(authProvider, (previous, next) {
      final authChanged = previous?.isAuthenticated != next.isAuthenticated;
      final restoreFinished = previous?.isRestoring == true && next.isRestoring == false;
      if (authChanged || restoreFinished) notifyListeners();
    });
  }
  final Ref _ref;
}