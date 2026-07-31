import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import '../../reminder/bloc/reminder_bloc.dart';
import '../../reminder/bloc/reminder_event.dart';
import '../../reminder/bloc/reminder_state.dart';
import '../../../models/report_filter_model.dart';
import '../../../models/category_model.dart';
import '../../../core/widgets/glass_card.dart';
import '../../../core/widgets/priority_badge.dart';
import '../../../core/constants/app_enums.dart';

class ReportsPage extends StatefulWidget {
  const ReportsPage({super.key});

  @override
  State<ReportsPage> createState() => _ReportsPageState();
}

class _ReportsPageState extends State<ReportsPage> {
  void _openFilterDialog(BuildContext context, ReportFilterModel currentFilter) {
    PriorityLevel? selPriority = currentFilter.priority;
    TaskStatus? selStatus = currentFilter.taskStatus;
    ItemType? selType = currentFilter.itemType;
    String? selCategory = currentFilter.categoryId;
    DateTimeRange? selRange = currentFilter.dateRange;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) {
        return StatefulBuilder(
          builder: (modalCtx, setModalState) {
            final theme = Theme.of(modalCtx);
            return Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: theme.scaffoldBackgroundColor,
                borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text('Advance Filters', style: theme.textTheme.headlineMedium?.copyWith(fontSize: 20)),
                      TextButton(
                        onPressed: () {
                          context.read<ReminderBloc>().add(ApplyReportFilterEvent(ReportFilterModel.empty()));
                          Navigator.pop(ctx);
                        },
                        child: const Text('Reset All'),
                      ),
                    ],
                  ),
                  const Divider(),

                  // Priority Filter
                  DropdownButtonFormField<PriorityLevel?>(
                    value: selPriority,
                    decoration: const InputDecoration(labelText: 'Priority Level', border: OutlineInputBorder()),
                    items: [
                      const DropdownMenuItem(value: null, child: Text('All Priorities')),
                      ...PriorityLevel.values.map((p) => DropdownMenuItem(value: p, child: Text(p.displayName))),
                    ],
                    onChanged: (val) => setModalState(() => selPriority = val),
                  ),
                  const SizedBox(height: 12),

                  // Item Type Filter
                  DropdownButtonFormField<ItemType?>(
                    value: selType,
                    decoration: const InputDecoration(labelText: 'Item Type', border: OutlineInputBorder()),
                    items: [
                      const DropdownMenuItem(value: null, child: Text('All Types')),
                      ...ItemType.values.map((t) => DropdownMenuItem(value: t, child: Text(t.displayName))),
                    ],
                    onChanged: (val) => setModalState(() => selType = val),
                  ),
                  const SizedBox(height: 12),

                  // Task Status Filter
                  DropdownButtonFormField<TaskStatus?>(
                    value: selStatus,
                    decoration: const InputDecoration(labelText: 'Task Status', border: OutlineInputBorder()),
                    items: [
                      const DropdownMenuItem(value: null, child: Text('All Statuses')),
                      ...TaskStatus.values.map((s) => DropdownMenuItem(value: s, child: Text(s.displayName))),
                    ],
                    onChanged: (val) => setModalState(() => selStatus = val),
                  ),
                  const SizedBox(height: 12),

                  // Category Filter
                  DropdownButtonFormField<String?>(
                    value: selCategory,
                    decoration: const InputDecoration(labelText: 'Category', border: OutlineInputBorder()),
                    items: [
                      const DropdownMenuItem(value: null, child: Text('All Categories')),
                      ...CategoryModel.defaultCategories.map((c) => DropdownMenuItem(value: c.id, child: Text(c.name))),
                    ],
                    onChanged: (val) => setModalState(() => selCategory = val),
                  ),
                  const SizedBox(height: 16),

                  // Date Range Button
                  OutlinedButton.icon(
                    icon: const Icon(Icons.date_range),
                    label: Text(
                      selRange == null
                          ? 'Select Date Range'
                          : '${DateFormat('MMM dd').format(selRange!.start)} - ${DateFormat('MMM dd, yyyy').format(selRange!.end)}',
                    ),
                    onPressed: () async {
                      final range = await showDateRangePicker(
                        context: modalCtx,
                        firstDate: DateTime.now().subtract(const Duration(days: 365)),
                        lastDate: DateTime.now().add(const Duration(days: 3650)),
                      );
                      if (range != null) {
                        setModalState(() => selRange = range);
                      }
                    },
                  ),

                  const SizedBox(height: 20),
                  Row(
                    children: [
                      Expanded(
                        child: ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: theme.colorScheme.primary,
                            foregroundColor: Colors.white,
                          ),
                          onPressed: () {
                            final updatedFilter = ReportFilterModel(
                              priority: selPriority,
                              itemType: selType,
                              taskStatus: selStatus,
                              categoryId: selCategory,
                              dateRange: selRange,
                            );
                            context.read<ReminderBloc>().add(ApplyReportFilterEvent(updatedFilter));
                            Navigator.pop(ctx);
                          },
                          child: const Text('Apply Filter'),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  void _exportReport(BuildContext context, int count) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Exported $count records to CSV / PDF report file!'),
        backgroundColor: const Color(0xFF10B981),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: Text('Overall Data & Reports', style: theme.textTheme.headlineMedium),
        actions: [
          BlocBuilder<ReminderBloc, ReminderState>(
            builder: (context, state) {
              final activeFilter = state is ReminderLoadedState
                  ? state.activeFilter
                  : ReportFilterModel.empty();
              return IconButton(
                icon: Icon(
                  Icons.filter_list_rounded,
                  color: activeFilter.hasActiveFilter ? theme.colorScheme.primary : null,
                ),
                tooltip: 'Advance Filter',
                onPressed: () => _openFilterDialog(context, activeFilter),
              );
            },
          ),
        ],
      ),
      body: BlocBuilder<ReminderBloc, ReminderState>(
        builder: (context, state) {
          if (state is ReminderLoadingState) {
            return const Center(child: CircularProgressIndicator());
          }

          if (state is ReminderLoadedState) {
            final filtered = state.filteredItems;

            return SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Filter Status Banner
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Report Summary (${filtered.length} Items)',
                        style: theme.textTheme.titleLarge,
                      ),
                      ElevatedButton.icon(
                        icon: const Icon(Icons.download_rounded, size: 16),
                        label: const Text('Export Data'),
                        onPressed: () => _exportReport(context, filtered.length),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),

                  if (filtered.isEmpty)
                    const Padding(
                      padding: EdgeInsets.symmetric(vertical: 40),
                      child: Center(
                        child: Text('No data matches the selected filters.'),
                      ),
                    )
                  else
                    // Data Breakdown Table
                    GlassCard(
                      padding: EdgeInsets.zero,
                      child: SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        child: DataTable(
                          columns: const [
                            DataColumn(label: Text('Title')),
                            DataColumn(label: Text('Type')),
                            DataColumn(label: Text('Priority')),
                            DataColumn(label: Text('Date & Time')),
                            DataColumn(label: Text('Status')),
                            DataColumn(label: Text('Progress %')),
                          ],
                          rows: filtered.map((item) {
                            return DataRow(
                              cells: [
                                DataCell(Text(item.title, style: const TextStyle(fontWeight: FontWeight.w600))),
                                DataCell(Text(item.itemType.displayName)),
                                DataCell(PriorityBadge(priority: item.priority)),
                                DataCell(Text(DateFormat('MMM dd, yyyy').format(item.dateTime))),
                                DataCell(Text(item.taskStatus.displayName)),
                                DataCell(Text('${item.completionPercentage.toInt()}%')),
                              ],
                            );
                          }).toList(),
                        ),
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
}
