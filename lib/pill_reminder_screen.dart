import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:healyourlife/models/pill_reminder_model.dart';
import 'package:healyourlife/services/notification_service.dart';
import 'package:uuid/uuid.dart';

class PillReminderScreen extends StatefulWidget {
  const PillReminderScreen({super.key});

  @override
  State<PillReminderScreen> createState() => _PillReminderScreenState();
}

class _PillReminderScreenState extends State<PillReminderScreen> {
  List<PillReminder> _reminders = [];
  final String _prefsKey = 'pillReminders';
  final Uuid _uuid = const Uuid();
  final NotificationService _notificationService = NotificationService();

  @override
  void initState() {
    super.initState();
    _loadReminders().then((_) {
      _scheduleOrCancelNotifications();
    });
  }

  Future<void> _loadReminders() async {
    final prefs = await SharedPreferences.getInstance();
    final String? remindersString = prefs.getString(_prefsKey);
    if (remindersString != null) {
      final List<dynamic> remindersJson = jsonDecode(remindersString);
      setState(() {
        _reminders = remindersJson
            .map((json) => PillReminder.fromMap(json as Map<String, dynamic>))
            .toList();
      });
    }
  }

  Future<void> _saveReminders() async {
    final prefs = await SharedPreferences.getInstance();
    final List<Map<String, dynamic>> remindersJson =
        _reminders.map((reminder) => reminder.toMap()).toList();
    await prefs.setString(_prefsKey, jsonEncode(remindersJson));
    await _scheduleOrCancelNotifications(); // Schedule/cancel after saving
  }

  Future<void> _scheduleOrCancelNotifications() async {

    bool hasMorningPills = _reminders.any((r) => r.isMorning);
    bool hasAfternoonPills = _reminders.any((r) => r.isAfternoon);
    bool hasNightPills = _reminders.any((r) => r.isNight);

    if (hasMorningPills) {
      await _notificationService.scheduleDailyMorningReminder(
        "Pill Reminder",
        "Time for your morning medication!",
      );
    } else {
      await _notificationService.cancelMorningReminder();
    }

    if (hasAfternoonPills) {
      await _notificationService.scheduleDailyAfternoonReminder(
        "Pill Reminder",
        "Time for your afternoon medication!",
      );
    } else {
      await _notificationService.cancelAfternoonReminder();
    }

    if (hasNightPills) {
      await _notificationService.scheduleDailyNightReminder(
        "Pill Reminder",
        "Time for your night medication!",
      );
    } else {
      await _notificationService.cancelNightReminder();
    }
    print("DEBUG: Pill notifications updated based on current reminders.");
  }

  String _formatTimes(PillReminder reminder) {
    List<String> times = [];
    if (reminder.isMorning) times.add("Morning");
    if (reminder.isAfternoon) times.add("Afternoon");
    if (reminder.isNight) times.add("Night");
    if (times.isEmpty) return "No specific time";
    return times.join(', ');
  }

