import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:hrms_ownerside/core/routes/app_routers.dart';
import '../../auth/provider/auth_provider.dart';

class OwnerShell extends ConsumerWidget {
  const OwnerShell({super.key, required this.child});
  final Widget child;

  int _currentIndexFor(BuildContext context) {
    final location = GoRouterState.of(context).matchedLocation;
    final index = ownerDestinations.indexWhere((d) => location == '/owner/${d.path}');
    return index == -1 ? 0 : index;
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final selectedIndex = _currentIndexFor(context);

    return Scaffold(
      body: Row(
        children: [
          NavigationRail(
            selectedIndex: selectedIndex,
            onDestinationSelected: (index) => context.go('/owner/${ownerDestinations[index].path}'),
            labelType: NavigationRailLabelType.all,
            leading: const Padding(
              padding: EdgeInsets.symmetric(vertical: 16),
              child: CircleAvatar(radius: 20, child: Icon(Icons.admin_panel_settings_outlined)),
            ),
            trailing: Expanded(
              child: Align(
                alignment: Alignment.bottomCenter,
                child: Padding(
                  padding: const EdgeInsets.only(bottom: 16),
                  child: IconButton(
                    icon: const Icon(Icons.logout_outlined),
                    tooltip: 'Sign out',
                    onPressed: () => ref.read(authProvider.notifier).logout(),
                  ),
                ),
              ),
            ),
            destinations: [
              for (final d in ownerDestinations)
                NavigationRailDestination(icon: Icon(d.icon), selectedIcon: Icon(d.selectedIcon), label: Text(d.label)),
            ],
          ),
          const VerticalDivider(width: 1),
          Expanded(child: child),
        ],
      ),
    );
  }
}