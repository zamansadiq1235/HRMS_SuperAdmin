// ignore_for_file: unnecessary_underscores, use_build_context_synchronously

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/widgets/app_widgets.dart';
import '../../plans/provider/plan_provider.dart';
import '../provider/companies_provider.dart';
import 'company_details_screen.dart';

class CompaniesScreen extends ConsumerStatefulWidget {
  const CompaniesScreen({super.key});

  @override
  ConsumerState<CompaniesScreen> createState() => _CompaniesScreenState();
}

class _CompaniesScreenState extends ConsumerState<CompaniesScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(companiesProvider.notifier).fetchCompanies();
    });
  }

  // Add this method inside _CompaniesScreenState:
  Future<void> _showManagePlanDialog(Company company) async {
    final plansState = ref.read(plansProvider);
    if (plansState.plans.isEmpty) {
      await ref.read(plansProvider.notifier).fetchPlans();
    }
    final plans = ref.read(plansProvider).plans;
    String? selectedPlanId;
    String? errorText;

    final result = await showDialog<bool>(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: Text('Manage Plan — ${company.name}'),
          content: SizedBox(
            width: 380,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  'Current plan: ${company.planName ?? "None"}',
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
                const SizedBox(height: 16),
                DropdownButtonFormField<String>(
                  initialValue: selectedPlanId,
                  decoration: const InputDecoration(labelText: 'New plan'),
                  items: plans
                      .map(
                        (p) => DropdownMenuItem(
                          value: p.id,
                          child: Text(
                            '${p.name} — \$${p.priceMonthly.toStringAsFixed(0)}/mo (${p.employeeLimit} employees)',
                          ),
                        ),
                      )
                      .toList(),
                  onChanged: (v) => setDialogState(() => selectedPlanId = v),
                ),
                if (errorText != null) DialogErrorText(message: errorText!),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(false),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () async {
                if (selectedPlanId == null) {
                  setDialogState(() => errorText = 'Select a plan');
                  return;
                }
                final error = await ref
                    .read(plansProvider.notifier)
                    .assignPlan(company.id, selectedPlanId!);
                if (error != null) {
                  setDialogState(() => errorText = error);
                  return;
                }
                if (context.mounted) Navigator.of(context).pop(true);
              },
              child: const Text('Assign Plan'),
            ),
          ],
        ),
      ),
    );

    if (result == true && mounted) {
      ref
          .read(companiesProvider.notifier)
          .fetchCompanies(); // refresh so planName updates
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Plan updated')));
    }
  }

  Future<void> _showCredentialsDialog(NewCompanyCredentials creds) async {
    await showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        title: const Text('Company created'),
        content: SizedBox(
          width: 380,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Theme.of(context).colorScheme.errorContainer,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  'These are the new company_admin\'s login credentials — shown only once.',
                  style: TextStyle(
                    color: Theme.of(context).colorScheme.onErrorContainer,
                    fontSize: 13,
                  ),
                ),
              ),
              const SizedBox(height: 16),
              _CredentialRow(label: 'Email', value: creds.email),
              _CredentialRow(label: 'Password', value: creds.temporaryPassword),
            ],
          ),
        ),
        actions: [
          FilledButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }

  Future<void> _showCreateDialog() async {
    final nameController = TextEditingController();
    final industryController = TextEditingController();
    final countryController = TextEditingController();
    final adminEmailController = TextEditingController();
    final adminNameController = TextEditingController();
    String? errorText;

    final result = await showDialog<bool>(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: const Text('New Company'),
          content: SizedBox(
            width: 420,
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextField(
                    controller: nameController,
                    decoration: const InputDecoration(
                      labelText: 'Company Name *',
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: industryController,
                    decoration: const InputDecoration(labelText: 'Industry'),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: countryController,
                    decoration: const InputDecoration(labelText: 'Country'),
                  ),
                  const Divider(height: 32),
                  Align(
                    alignment: Alignment.centerLeft,
                    child: Text(
                      'First Company Admin',
                      style: Theme.of(context).textTheme.labelLarge?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),
                  TextField(
                    controller: adminNameController,
                    decoration: const InputDecoration(
                      labelText: 'Admin Full Name *',
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: adminEmailController,
                    keyboardType: TextInputType.emailAddress,
                    decoration: const InputDecoration(
                      labelText: 'Admin Email *',
                    ),
                  ),
                  if (errorText != null) DialogErrorText(message: errorText!),
                ],
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(false),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () async {
                if (nameController.text.trim().isEmpty ||
                    adminEmailController.text.trim().isEmpty ||
                    adminNameController.text.trim().isEmpty) {
                  setDialogState(
                    () => errorText =
                        'Company name, admin name, and admin email are required',
                  );
                  return;
                }
                final res = await ref
                    .read(companiesProvider.notifier)
                    .createCompany(
                      name: nameController.text.trim(),
                      industry: industryController.text.trim(),
                      country: countryController.text.trim(),
                      adminEmail: adminEmailController.text.trim(),
                      adminFullName: adminNameController.text.trim(),
                    );
                if (!res.isSuccess) {
                  setDialogState(() => errorText = res.errorMessage);
                  return;
                }
                if (context.mounted) {
                  Navigator.of(context).pop(true);
                  await _showCredentialsDialog(res.credentials!);
                }
              },
              child: const Text('Create Company'),
            ),
          ],
        ),
      ),
    );

    if (result == true && mounted) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Company created')));
    }
  }

  Future<void> _confirmStatusChange(Company company, String newStatus) async {
    final actionLabel = newStatus == 'suspended'
        ? 'Suspend'
        : newStatus == 'active'
        ? 'Activate'
        : 'Delete';
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('$actionLabel "${company.name}"?'),
        content: Text(
          newStatus == 'suspended'
              ? 'This company\'s admins and employees will be unable to log in until reactivated.'
              : newStatus == 'deleted'
              ? 'This marks the company as deleted. This is a serious action — confirm you intend to do this.'
              : 'This company will regain full access.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            style: newStatus != 'active'
                ? FilledButton.styleFrom(
                    backgroundColor: Theme.of(context).colorScheme.error,
                  )
                : null,
            onPressed: () => Navigator.of(context).pop(true),
            child: Text(actionLabel),
          ),
        ],
      ),
    );
    if (confirmed == true) {
      await ref
          .read(companiesProvider.notifier)
          .updateStatus(company.id, newStatus);
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(companiesProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Companies'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () =>
                ref.read(companiesProvider.notifier).fetchCompanies(),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _showCreateDialog,
        icon: const Icon(Icons.add_business_outlined),
        label: const Text('New Company'),
      ),
      body: Builder(
        builder: (context) {
          if (state.isLoading && state.companies.isEmpty) {
            return const LoadingView();
          }
          if (state.errorMessage != null && state.companies.isEmpty) {
            return ErrorView(
              message: state.errorMessage!,
              onRetry: () =>
                  ref.read(companiesProvider.notifier).fetchCompanies(),
            );
          }
          if (state.companies.isEmpty) {
            return const EmptyView(
              message: 'No companies yet. Create the first one.',
              icon: Icons.business_outlined,
            );
          }
          return ListView.separated(
            padding: const EdgeInsets.all(16),
            itemCount: state.companies.length,
            separatorBuilder: (_, __) => const Divider(height: 1),
            itemBuilder: (context, index) {
              final c = state.companies[index];
              return ListTile(
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (context) => CompanyDetailScreen(
                      companyId: c.id,
                      companyName: c.name,
                    ),
                  ),
                ),
                leading: StatusAvatar(
                  icon: Icons.business_outlined,
                  status: c.status,
                ),
                title: Text(c.name),
                subtitle: Text(
                  [
                    if (c.industry != null) c.industry!,
                    '${c.employeeCount} employees',
                    if (c.planName != null) c.planName!,
                  ].join(' · '),
                ),
                trailing: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    StatusChip(label: c.status),
                    PopupMenuButton<String>(
                      onSelected: (value) {
                        if (value == 'manage_plan') {
                          _showManagePlanDialog(c);
                        } else {
                          _confirmStatusChange(c, value);
                        }
                      },
                      itemBuilder: (context) => [
                        const PopupMenuItem(
                          value: 'manage_plan',
                          child: Text('Manage Plan'),
                        ),
                        if (c.status != 'active')
                          const PopupMenuItem(
                            value: 'active',
                            child: Text('Activate'),
                          ),
                        if (c.status != 'suspended')
                          const PopupMenuItem(
                            value: 'suspended',
                            child: Text('Suspend'),
                          ),
                        if (c.status != 'deleted')
                          const PopupMenuItem(
                            value: 'deleted',
                            child: Text('Delete'),
                          ),
                      ],
                    ),
                  ],
                ),
              );
            },
          );
        },
      ),
    );
  }
}

class _CredentialRow extends StatelessWidget {
  const _CredentialRow({required this.label, required this.value});
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          SizedBox(
            width: 80,
            child: Text(
              label,
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
          ),
          Expanded(
            child: SelectableText(
              value,
              style: const TextStyle(fontFamily: 'monospace'),
            ),
          ),
        ],
      ),
    );
  }
}
