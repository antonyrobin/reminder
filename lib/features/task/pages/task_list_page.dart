import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import '../../reminder/bloc/reminder_bloc.dart';
import '../../reminder/bloc/reminder_event.dart';
import '../../reminder/bloc/reminder_state.dart';
import '../../auth/bloc/auth_bloc.dart';
import '../../auth/bloc/auth_state.dart';
import '../../reminder/widgets/create_edit_reminder_modal.dart';
import '../../../core/widgets/glass_card.dart';
import '../../../core/widgets/priority_badge.dart';
import '../../../core/widgets/progress_bar.dart';
import '../../../core/constants/app_enums.dart';

class TaskListPage extends StatefulWidget {
  const TaskListPage({super.key});

  @override
  State<TaskListPage> createState() => _TaskListPageState();
}

class _TaskListPageState extends State<TaskListPage> {
  bool _isBoardView = false;
  TaskStatus? _selectedStatusFilter;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: Text('Task Manager & Tracking', style: theme.textTheme.headlineMedium),
        actions: [
          IconButton(
            icon: Icon(_isBoardView ? Icons.view_list_rounded : Icons.view_kanban_rounded),
            tooltip: _isBoardView ? 'Switch to List View' : 'Switch to Kanban Board',
            onPressed: () {
              setState(() => _isBoardView = !_isBoardView);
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
            final tasks = state.allItems.where((i) => i.itemType == ItemType.task).toList();

            if (tasks.isEmpty) {
              return Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.task_alt_outlined,
                      size: 64,
                      color: theme.colorScheme.onSurface.withValues(alpha: 0.3),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      'No tasks created yet',
                      style: theme.textTheme.titleLarge,
                    ),
                    const SizedBox(height: 6),
                    const Text('Create tasks with due dates, status, & completion %!'),
                  ],
                ),
              );
            }

            if (_isBoardView) {
              return _buildKanbanBoard(context, tasks, theme);
            }

            return _buildListView(context, tasks, theme);
          }

          return const SizedBox();
        },
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          final authState = context.read<AuthBloc>().state;
          final currentUser = authState is Authenticated ? authState.user : null;
          showModalBottomSheet(
            context: context,
            isScrollControlled: true,
            backgroundColor: Colors.transparent,
            builder: (_) => CreateEditReminderModal(
              currentUser: currentUser,
              onSave: (task) {
                context.read<ReminderBloc>().add(AddReminderEvent(
                      task.copyWith(itemType: ItemType.task),
                    ));
              },
            ),
          );
        },
        backgroundColor: theme.colorScheme.secondary,
        foregroundColor: Colors.black,
        icon: const Icon(Icons.add_task_rounded),
        label: const Text('New Task'),
      ),
    );
  }

  Widget _buildListView(BuildContext context, List tasks, ThemeData theme) {
    var filtered = tasks;
    if (_selectedStatusFilter != null) {
      filtered = tasks.where((t) => t.taskStatus == _selectedStatusFilter).toList();
    }

    return Column(
      children: [
        // Status Filter Chips Bar
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          child: Row(
            children: [
              FilterChip(
                selected: _selectedStatusFilter == null,
                label: const Text('All Statuses'),
                onSelected: (_) => setState(() => _selectedStatusFilter = null),
              ),
              const SizedBox(width: 8),
              ...TaskStatus.values.map((status) {
                final selected = _selectedStatusFilter == status;
                return Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: FilterChip(
                    selected: selected,
                    label: Text(status.displayName),
                    onSelected: (_) {
                      setState(() {
                        _selectedStatusFilter = selected ? null : status;
                      });
                    },
                  ),
                );
              }),
            ],
          ),
        ),

        Expanded(
          child: ListView.builder(
            padding: const EdgeInsets.all(12),
            itemCount: filtered.length,
            itemBuilder: (context, index) {
              final task = filtered[index];
              return GlassCard(
                margin: const EdgeInsets.symmetric(vertical: 6),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Text(
                            task.title,
                            style: theme.textTheme.titleLarge?.copyWith(fontSize: 17),
                          ),
                        ),
                        PriorityBadge(priority: task.priority),
                      ],
                    ),
                    if (task.description.isNotEmpty) ...[
                      const SizedBox(height: 6),
                      Text(task.description, style: theme.textTheme.bodyMedium),
                    ],
                    const SizedBox(height: 12),
                    CustomProgressBar(
                      percentage: task.completionPercentage,
                      color: task.isCompleted ? const Color(0xFF10B981) : theme.colorScheme.primary,
                    ),
                    const SizedBox(height: 10),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Row(
                          children: [
                            const Icon(Icons.event, size: 14, color: Colors.grey),
                            const SizedBox(width: 4),
                            Text(
                              task.dueDate != null
                                  ? 'Due: ${DateFormat('MMM dd, yyyy').format(task.dueDate!)}'
                                  : 'No due date',
                              style: const TextStyle(fontSize: 12, color: Colors.grey),
                            ),
                          ],
                        ),
                        Row(
                          children: [
                            Text(
                              'Progress: ',
                              style: const TextStyle(fontSize: 12),
                            ),
                            SizedBox(
                              width: 80,
                              child: Slider(
                                value: task.completionPercentage,
                                min: 0,
                                max: 100,
                                divisions: 20,
                                onChanged: (val) {
                                  context.read<ReminderBloc>().add(
                                        UpdateTaskProgressEvent(task.id, val),
                                      );
                                },
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ],
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _buildKanbanBoard(BuildContext context, List tasks, ThemeData theme) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.all(12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: TaskStatus.values.map((status) {
          final columnTasks = tasks.where((t) => t.taskStatus == status).toList();
          return Container(
            width: 280,
            margin: const EdgeInsets.only(right: 12),
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: theme.cardTheme.color,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: theme.colorScheme.outline.withValues(alpha: 0.3)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      status.displayName,
                      style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
                    ),
                    Chip(
                      label: Text('${columnTasks.length}', style: const TextStyle(fontSize: 11)),
                      padding: EdgeInsets.zero,
                    ),
                  ],
                ),
                const Divider(),
                if (columnTasks.isEmpty)
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: 24),
                    child: Center(
                      child: Text('No tasks here', style: TextStyle(color: Colors.grey)),
                    ),
                  )
                else
                  Column(
                    children: columnTasks.map((task) {
                      return GlassCard(
                        margin: const EdgeInsets.symmetric(vertical: 4),
                        padding: const EdgeInsets.all(12),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              task.title,
                              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                            ),
                            const SizedBox(height: 6),
                            CustomProgressBar(
                              percentage: task.completionPercentage,
                              showLabel: false,
                              height: 5,
                            ),
                          ],
                        ),
                      );
                    }).toList(),
                  ),
              ],
            ),
          );
        }).toList(),
      ),
    );
  }
}
