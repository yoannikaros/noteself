import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'dart:io';
import '../database/database_helper.dart';
import '../models/journal_entry.dart';
import '../models/app_settings.dart';
import '../theme/app_theme.dart';
import 'entry_form_screen.dart';

class EntryDetailScreen extends StatelessWidget {
  final JournalEntry entry;
  final AppSettings? settings;

  const EntryDetailScreen({super.key, required this.entry, this.settings});

  Future<void> _deleteEntry(BuildContext context) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Entry'),
        content: const Text('Are you sure you want to delete this entry?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: const Text('Delete'),
          ),
        ],
      ),
    );

    if (confirmed == true && entry.id != null) {
      await DatabaseHelper.instance.delete(entry.id!);
      if (context.mounted) {
        Navigator.pop(context, true);
      }
    }
  }

  Future<void> _editEntry(BuildContext context) async {
    final result = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => EntryFormScreen(entry: entry, settings: settings),
      ),
    );

    if (result == true && context.mounted) {
      Navigator.pop(context, true);
    }
  }

  void _viewPhoto(
    BuildContext context,
    String photoPath,
    int initialIndex,
    List<String> allPhotos,
  ) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => Scaffold(
          backgroundColor: Colors.black,
          appBar: AppBar(
            backgroundColor: Colors.black,
            iconTheme: const IconThemeData(color: Colors.white),
            title: Text(
              '${initialIndex + 1} / ${allPhotos.length}',
              style: const TextStyle(color: Colors.white),
            ),
          ),
          body: PageView.builder(
            controller: PageController(initialPage: initialIndex),
            itemCount: allPhotos.length,
            itemBuilder: (context, index) {
              return InteractiveViewer(
                child: Center(child: Image.file(File(allPhotos[index]))),
              );
            },
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final moodColor = AppTheme.moodColors[entry.mood] ?? Colors.grey;
    final moodIcon = AppTheme.moodIcons[entry.mood] ?? Icons.sentiment_neutral;
    final completedHabits = entry.habits.values
        .where((completed) => completed)
        .length;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Journal Entry'),
        actions: [
          IconButton(
            icon: const Icon(Icons.edit),
            onPressed: () => _editEntry(context),
          ),
          IconButton(
            icon: const Icon(Icons.delete),
            onPressed: () => _deleteEntry(context),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(AppTheme.spacingM),
        children: [
          // Date
          Card(
            child: Padding(
              padding: const EdgeInsets.all(AppTheme.spacingM),
              child: Row(
                children: [
                  const Icon(Icons.calendar_today, size: 24),
                  const SizedBox(width: AppTheme.spacingM),
                  Text(
                    DateFormat('EEEE, d MMMM yyyy').format(entry.date),
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: AppTheme.spacingL),

          // Mood
          Text('Mood', style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: AppTheme.spacingM),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(AppTheme.spacingM),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(AppTheme.spacingM),
                    decoration: BoxDecoration(
                      color: moodColor.withOpacity(0.2),
                      borderRadius: BorderRadius.circular(AppTheme.radiusM),
                    ),
                    child: Icon(moodIcon, color: moodColor, size: 32),
                  ),
                  const SizedBox(width: AppTheme.spacingM),
                  Text(
                    entry.mood,
                    style: Theme.of(
                      context,
                    ).textTheme.headlineMedium?.copyWith(color: moodColor),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: AppTheme.spacingL),

          // Habits
          Text('Daily Habits', style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: AppTheme.spacingM),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(AppTheme.spacingM),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(
                        Icons.check_circle,
                        color: AppTheme.primaryColor,
                        size: 20,
                      ),
                      const SizedBox(width: AppTheme.spacingS),
                      Text(
                        '$completedHabits/${entry.habits.length} completed',
                        style: Theme.of(context).textTheme.titleMedium
                            ?.copyWith(color: AppTheme.primaryColor),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppTheme.spacingM),
                  ...entry.habits.entries.map((habit) {
                    return Padding(
                      padding: const EdgeInsets.symmetric(
                        vertical: AppTheme.spacingXS,
                      ),
                      child: Row(
                        children: [
                          Icon(
                            habit.value
                                ? Icons.check_box
                                : Icons.check_box_outline_blank,
                            color: habit.value
                                ? AppTheme.primaryColor
                                : Theme.of(context).textTheme.bodySmall?.color,
                          ),
                          const SizedBox(width: AppTheme.spacingM),
                          Text(
                            habit.key,
                            style: Theme.of(context).textTheme.bodyLarge
                                ?.copyWith(
                                  decoration: habit.value
                                      ? TextDecoration.lineThrough
                                      : null,
                                  color: habit.value
                                      ? Theme.of(
                                          context,
                                        ).textTheme.bodySmall?.color
                                      : null,
                                ),
                          ),
                        ],
                      ),
                    );
                  }).toList(),
                ],
              ),
            ),
          ),
          const SizedBox(height: AppTheme.spacingL),

          // Tags
          if (entry.tags.isNotEmpty)
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Tags', style: Theme.of(context).textTheme.titleLarge),
                const SizedBox(height: AppTheme.spacingM),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: entry.tags.map((tag) {
                    // Get emoji for tag
                    String emoji = '';
                    switch (tag) {
                      case 'Work':
                        emoji = '💼';
                        break;
                      case 'Personal':
                        emoji = '👤';
                        break;
                      case 'Travel':
                        emoji = '✈️';
                        break;
                      case 'Health':
                        emoji = '💪';
                        break;
                      case 'Family':
                        emoji = '👨‍👩‍👧';
                        break;
                      case 'Learning':
                        emoji = '📚';
                        break;
                      case 'Finance':
                        emoji = '💰';
                        break;
                      case 'Hobbies':
                        emoji = '🎨';
                        break;
                    }
                    return Chip(
                      label: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(emoji),
                          const SizedBox(width: 6),
                          Text(tag),
                        ],
                      ),
                      backgroundColor: Theme.of(
                        context,
                      ).colorScheme.primaryContainer,
                    );
                  }).toList(),
                ),
                const SizedBox(height: AppTheme.spacingL),
              ],
            ),

          // Photos
          if (entry.photos.isNotEmpty)
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Photos', style: Theme.of(context).textTheme.titleLarge),
                const SizedBox(height: AppTheme.spacingM),
                GridView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 3,
                    crossAxisSpacing: 8,
                    mainAxisSpacing: 8,
                  ),
                  itemCount: entry.photos.length,
                  itemBuilder: (context, index) {
                    return InkWell(
                      onTap: () => _viewPhoto(
                        context,
                        entry.photos[index],
                        index,
                        entry.photos,
                      ),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(12),
                        child: Image.file(
                          File(entry.photos[index]),
                          fit: BoxFit.cover,
                        ),
                      ),
                    );
                  },
                ),
                const SizedBox(height: AppTheme.spacingL),
              ],
            ),

          // Reflection
          Text('Reflection', style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: AppTheme.spacingM),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(AppTheme.spacingM),
              child: Text(
                entry.reflection,
                style: Theme.of(context).textTheme.bodyLarge,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
