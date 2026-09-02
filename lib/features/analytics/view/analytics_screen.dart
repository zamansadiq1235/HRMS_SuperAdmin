import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fl_chart/fl_chart.dart';
import '../../../core/widgets/app_widgets.dart';
import '../provider/analytics_provider.dart';

class AnalyticsScreen extends ConsumerStatefulWidget {
  const AnalyticsScreen({super.key});

  @override
  ConsumerState<AnalyticsScreen> createState() => _AnalyticsScreenState();
}

class _AnalyticsScreenState extends ConsumerState<AnalyticsScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(analyticsProvider.notifier).fetchAnalytics();
    });
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(analyticsProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Analytics'),
        actions: [
          IconButton(icon: const Icon(Icons.refresh), onPressed: () => ref.read(analyticsProvider.notifier).fetchAnalytics()),
        ],
      ),
      body: Builder(builder: (context) {
        if (state.isLoading && state.planDistribution.isEmpty) return const LoadingView();
        if (state.errorMessage != null && state.planDistribution.isEmpty) {
          return ErrorView(message: state.errorMessage!, onRetry: () => ref.read(analyticsProvider.notifier).fetchAnalytics());
        }
        return ListView(
          padding: const EdgeInsets.all(24),
          children: [
            // ---- MRR headline card ----
            Card(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Row(
                  children: [
                    Icon(Icons.attach_money, size: 40, color: Colors.green.shade700),
                    const SizedBox(width: 16),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Monthly Recurring Revenue', style: Theme.of(context).textTheme.bodyMedium),
                        Text(
                          '\$${state.mrr.toStringAsFixed(2)}',
                          style: Theme.of(context).textTheme.headlineMedium?.copyWith(fontWeight: FontWeight.w700),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 24),

            LayoutBuilder(builder: (context, constraints) {
              final isWide = constraints.maxWidth > 900;
              final companyGrowthChart = _buildGrowthChart(context, 'New Companies (last 6 months)', state.companyGrowth, Colors.indigo);
              final employeeGrowthChart = _buildGrowthChart(context, 'New Employees (last 6 months)', state.employeeGrowth, Colors.teal);

              if (isWide) {
                return Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(child: companyGrowthChart),
                    const SizedBox(width: 16),
                    Expanded(child: employeeGrowthChart),
                  ],
                );
              }
              return Column(children: [companyGrowthChart, const SizedBox(height: 16), employeeGrowthChart]);
            }),

            const SizedBox(height: 24),
            Text('Plan Distribution', style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600)),
            const SizedBox(height: 12),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  children: state.planDistribution.map((p) {
                    final maxCount = state.planDistribution.map((e) => e.companyCount).fold(1, (a, b) => a > b ? a : b);
                    return Padding(
                      padding: const EdgeInsets.symmetric(vertical: 6),
                      child: Row(
                        children: [
                          SizedBox(width: 100, child: Text(p.planName)),
                          Expanded(
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(4),
                              child: LinearProgressIndicator(
                                value: p.companyCount / maxCount,
                                minHeight: 16,
                                backgroundColor: Theme.of(context).colorScheme.surfaceContainerHighest,
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          SizedBox(width: 30, child: Text('${p.companyCount}', textAlign: TextAlign.right)),
                        ],
                      ),
                    );
                  }).toList(),
                ),
              ),
            ),

            const SizedBox(height: 24),
            Text('Company Status', style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600)),
            const SizedBox(height: 12),
            Wrap(
              spacing: 12,
              runSpacing: 12,
              children: state.statusBreakdown.map((s) => Chip(label: Text('${s.status}: ${s.count}'))).toList(),
            ),
          ],
        );
      }),
    );
  }

  Widget _buildGrowthChart(BuildContext context, String title, List<GrowthPoint> points, Color color) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title, style: Theme.of(context).textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700)),
            const SizedBox(height: 16),
            SizedBox(
              height: 180,
              child: points.isEmpty
                  ? const Center(child: Text('No data yet'))
                  : BarChart(
                      BarChartData(
                        gridData: const FlGridData(show: false),
                        borderData: FlBorderData(show: false),
                        titlesData: FlTitlesData(
                          leftTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                          topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                          rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                          bottomTitles: AxisTitles(
                            sideTitles: SideTitles(
                              showTitles: true,
                              getTitlesWidget: (value, meta) {
                                final index = value.toInt();
                                if (index < 0 || index >= points.length) return const SizedBox();
                                final label = points[index].month.substring(5); // 'MM'
                                return Padding(padding: const EdgeInsets.only(top: 4), child: Text(label, style: const TextStyle(fontSize: 10)));
                              },
                            ),
                          ),
                        ),
                        barGroups: points.asMap().entries.map((e) {
                          return BarChartGroupData(
                            x: e.key,
                            barRods: [BarChartRodData(toY: e.value.count.toDouble(), color: color, width: 18, borderRadius: BorderRadius.circular(4))],
                          );
                        }).toList(),
                      ),
                    ),
            ),
          ],
        ),
      ),
    );
  }
}