import 'package:flutter/material.dart';
import 'package:uuid/uuid.dart';
import 'package:intl/intl.dart';
import '../../../models/reminder_model.dart';
import '../../../models/category_model.dart';
import '../../../models/user_model.dart';
import '../../../core/constants/app_enums.dart';

class CreateEditReminderModal extends StatefulWidget {
  final ReminderModel? existingReminder;
  final UserModel? currentUser;
  final Function(ReminderModel) onSave;

  const CreateEditReminderModal({
    super.key,
    this.existingReminder,
    required this.currentUser,
    required this.onSave,
  });

  @override
  State<CreateEditReminderModal> createState() => _CreateEditReminderModalState();
}

class _CreateEditReminderModalState extends State<CreateEditReminderModal> {
  final _formKey = GlobalKey<FormState>();
  late String _title;
  late String _description;
  late PriorityLevel _priority;
  late ItemType _itemType;
  late bool _isFullDay;
  late DateTime _selectedDate;
  late TimeOfDay _selectedTime;
  late LeadTime _leadTime;
  late AlertSound _alertSound;
  late RepeatInterval _repeatInterval;
  late int _repeatNthDay;
  late String _categoryId;
  late TaskStatus _taskStatus;
  late double _completionPercentage;
  late String _sharedEmailInput;
  late List<String> _sharedWithUserIds;

