import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:fl_chart/fl_chart.dart';
import '../../reminder/bloc/reminder_bloc.dart';
import '../../reminder/bloc/reminder_state.dart';
import '../../../core/widgets/glass_card.dart';
import '../../../core/constants/app_enums.dart';
import '../../../core/constants/app_colors.dart';

class DashboardPage extends StatelessWidget {
  const DashboardPage({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: Text('Visual Analytics & Dashboard', style: theme.textTheme.headlineMedium),
      ),
      body: BlocBuilder<ReminderBloc, ReminderState>(
        builder: (context, state) {
          if (state is ReminderLoadingState) {
            return const Center(child: CircularProgressIndicator());
          }

          if (state is ReminderLoadedState) {
            final all = state.allItems;
            final total = state.totalCount;
            final completed = state.completedCount;
            final overdue = state.overdueCount;

            final criticalCount = all.where((i) => i.priority == PriorityLevel.critical).length;
            final highCount = all.where((i) => i.priority == PriorityLevel.high).length;
            final medCount = all.where((i) => i.priority == PriorityLevel.medium).length;
            final lowCount = all.where((i) => i.priority == PriorityLevel.low).length;

            return SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Row 1: KPI Stat Cards
                  Row(
                    children: [
                      Expanded(
                        child: _buildStatCard(
                          context,
                          'Total Reminders',
                          '$total',
                          Icons.list_alt_rounded,
                          Colors.indigo,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: _buildStatCard(
                          context,
                          'Completed Tasks',
                          '$completed',
                          Icons.task_alt_rounded,
                          const Color(0xFF10B981),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: _buildStatCard(
                          context,
                          'Overdue Items',
                          '$overdue',
                          Icons.warning_amber_rounded,
                          Colors.redAccent,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: _buildStatCard(
                          context,
                          'Active Streak',
                          '🔥 5 Days',
                          Icons.local_fire_department_rounded,
                          Colors.orangeAccent,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),

                  // Chart 1: Completion Trend Line Chart
                  Text('Weekly Productivity Trend', style: theme.textTheme.titleLarge),
                  const SizedBox(height: 12),
                  GlassCard(
                    child: SizedBox(
                      height: 200,
                      child: LineChart(
                        LineChartData(
                          gridData: const FlGridData(show: false),
                          titlesData: FlTitlesData(
                            leftTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                            topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                            rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                            bottomTitles: AxisTitles(
                              sideTitles: SideTitles(
                                showTitles: true,
                                getTitlesWidget: (val, meta) {
                                  const days = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
                                  if (val.toInt() >= 0 && val.toInt() < days.length) {
                                    return Text(
                                      days[val.toInt()],
                                      style: const TextStyle(fontSize: 11, color: Colors.grey),
                                    );
                                  }
                                  return const Text('');
                                },
                              ),
                            ),
                          ),
                          borderData: FlBorderData(show: false),
                          lineBarsData: [
                            LineChartBarData(
                              spots: const [
                                FlSpot(0, 2),
                                FlSpot(1, 4),
                                FlSpot(2, 3),
                                FlSpot(3, 7),
                                FlSpot(4, 5),
                                FlSpot(5, 8),
                                FlSpot(6, 6),
                              ],
                              isCurved: true,
                              color: theme.colorScheme.primary,
                              barWidth: 4,
                              belowBarData: BarAreaData(
                                show: true,
                                color: theme.colorScheme.primary.withValues(alpha: 0.2),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),

                  const SizedBox(height: 24),

                  // Chart 2: Priority Distribution Donut Chart
                  Text('Priority Distribution', style: theme.textTheme.titleLarge),
                  const SizedBox(height: 12),
                  GlassCard(
                    child: Row(
                      children: [
                        SizedBox(
                          height: 160,
                          width: 160,
                          child: PieChart(
                            PieChartData(
                              sectionsSpace: 4,
                              centerSpaceRadius: 40,
                              sections: [
                                PieChartSectionData(
                                  value: (criticalCount == 0 ? 1 : criticalCount).toDouble(),
                                  color: AppColors.priorityCritical,
                                  title: '$criticalCount',
                                  radius: 30,
                                  titleStyle: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                                ),
                                PieChartSectionData(
                                  value: (highCount == 0 ? 1 : highCount).toDouble(),
                                  color: AppColors.priorityHigh,
                                  title: '$highCount',
                                  radius: 30,
                                  titleStyle: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                                ),
                                PieChartSectionData(
                                  value: (medCount == 0 ? 1 : medCount).toDouble(),
                                  color: AppColors.priorityMedium,
                                  title: '$medCount',
                                  radius: 30,
                                  titleStyle: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                                ),
                                PieChartSectionData(
                                  value: (lowCount == 0 ? 1 : lowCount).toDouble(),
                                  color: AppColors.priorityLow,
                                  title: '$lowCount',
                                  radius: 30,
                                  titleStyle: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                                ),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(width: 20),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              _buildLegendItem('Critical', AppColors.priorityCritical, '$criticalCount'),
                              const SizedBox(height: 6),
                              _buildLegendItem('High', AppColors.priorityHigh, '$highCount'),
                              const SizedBox(height: 6),
                              _buildLegendItem('Medium', AppColors.priorityMedium, '$medCount'),
                              const SizedBox(height: 6),
                              _buildLegendItem('Low', AppColors.priorityLow, '$lowCount'),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            );
          }

          return const SizedBox();
        },
      ),
    );
  }

  Widget _buildStatCard(BuildContext context, String title, String val, IconData icon, Color color) {
    final theme = Theme.of(context);
    return GlassCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Icon(icon, color: color, size: 24),
              Container(
                padding: const EdgeInsets.all(4),
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.15),
                  shape: BoxShape.circle,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(val, style: theme.textTheme.headlineMedium?.copyWith(fontWeight: FontWeight.bold)),
          const SizedBox(height: 4),
          Text(title, style: theme.textTheme.bodyMedium?.copyWith(fontSize: 12)),
        ],
      ),
    );
  }

  Widget _buildLegendItem(String label, Color color, String count) {
    return Row(
      children: [
        Container(width: 10, height: 10, decoration: BoxDecoration(color: color, shape: BoxShape.circle)),
        const SizedBox(width: 8),
        Expanded(child: Text(label, style: const TextStyle(fontSize: 13))),
        Text(count, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
      ],
    );
  }
}
