import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import '../bloc/reminder_bloc.dart';
import '../bloc/reminder_event.dart';
import '../bloc/reminder_state.dart';
import '../../auth/bloc/auth_bloc.dart';
import '../../auth/bloc/auth_state.dart';
import '../widgets/create_edit_reminder_modal.dart';
import '../../../core/widgets/glass_card.dart';
import '../../../core/widgets/priority_badge.dart';
import '../../../core/widgets/sync_indicator.dart';
import '../../../core/constants/app_enums.dart';

class ReminderListPage extends StatefulWidget {
  const ReminderListPage({super.key});

  @override
  State<ReminderListPage> createState() => _ReminderListPageState();
}

class _ReminderListPageState extends State<ReminderListPage>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 4, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  void _openCreateModal(BuildContext context) {
    final authState = context.read<AuthBloc>().state;
    final currentUser = authState is Authenticated ? authState.user : null;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => CreateEditReminderModal(
        currentUser: currentUser,
        onSave: (reminder) {
          context.read<ReminderBloc>().add(AddReminderEvent(reminder));
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: Text(
          'Reminders & Schedule',
          style: theme.textTheme.headlineMedium,
        ),
        actions: [
          BlocBuilder<ReminderBloc, ReminderState>(
            builder: (context, state) {
              if (state is ReminderLoadedState) {
                return Padding(
                  padding: const EdgeInsets.only(right: 12),
                  child: SyncIndicator(
                    syncStatus: state.syncStatus,
                    isOnline: state.isOnline,
                    onSyncTap: () {
                      context.read<ReminderBloc>().add(TriggerSyncEvent());
                    },
                  ),
                );
              }
              return const SizedBox();
            },
          ),
        ],
        bottom: TabBar(
          controller: _tabController,
          indicatorColor: theme.colorScheme.primary,
          labelColor: theme.colorScheme.primary,
          unselectedLabelColor: theme.colorScheme.onSurface.withValues(alpha: 0.6),
          tabs: const [
            Tab(text: 'All'),
            Tab(text: 'Today'),
            Tab(text: 'Upcoming'),
            Tab(text: 'Completed'),
          ],
        ),
      ),
      body: Column(
        children: [
          // Search & Quick Filter Bar
          Padding(
            padding: const EdgeInsets.all(12),
            child: TextField(
              controller: _searchController,
              decoration: InputDecoration(
                hintText: 'Search reminders by title or description...',
                prefixIcon: const Icon(Icons.search),
                suffixIcon: _searchController.text.isNotEmpty
                    ? IconButton(
                        icon: const Icon(Icons.clear),
                        onPressed: () {
                          _searchController.clear();
                          setState(() {});
                        },
                      )
                    : null,
                filled: true,
                contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(16),
                  borderSide: BorderSide.none,
                ),
              ),
              onChanged: (_) => setState(() {}),
            ),
          ),

          // Main Reminders List
          Expanded(
            child: BlocBuilder<ReminderBloc, ReminderState>(
              builder: (context, state) {
                if (state is ReminderLoadingState) {
                  return const Center(child: CircularProgressIndicator());
                }

                if (state is ReminderLoadedState) {
                  final now = DateTime.now();
                  final searchQ = _searchController.text.toLowerCase();

                  var list = state.allItems.where((i) {
                    if (searchQ.isNotEmpty) {
                      final matchT = i.title.toLowerCase().contains(searchQ);
                      final matchD = i.description.toLowerCase().contains(searchQ);
                      if (!matchT && !matchD) return false;
                    }
                    return true;
                  }).toList();

                  // Filter by tab
                  if (_tabController.index == 1) {
                    // Today
                    list = list.where((i) {
                      return i.dateTime.year == now.year &&
                          i.dateTime.month == now.month &&
                          i.dateTime.day == now.day;
                    }).toList();
                  } else if (_tabController.index == 2) {
                    // Upcoming
                    list = list.where((i) => !i.isCompleted && i.dateTime.isAfter(now)).toList();
                  } else if (_tabController.index == 3) {
                    // Completed
                    list = list.where((i) => i.isCompleted).toList();
                  }

                  if (list.isEmpty) {
                    return Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.notifications_paused_outlined,
                            size: 64,
                            color: theme.colorScheme.onSurface.withValues(alpha: 0.3),
                          ),
                          const SizedBox(height: 12),
                          Text(
                            'No reminders found',
                            style: theme.textTheme.titleLarge?.copyWith(
                              color: theme.colorScheme.onSurface.withValues(alpha: 0.6),
                            ),
                          ),
                          const SizedBox(height: 6),
                          const Text(
                            'Tap the + button below to create a new reminder.',
                            style: TextStyle(fontSize: 13),
                          ),
                        ],
                      ),
                    );
                  }

                  return ListView.builder(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    itemCount: list.length,
                    itemBuilder: (context, index) {
                      final item = list[index];
                      final authState = context.read<AuthBloc>().state;
                      final currentUser = authState is Authenticated ? authState.user : null;

                      return Dismissible(
                        key: Key(item.id),
                        background: Container(
                          alignment: Alignment.centerLeft,
                          padding: const EdgeInsets.only(left: 20),
                          color: Colors.green,
                          child: const Icon(Icons.check_circle_outline, color: Colors.white),
                        ),
                        secondaryBackground: Container(
                          alignment: Alignment.centerRight,
                          padding: const EdgeInsets.only(right: 20),
                          color: Colors.red,
                          child: const Icon(Icons.delete_outline, color: Colors.white),
                        ),
                        onDismissed: (dir) {
                          if (dir == DismissDirection.startToEnd) {
                            context.read<ReminderBloc>().add(ToggleReminderCompletionEvent(item.id));
                          } else {
                            context.read<ReminderBloc>().add(DeleteReminderEvent(item.id));
                          }
                        },
                        child: GlassCard(
                          margin: const EdgeInsets.symmetric(vertical: 6),
                          onTap: () {
                            showModalBottomSheet(
                              context: context,
                              isScrollControlled: true,
                              backgroundColor: Colors.transparent,
                              builder: (_) => CreateEditReminderModal(
                                existingReminder: item,
                                currentUser: currentUser,
                                onSave: (updated) {
                                  context.read<ReminderBloc>().add(UpdateReminderEvent(updated));
                                },
                              ),
                            );
                          },
                          child: Row(
                            children: [
                              Checkbox(
                                value: item.isCompleted,
                                activeColor: theme.colorScheme.primary,
                                onChanged: (_) {
                                  context.read<ReminderBloc>().add(ToggleReminderCompletionEvent(item.id));
                                },
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      item.title,
                                      style: theme.textTheme.titleLarge?.copyWith(
                                        fontSize: 16,
                                        decoration: item.isCompleted ? TextDecoration.lineThrough : null,
                                        color: item.isCompleted
                                            ? theme.colorScheme.onSurface.withValues(alpha: 0.5)
                                            : null,
                                      ),
                                    ),
                                    if (item.description.isNotEmpty) ...[
                                      const SizedBox(height: 4),
                                      Text(
                                        item.description,
                                        maxLines: 2,
                                        overflow: TextOverflow.ellipsis,
                                        style: theme.textTheme.bodyMedium,
                                      ),
                                    ],
                                    const SizedBox(height: 8),
                                    Wrap(
                                      spacing: 8,
                                      runSpacing: 4,
                                      crossAxisAlignment: WrapCrossAlignment.center,
                                      children: [
                                        PriorityBadge(priority: item.priority),
                                        Row(
                                          mainAxisSize: MainAxisSize.min,
                                          children: [
                                            const Icon(Icons.access_time, size: 13, color: Colors.grey),
                                            const SizedBox(width: 4),
                                            Text(
                                              item.isFullDay
                                                  ? DateFormat('MMM dd (Full Day)').format(item.dateTime)
                                                  : DateFormat('MMM dd, hh:mm a').format(item.dateTime),
                                              style: const TextStyle(fontSize: 11, color: Colors.grey),
                                            ),
                                          ],
                                        ),
                                        if (item.repeatInterval != RepeatInterval.none)
                                          Row(
                                            mainAxisSize: MainAxisSize.min,
                                            children: [
                                              const Icon(Icons.repeat, size: 13, color: Colors.cyan),
                                              const SizedBox(width: 2),
                                              Text(
                                                item.repeatInterval.displayName,
                                                style: const TextStyle(fontSize: 11, color: Colors.cyan),
                                              ),
                                            ],
                                          ),
                                        if (item.sharedWithUserIds.isNotEmpty)
                                          Row(
                                            mainAxisSize: MainAxisSize.min,
                                            children: [
                                              const Icon(Icons.share, size: 13, color: Colors.purpleAccent),
                                              const SizedBox(width: 2),
                                              Text(
                                                '${item.sharedWithUserIds.length} shared',
                                                style: const TextStyle(fontSize: 11, color: Colors.purpleAccent),
                                              ),
                                            ],
                                          ),
                                      ],
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  );
                }

                return const SizedBox();
              },
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _openCreateModal(context),
        backgroundColor: theme.colorScheme.primary,
        foregroundColor: Colors.white,
        icon: const Icon(Icons.add_alarm_rounded),
        label: const Text('New Reminder'),
      ),
    );
  }
}