  @override
  void initState() {
    super.initState();
    final r = widget.existingReminder;
    _title = r?.title ?? '';
    _description = r?.description ?? '';
    _priority = r?.priority ?? PriorityLevel.medium;
    _itemType = r?.itemType ?? ItemType.reminder;
    _isFullDay = r?.isFullDay ?? false;
    _selectedDate = r?.dateTime ?? DateTime.now().add(const Duration(hours: 2));
    _selectedTime = TimeOfDay.fromDateTime(_selectedDate);
    _leadTime = r?.leadTime ?? LeadTime.atTime;
    _alertSound = r?.alertSound ?? AlertSound.chime;
    _repeatInterval = r?.repeatInterval ?? RepeatInterval.none;
    _repeatNthDay = r?.repeatNthDay ?? 1;
    _categoryId = r?.categoryId ?? 'cat_personal';
    _taskStatus = r?.taskStatus ?? TaskStatus.notStarted;
    _completionPercentage = r?.completionPercentage ?? 0.0;
    _sharedEmailInput = '';
    _sharedWithUserIds = List.from(r?.sharedWithUserIds ?? []);
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime.now().subtract(const Duration(days: 365)),
      lastDate: DateTime.now().add(const Duration(days: 3650)),
    );
    if (picked != null) {
      setState(() => _selectedDate = picked);
    }
  }

  Future<void> _pickTime() async {
    final picked = await showTimePicker(
      context: context,
      initialTime: _selectedTime,
    );
    if (picked != null) {
      setState(() => _selectedTime = picked);
    }
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;
    _formKey.currentState!.save();

    final finalDateTime = DateTime(
      _selectedDate.year,
      _selectedDate.month,
      _selectedDate.day,
      _isFullDay ? 0 : _selectedTime.hour,
      _isFullDay ? 0 : _selectedTime.minute,
    );

    final now = DateTime.now();
    final item = ReminderModel(
      id: widget.existingReminder?.id ?? const Uuid().v4(),
      title: _title,
      description: _description,
      priority: _priority,
      itemType: _itemType,
      isFullDay: _isFullDay,
      dateTime: finalDateTime,
      dueDate: _itemType == ItemType.task ? finalDateTime : null,
      leadTime: _leadTime,
      alertSound: _alertSound,
      repeatInterval: _repeatInterval,
      repeatNthDay: _repeatNthDay,
      categoryId: _categoryId,
      ownerId: widget.currentUser?.uid ?? 'guest',
      sharedWithUserIds: _sharedWithUserIds,
      createdAt: widget.existingReminder?.createdAt ?? now,
      updatedAt: now,
      isCompleted: widget.existingReminder?.isCompleted ?? false,
      completedAt: widget.existingReminder?.completedAt,
      syncStatus: SyncStatusState.pendingSync,
      taskStatus: _taskStatus,
      completionPercentage: _completionPercentage,
    );

    widget.onSave(item);
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isGuest = widget.currentUser?.isAnonymous ?? true;

    return Container(
      padding: EdgeInsets.only(
        left: 20,
        right: 20,
        top: 20,
        bottom: MediaQuery.of(context).viewInsets.bottom + 20,
      ),
      decoration: BoxDecoration(
        color: theme.scaffoldBackgroundColor,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
      ),
      child: SingleChildScrollView(
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    widget.existingReminder == null
                        ? 'Create New Item'
                        : 'Edit Item',
                    style: theme.textTheme.headlineMedium?.copyWith(fontSize: 20),
                  ),
                  IconButton(
                    icon: const Icon(Icons.close),
                    onPressed: () => Navigator.of(context).pop(),
                  ),
                ],
              ),
              const Divider(),
              const SizedBox(height: 8),

              // Title
              TextFormField(
                initialValue: _title,
                decoration: const InputDecoration(
                  labelText: 'Title *',
                  hintText: 'Enter title...',
                  border: OutlineInputBorder(),
                ),
                validator: (val) =>
                    (val == null || val.trim().isEmpty) ? 'Title is required' : null,
                onSaved: (val) => _title = val!.trim(),
              ),
              const SizedBox(height: 12),

              // Type Selector
              DropdownButtonFormField<ItemType>(
                value: _itemType,
                decoration: const InputDecoration(
                  labelText: 'Item Type',
                  border: OutlineInputBorder(),
                ),
                items: ItemType.values.map((t) {
                  return DropdownMenuItem(
                    value: t,
                    child: Text(t.displayName),
                  );
                }).toList(),
                onChanged: (val) {
                  if (val != null) setState(() => _itemType = val);
                },
              ),
              const SizedBox(height: 12),

              // Description
              TextFormField(
                initialValue: _description,
                maxLines: 2,
                decoration: const InputDecoration(
                  labelText: 'Description',
                  hintText: 'Optional notes...',
                  border: OutlineInputBorder(),
                ),
                onSaved: (val) => _description = val?.trim() ?? '',
              ),
              const SizedBox(height: 12),

              // Priority & Category Row
              Row(
                children: [
                  Expanded(
                    child: DropdownButtonFormField<PriorityLevel>(
                      value: _priority,
                      decoration: const InputDecoration(
                        labelText: 'Priority',
                        border: OutlineInputBorder(),
                      ),
                      items: PriorityLevel.values.map((p) {
                        return DropdownMenuItem(
                          value: p,
                          child: Text(p.displayName),
                        );
                      }).toList(),
                      onChanged: (val) {
                        if (val != null) setState(() => _priority = val);
                      },
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: DropdownButtonFormField<String>(
                      value: _categoryId,
                      decoration: const InputDecoration(
                        labelText: 'Category',
                        border: OutlineInputBorder(),
                      ),
                      items: CategoryModel.defaultCategories.map((c) {
                        return DropdownMenuItem(
                          value: c.id,
                          child: Text(c.name),
                        );
                      }).toList(),
                      onChanged: (val) {
                        if (val != null) setState(() => _categoryId = val);
                      },
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),

              // Date & Time Picker
              Row(
                children: [
                  Expanded(
                    child: InkWell(
                      onTap: _pickDate,
                      child: InputDecorator(
                        decoration: const InputDecoration(
                          labelText: 'Date',
                          border: OutlineInputBorder(),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(DateFormat('MMM dd, yyyy').format(_selectedDate)),
                            const Icon(Icons.calendar_today, size: 18),
                          ],
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  if (!_isFullDay)
                    Expanded(
                      child: InkWell(
                        onTap: _pickTime,
                        child: InputDecorator(
                          decoration: const InputDecoration(
                            labelText: 'Time',
                            border: OutlineInputBorder(),
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(_selectedTime.format(context)),
                              const Icon(Icons.access_time, size: 18),
                            ],
                          ),
                        ),
                      ),
                    ),
                ],
              ),

              // Full Day Switch
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text('Full Day Event / Reminder'),
                value: _isFullDay,
                onChanged: (val) => setState(() => _isFullDay = val),
              ),

              // Lead Time / Alert sound
              Row(
                children: [
                  Expanded(
                    child: DropdownButtonFormField<LeadTime>(
                      value: _leadTime,
                      decoration: const InputDecoration(
                        labelText: 'Reminder Before',
                        border: OutlineInputBorder(),
                      ),
                      items: LeadTime.values.map((l) {
                        return DropdownMenuItem(
                          value: l,
                          child: Text(l.displayName),
                        );
                      }).toList(),
                      onChanged: (val) {
                        if (val != null) setState(() => _leadTime = val);
                      },
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: DropdownButtonFormField<AlertSound>(
                      value: _alertSound,
                      decoration: const InputDecoration(
                        labelText: 'Alert Sound',
                        border: OutlineInputBorder(),
                      ),
                      items: AlertSound.values.map((s) {
                        return DropdownMenuItem(
                          value: s,
                          child: Text(s.displayName),
                        );
                      }).toList(),
                      onChanged: (val) {
                        if (val != null) setState(() => _alertSound = val);
                      },
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),

              // Repeat Interval
              DropdownButtonFormField<RepeatInterval>(
                value: _repeatInterval,
                decoration: const InputDecoration(
                  labelText: 'Recurrence / Repeat',
                  border: OutlineInputBorder(),
                ),
                items: RepeatInterval.values.map((r) {
                  return DropdownMenuItem(
                    value: r,
                    child: Text(r.displayName),
                  );
                }).toList(),
                onChanged: (val) {
                  if (val != null) setState(() => _repeatInterval = val);
                },
              ),

              if (_repeatInterval == RepeatInterval.everyNthDay) ...[
                const SizedBox(height: 12),
                TextFormField(
                  initialValue: _repeatNthDay.toString(),
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(
                    labelText: 'Repeat Interval (Days)',
                    hintText: 'e.g. 3 for every 3rd day',
                    border: OutlineInputBorder(),
                  ),
                  onChanged: (val) {
                    final parsed = int.tryParse(val);
                    if (parsed != null && parsed > 0) {
                      _repeatNthDay = parsed;
                    }
                  },
                ),
              ],

              // Task specific settings
              if (_itemType == ItemType.task) ...[
                const SizedBox(height: 16),
                Text('Task Progress & Status', style: theme.textTheme.titleMedium),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Expanded(
                      child: DropdownButtonFormField<TaskStatus>(
                        value: _taskStatus,
                        decoration: const InputDecoration(
                          labelText: 'Task Status',
                          border: OutlineInputBorder(),
                        ),
                        items: TaskStatus.values.map((s) {
                          return DropdownMenuItem(
                            value: s,
                            child: Text(s.displayName),
                          );
                        }).toList(),
                        onChanged: (val) {
                          if (val != null) {
                            setState(() {
                              _taskStatus = val;
                              if (val == TaskStatus.completed) {
                                _completionPercentage = 100.0;
                              }
                            });
                          }
                        },
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Text('Completion %: ${_completionPercentage.toInt()}%'),
                Slider(
                  value: _completionPercentage,
                  min: 0,
                  max: 100,
                  divisions: 20,
                  label: '${_completionPercentage.toInt()}%',
                  onChanged: (val) {
                    setState(() {
                      _completionPercentage = val;
                      if (val == 100.0) {
                        _taskStatus = TaskStatus.completed;
                      } else if (val > 0) {
                        _taskStatus = TaskStatus.inProgress;
                      }
                    });
                  },
                ),
              ],

              // Multi-user sharing section
              const SizedBox(height: 16),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: isGuest
                      ? Colors.orange.withValues(alpha: 0.1)
                      : theme.colorScheme.primary.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: isGuest
                        ? Colors.orange.withValues(alpha: 0.4)
                        : theme.colorScheme.primary.withValues(alpha: 0.3),
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(
                          Icons.people_outline,
                          size: 18,
                          color: isGuest ? Colors.orange : theme.colorScheme.primary,
                        ),
                        const SizedBox(width: 8),
                        Text(
                          'Multi-User Sharing',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            color: isGuest ? Colors.orange : theme.colorScheme.primary,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    if (isGuest)
                      const Text(
                        'Sharing is disabled in Guest mode. Sign in with Google, Email, or Apple to collaborate with family/teams.',
                        style: TextStyle(fontSize: 12, color: Colors.orange),
                      )
                    else ...[
                      const Text(
                        'Share this reminder/task with other users by entering their email:',
                        style: TextStyle(fontSize: 12),
                      ),
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          Expanded(
                            child: TextFormField(
                              decoration: const InputDecoration(
                                hintText: 'colleague@example.com',
                                isDense: true,
                                border: OutlineInputBorder(),
                              ),
                              onChanged: (val) => _sharedEmailInput = val.trim(),
                            ),
                          ),
                          const SizedBox(width: 8),
                          ElevatedButton(
                            onPressed: () {
                              if (_sharedEmailInput.isNotEmpty &&
                                  !_sharedWithUserIds.contains(_sharedEmailInput)) {
                                setState(() {
                                  _sharedWithUserIds.add(_sharedEmailInput);
                                });
                              }
                            },
                            child: const Text('Add'),
                          ),
                        ],
                      ),
                      if (_sharedWithUserIds.isNotEmpty) ...[
                        const SizedBox(height: 8),
                        Wrap(
                          spacing: 6,
                          children: _sharedWithUserIds.map((email) {
                            return Chip(
                              label: Text(email, style: const TextStyle(fontSize: 11)),
                              onDeleted: () {
                                setState(() {
                                  _sharedWithUserIds.remove(email);
                                });
                              },
                            );
                          }).toList(),
                        ),
                      ],
                    ],
                  ],
                ),
              ),

              const SizedBox(height: 20),
              // Action Buttons
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () => Navigator.of(context).pop(),
                      child: const Text('Cancel'),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: theme.colorScheme.primary,
                        foregroundColor: Colors.white,
                      ),
                      onPressed: _submit,
                      child: const Text('Save Item'),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