  Future<void> _deleteReminderWithConfirmation(int index) async {
    final bool? confirmed = await showDialog<bool>(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('Confirm Deletion'),
          content: Text(
              'Are you sure you want to delete the reminder for "${_reminders[index].medicineName}"?'),
          actions: <Widget>[
            TextButton(
              child: const Text('Cancel'),
              onPressed: () => Navigator.of(context).pop(false),
            ),
            TextButton(
              child: const Text('Delete'),
              onPressed: () => Navigator.of(context).pop(true),
            ),
          ],
        );
      },
    );

    if (confirmed == true) {
      setState(() {
        _reminders.removeAt(index);
      });
      await _saveReminders();
    }
  }

  Future<void> _showAddOrEditReminderDialog(
      {PillReminder? reminderToEdit, int? reminderIndex}) async {
    final formKey = GlobalKey<FormState>();
    String medicineName = reminderToEdit?.medicineName ?? '';
    int consumptionCount = reminderToEdit?.consumptionCount ?? 1;
    bool isMorning = reminderToEdit?.isMorning ?? false;
    bool isAfternoon = reminderToEdit?.isAfternoon ?? false;
    bool isNight = reminderToEdit?.isNight ?? false;

    final TextEditingController nameController =
        TextEditingController(text: medicineName);
    final TextEditingController countController =
        TextEditingController(text: consumptionCount.toString());

    await showDialog(
      context: context,
      builder: (context) {
        return StatefulBuilder(
            builder: (BuildContext context, StateSetter setDialogState) {
          return AlertDialog(
            title: Text(reminderToEdit == null ? 'Add Reminder' : 'Edit Reminder'),
            content: SingleChildScrollView(
              child: Form(
                key: formKey,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: <Widget>[
                    TextFormField(
                      controller: nameController,
                      decoration: const InputDecoration(labelText: 'Medicine Name'),
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'Please enter medicine name';
                        }
                        return null;
                      },
                    ),
                    TextFormField(
                      controller: countController,
                      decoration: const InputDecoration(
                          labelText: 'Consumption Count per Dose'),
                      keyboardType: TextInputType.number,
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'Please enter count';
                        }
                        if (int.tryParse(value) == null ||
                            int.parse(value) <= 0) {
                          return 'Please enter a valid positive number';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 16),
                    Text("Take at:",
                        style: Theme.of(context).textTheme.titleSmall),
                    CheckboxListTile(
                      title: const Text('Morning'),
                      value: isMorning,
                      onChanged: (bool? value) {
                        setDialogState(() {
                          isMorning = value ?? false;
                        });
                      },
                      controlAffinity: ListTileControlAffinity.leading,
                    ),
                    CheckboxListTile(
                      title: const Text('Afternoon'),
                      value: isAfternoon,
                      onChanged: (bool? value) {
                        setDialogState(() {
                          isAfternoon = value ?? false;
                        });
                      },
                      controlAffinity: ListTileControlAffinity.leading,
                    ),
                    CheckboxListTile(
                      title: const Text('Night'),
                      value: isNight,
                      onChanged: (bool? value) {
                        setDialogState(() {
                          isNight = value ?? false;
                        });
                      },
                      controlAffinity: ListTileControlAffinity.leading,
                    ),
                  ],
                ),
              ),
            ),
            actions: <Widget>[
              TextButton(
                child: const Text('Cancel'),
                onPressed: () => Navigator.of(context).pop(),
              ),
              TextButton(
                child: const Text('Save'),
                onPressed: () async {
                  if (formKey.currentState!.validate()) {
                    final newReminder = PillReminder(
                      id: reminderToEdit?.id ?? _uuid.v4(),
                      medicineName: nameController.text,
                      consumptionCount: int.parse(countController.text),
                      isMorning: isMorning,
                      isAfternoon: isAfternoon,
                      isNight: isNight,
                    );

                    setState(() {
                      if (reminderToEdit != null && reminderIndex != null) {
                        _reminders[reminderIndex] = newReminder;
                      } else {
                        _reminders.add(newReminder);
                      }
                    });
                    await _saveReminders();
                    Navigator.of(context).pop();
                  }
                },
              ),
            ],
          );
        });
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFE0F2F1),
      appBar: AppBar(
        title: const Text('Pill Reminders'),
          backgroundColor: Colors.teal
      ),
      body: _reminders.isEmpty
          ? const Center(
              child: Text(
                'No reminders set yet. Tap + to add one!',
                style: TextStyle(fontSize: 16, color: Colors.grey),
              ),
            )
          : ListView.builder(
              itemCount: _reminders.length,
              itemBuilder: (context, index) {
                final reminder = _reminders[index];
                return Card(
                  margin:
                      const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  child: ListTile(
                    title: Text(reminder.medicineName,
                        style: const TextStyle(fontWeight: FontWeight.bold)),
                    subtitle: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Count: ${reminder.consumptionCount}'),
                        Text('Times: ${_formatTimes(reminder)}'),
                      ],
                    ),
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: <Widget>[
                        IconButton(
                          icon: const Icon(Icons.edit, color: Colors.blue),
                          onPressed: () => _showAddOrEditReminderDialog(
                              reminderToEdit: reminder, reminderIndex: index),
                        ),
                        IconButton(
                          icon: const Icon(Icons.delete, color: Colors.red),
                          onPressed: () =>
                              _deleteReminderWithConfirmation(index),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showAddOrEditReminderDialog(),
        tooltip: 'Add Reminder',
          backgroundColor: Colors.teal,
        child: const Icon(Icons.add)
      ),
    );
  }
}
