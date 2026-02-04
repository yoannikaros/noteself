import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

class HabitChecklist extends StatefulWidget {
  final Map<String, bool> habits;
  final Function(Map<String, bool>) onHabitsChanged;
  final List<String>? defaultHabits;

  const HabitChecklist({
    super.key,
    required this.habits,
    required this.onHabitsChanged,
    this.defaultHabits,
  });

  @override
  State<HabitChecklist> createState() => _HabitChecklistState();
}

class _HabitChecklistState extends State<HabitChecklist> {
  late Map<String, bool> _habits;

  @override
  void initState() {
    super.initState();
    _habits = Map.from(widget.habits);

    // Initialize with default habits if empty
    if (_habits.isEmpty) {
      final habitsToUse =
          widget.defaultHabits ??
          [
            'Exercise',
            'Meditation',
            'Reading',
            'Healthy Eating',
            'Water Intake',
            'Sleep Well',
          ];

      for (final habit in habitsToUse) {
        _habits[habit] = false;
      }
    }
  }

  void _toggleHabit(String habit, bool? value) {
    setState(() {
      _habits[habit] = value ?? false;
    });
    widget.onHabitsChanged(_habits);
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Daily Habits', style: Theme.of(context).textTheme.titleLarge),
        const SizedBox(height: AppTheme.spacingM),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(AppTheme.spacingS),
            child: Column(
              children: _habits.entries.map((entry) {
                return CheckboxListTile(
                  title: Text(
                    entry.key,
                    style: Theme.of(context).textTheme.bodyLarge,
                  ),
                  value: entry.value,
                  onChanged: (value) => _toggleHabit(entry.key, value),
                  activeColor: AppTheme.primaryColor,
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: AppTheme.spacingS,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(AppTheme.radiusS),
                  ),
                );
              }).toList(),
            ),
          ),
        ),
      ],
    );
  }
}
