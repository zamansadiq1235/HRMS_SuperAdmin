import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../features/analytics/view/analytics_screen.dart';
import '../../features/audit_logs/view/audit_logs_screen.dart';
import '../../features/auth/provider/auth_provider.dart';
import '../../features/auth/view/login_screen.dart';
import '../../features/companies/view/companies_list_screen.dart';
import '../../features/dashboard/view/dashboard_screen.dart';
import '../../features/dashboard/view/owner_shell.dart';
import '../../features/features_flags/view/feature_flag_screen.dart';
import '../../features/support_tickets/view/support_ticket_screen.dart';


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
  OwnerDestination(
    path: 'feature-flags',
    label: 'Feature Flags',
    icon: Icons.flag_outlined,
    selectedIcon: Icons.flag,
    builder: (context) => const FeatureFlagsScreen(),
  ),
  
OwnerDestination(
  path: 'support-tickets',
  label: 'Support',
  icon: Icons.support_agent_outlined,
  selectedIcon: Icons.support_agent,
  builder: (context) => const SupportTicketsScreen(),
),
OwnerDestination(
  path: 'audit-logs',
  label: 'Audit Logs',
  icon: Icons.history,
  selectedIcon: Icons.history_toggle_off,
  builder: (context) => const AuditLogsScreen(),
),

OwnerDestination(
  path: 'analytics',
  label: 'Analytics',
  icon: Icons.bar_chart_outlined,
  selectedIcon: Icons.bar_chart,
  builder: (context) => const AnalyticsScreen(),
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