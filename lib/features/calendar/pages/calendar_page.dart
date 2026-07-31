import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:table_calendar/table_calendar.dart';
import 'package:intl/intl.dart';
import '../../reminder/bloc/reminder_bloc.dart';
import '../../reminder/bloc/reminder_state.dart';
import '../../../core/widgets/glass_card.dart';
import '../../../core/widgets/priority_badge.dart';

class CalendarPage extends StatefulWidget {
  const CalendarPage({super.key});

  @override
  State<CalendarPage> createState() => _CalendarPageState();
}

class _CalendarPageState extends State<CalendarPage> {
  CalendarFormat _calendarFormat = CalendarFormat.month;
  DateTime _focusedDay = DateTime.now();
  DateTime? _selectedDay;

  @override
  void initState() {
    super.initState();
    _selectedDay = _focusedDay;
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: Text('Calendar Schedule', style: theme.textTheme.headlineMedium),
      ),
      body: BlocBuilder<ReminderBloc, ReminderState>(
        builder: (context, state) {
          if (state is ReminderLoadingState) {
            return const Center(child: CircularProgressIndicator());
          }

          if (state is ReminderLoadedState) {
            final allItems = state.allItems;

            final selectedEvents = allItems.where((item) {
              if (_selectedDay == null) return false;
              return isSameDay(item.dateTime, _selectedDay);
            }).toList();

            return Column(
              children: [
                GlassCard(
                  margin: const EdgeInsets.all(12),
                  child: TableCalendar(
                    firstDay: DateTime.utc(2020, 1, 1),
                    lastDay: DateTime.utc(2030, 12, 31),
                    focusedDay: _focusedDay,
                    calendarFormat: _calendarFormat,
                    selectedDayPredicate: (day) => isSameDay(_selectedDay, day),
                    onDaySelected: (selectedDay, focusedDay) {
                      setState(() {
                        _selectedDay = selectedDay;
                        _focusedDay = focusedDay;
                      });
                    },
                    onFormatChanged: (format) {
                      setState(() => _calendarFormat = format);
                    },
                    onPageChanged: (focusedDay) {
                      _focusedDay = focusedDay;
                    },
                    eventLoader: (day) {
                      return allItems.where((item) => isSameDay(item.dateTime, day)).toList();
                    },
                    calendarStyle: CalendarStyle(
                      todayDecoration: BoxDecoration(
                        color: theme.colorScheme.secondary.withValues(alpha: 0.5),
                        shape: BoxShape.circle,
                      ),
                      selectedDecoration: BoxDecoration(
                        color: theme.colorScheme.primary,
                        shape: BoxShape.circle,
                      ),
                      markerDecoration: const BoxDecoration(
                        color: Colors.pinkAccent,
                        shape: BoxShape.circle,
                      ),
                    ),
                  ),
                ),

                // Selected Day List Header
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        _selectedDay != null
                            ? 'Events for ${DateFormat('EEE, MMM dd, yyyy').format(_selectedDay!)}'
                            : 'Select a day',
                        style: theme.textTheme.titleMedium,
                      ),
                      Text(
                        '${selectedEvents.length} items',
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                    ],
                  ),
                ),

                // Events List
                Expanded(
                  child: selectedEvents.isEmpty
                      ? const Center(
                          child: Text('No events scheduled for this day.'),
                        )
                      : ListView.builder(
                          padding: const EdgeInsets.symmetric(horizontal: 12),
                          itemCount: selectedEvents.length,
                          itemBuilder: (context, index) {
                            final event = selectedEvents[index];
                            return GlassCard(
                              margin: const EdgeInsets.symmetric(vertical: 4),
                              child: ListTile(
                                leading: Icon(
                                  event.isCompleted ? Icons.check_circle : Icons.event_note,
                                  color: event.isCompleted ? const Color(0xFF10B981) : theme.colorScheme.primary,
                                ),
                                title: Text(
                                  event.title,
                                  style: TextStyle(
                                    decoration: event.isCompleted ? TextDecoration.lineThrough : null,
                                  ),
                                ),
                                subtitle: Text(
                                  event.isFullDay
                                      ? 'Full Day Event'
                                      : DateFormat('hh:mm a').format(event.dateTime),
                                ),
                                trailing: PriorityBadge(priority: event.priority),
                              ),
                            );
                          },
                        ),
                ),
              ],
            );
          }

          return const SizedBox();
        },
      ),
    );
  }
}
