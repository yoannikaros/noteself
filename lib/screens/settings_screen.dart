import 'package:flutter/material.dart';
import 'dart:convert';
import 'dart:io';
import 'package:path_provider/path_provider.dart';
import '../models/app_settings.dart';
import '../services/settings_service.dart';
import '../database/database_helper.dart';
import '../theme/app_theme.dart';
import 'privacy_policy_screen.dart';

class SettingsScreen extends StatefulWidget {
  final AppSettings currentSettings;
  final Function(AppSettings) onSettingsChanged;

  const SettingsScreen({
    super.key,
    required this.currentSettings,
    required this.onSettingsChanged,
  });

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  late AppSettings _settings;
  late List<String> _editableHabits;

  @override
  void initState() {
    super.initState();
    _settings = widget.currentSettings;
    _editableHabits = List.from(_settings.defaultHabits);
  }

  Future<void> _saveSettings() async {
    final updatedSettings = _settings.copyWith(defaultHabits: _editableHabits);
    final service = await SettingsService.getInstance();
    await service.saveSettings(updatedSettings);
    widget.onSettingsChanged(updatedSettings);

    if (mounted) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Settings saved')));
    }
  }

  Future<void> _exportData() async {
    try {
      final entries = await DatabaseHelper.instance.readAllEntries();
      final jsonData = entries.map((e) => e.toMap()).toList();
      final jsonString = const JsonEncoder.withIndent('  ').convert(jsonData);

      final directory = await getApplicationDocumentsDirectory();
      final file = File(
        '${directory.path}/journal_export_${DateTime.now().millisecondsSinceEpoch}.json',
      );
      await file.writeAsString(jsonString);

      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Exported to: ${file.path}')));
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Export failed: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  Future<void> _clearAllData() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Clear All Data'),
        content: const Text(
          'Are you sure you want to delete all journal entries? This action cannot be undone.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: const Text('Delete All'),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      try {
        final entries = await DatabaseHelper.instance.readAllEntries();
        for (final entry in entries) {
          if (entry.id != null) {
            await DatabaseHelper.instance.delete(entry.id!);
          }
        }

        if (mounted) {
          ScaffoldMessenger.of(
            context,
          ).showSnackBar(const SnackBar(content: Text('All data cleared')));
          Navigator.pop(context, true);
        }
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Failed to clear data: $e'),
              backgroundColor: Colors.red,
            ),
          );
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        flexibleSpace: Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: isDark
                  ? [AppTheme.darkSurfaceColor, AppTheme.darkSurfaceLight]
                  : [AppTheme.primaryColor, AppTheme.secondaryColor],
            ),
          ),
        ),
        foregroundColor: Colors.white,
        title: const Text('Settings', style: TextStyle(color: Colors.white)),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 8),
            child: Container(
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.2),
                borderRadius: BorderRadius.circular(12),
              ),
              child: IconButton(
                icon: const Icon(Icons.check_rounded, size: 24),
                onPressed: _saveSettings,
                tooltip: 'Save Settings',
              ),
            ),
          ),
        ],
      ),
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: isDark
                ? [
                    AppTheme.darkSurfaceColor.withOpacity(0.3),
                    AppTheme.darkBackgroundColor,
                  ]
                : [
                    AppTheme.primaryColor.withOpacity(0.05),
                    AppTheme.backgroundColor,
                  ],
          ),
        ),
        child: ListView(
          padding: EdgeInsets.only(
            top:
                MediaQuery.of(context).padding.top +
                kToolbarHeight +
                AppTheme.spacingM,
            bottom: AppTheme.spacingM,
          ),
          children: [
            _buildSection('Appearance'),
            _buildThemeSelector(),

            const SizedBox(height: AppTheme.spacingL),

            _buildSection('Journal Settings'),
            _buildDefaultHabitsEditor(),

            const SizedBox(height: AppTheme.spacingL),

            _buildSection('Data Management'),
            _buildDataManagementOptions(),

            const SizedBox(height: AppTheme.spacingL),

            _buildSection('About'),
            _buildAboutSection(),
          ],
        ),
      ),
    );
  }

  Widget _buildSection(String title) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppTheme.spacingM,
        AppTheme.spacingL,
        AppTheme.spacingM,
        AppTheme.spacingS,
      ),
      child: Text(
        title,
        style: Theme.of(context).textTheme.titleMedium?.copyWith(
          color: Theme.of(context).colorScheme.primary,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }

  Widget _buildThemeSelector() {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppTheme.spacingM),
      child: Container(
        decoration: BoxDecoration(
          color: isDark ? AppTheme.darkSurfaceColor : AppTheme.surfaceColor,
          borderRadius: BorderRadius.circular(AppTheme.radiusL),
          border: Border.all(
            color: isDark
                ? AppTheme.darkSurfaceLight.withOpacity(0.3)
                : AppTheme.dividerColor.withOpacity(0.5),
          ),
          boxShadow: [
            BoxShadow(
              color: isDark
                  ? Colors.black.withOpacity(0.2)
                  : AppTheme.primaryColor.withOpacity(0.05),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          children: [
            RadioListTile<ThemeMode>(
              title: Row(
                children: [
                  Icon(
                    Icons.light_mode_rounded,
                    color: AppTheme.accentColor,
                    size: 20,
                  ),
                  const SizedBox(width: 12),
                  const Text('Light Mode'),
                ],
              ),
              value: ThemeMode.light,
              groupValue: _settings.themeMode,
              activeColor: AppTheme.primaryColor,
              onChanged: (value) {
                setState(() {
                  _settings = _settings.copyWith(themeMode: value);
                });
              },
            ),
            Divider(
              height: 1,
              color: isDark
                  ? AppTheme.darkSurfaceLight.withOpacity(0.3)
                  : AppTheme.dividerColor.withOpacity(0.5),
            ),
            RadioListTile<ThemeMode>(
              title: Row(
                children: [
                  Icon(
                    Icons.dark_mode_rounded,
                    color: AppTheme.primaryLight,
                    size: 20,
                  ),
                  const SizedBox(width: 12),
                  const Text('Dark Mode'),
                ],
              ),
              value: ThemeMode.dark,
              groupValue: _settings.themeMode,
              activeColor: AppTheme.primaryColor,
              onChanged: (value) {
                setState(() {
                  _settings = _settings.copyWith(themeMode: value);
                });
              },
            ),
            Divider(
              height: 1,
              color: isDark
                  ? AppTheme.darkSurfaceLight.withOpacity(0.3)
                  : AppTheme.dividerColor.withOpacity(0.5),
            ),
            RadioListTile<ThemeMode>(
              title: Row(
                children: [
                  Icon(
                    Icons.brightness_auto_rounded,
                    color: AppTheme.secondaryColor,
                    size: 20,
                  ),
                  const SizedBox(width: 12),
                  const Text('System Default'),
                ],
              ),
              value: ThemeMode.system,
              groupValue: _settings.themeMode,
              activeColor: AppTheme.primaryColor,
              onChanged: (value) {
                setState(() {
                  _settings = _settings.copyWith(themeMode: value);
                });
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDefaultHabitsEditor() {
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: AppTheme.spacingM),
      child: Padding(
        padding: const EdgeInsets.all(AppTheme.spacingM),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    const Icon(Icons.checklist, size: 20),
                    const SizedBox(width: 8),
                    Text(
                      'Default Habits',
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                  ],
                ),
                IconButton(
                  icon: const Icon(Icons.add_circle_outline),
                  tooltip: 'Add daily habit',
                  onPressed: () => _addHabit(),
                ),
              ],
            ),
            const SizedBox(height: AppTheme.spacingS),
            ..._editableHabits.asMap().entries.map((entry) {
              final index = entry.key;
              final habit = entry.value;
              return ListTile(
                contentPadding: EdgeInsets.zero,
                leading: const Icon(Icons.drag_handle),
                title: Text(habit),
                trailing: IconButton(
                  icon: const Icon(Icons.delete_outline),
                  onPressed: () {
                    setState(() {
                      _editableHabits.removeAt(index);
                    });
                  },
                ),
                onTap: () => _editHabit(index, habit),
              );
            }).toList(),
          ],
        ),
      ),
    );
  }

  Future<void> _addHabit() async {
    final controller = TextEditingController();
    final result = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Add Habit'),
        content: TextField(
          controller: controller,
          decoration: const InputDecoration(hintText: 'Habit name'),
          autofocus: true,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, controller.text),
            child: const Text('Add'),
          ),
        ],
      ),
    );

    if (result != null && result.isNotEmpty) {
      setState(() {
        _editableHabits.add(result);
      });
    }
  }

  Future<void> _editHabit(int index, String currentValue) async {
    final controller = TextEditingController(text: currentValue);
    final result = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Edit Habit'),
        content: TextField(
          controller: controller,
          decoration: const InputDecoration(hintText: 'Habit name'),
          autofocus: true,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, controller.text),
            child: const Text('Save'),
          ),
        ],
      ),
    );

    if (result != null && result.isNotEmpty) {
      setState(() {
        _editableHabits[index] = result;
      });
    }
  }

  Widget _buildDataManagementOptions() {
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: AppTheme.spacingM),
      child: Column(
        children: [
          ListTile(
            leading: const Icon(Icons.download),
            title: const Text('Export Data'),
            subtitle: const Text('Export all entries to JSON'),
            onTap: _exportData,
          ),
          const Divider(height: 1),
          ListTile(
            leading: const Icon(Icons.delete_forever, color: Colors.red),
            title: const Text(
              'Clear All Data',
              style: TextStyle(color: Colors.red),
            ),
            subtitle: const Text('Delete all journal entries'),
            onTap: _clearAllData,
          ),
        ],
      ),
    );
  }

  Widget _buildAboutSection() {
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: AppTheme.spacingM),
      child: Column(
        children: [
          const ListTile(
            leading: Icon(Icons.info_outline),
            title: Text('Version'),
            subtitle: Text('1.0.0'),
          ),
          const Divider(height: 1),
          ListTile(
            leading: const Icon(Icons.privacy_tip_outlined),
            title: const Text('Privacy Policy'),
            subtitle: const Text('View our privacy policy'),
            trailing: const Icon(Icons.chevron_right),
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => const PrivacyPolicyScreen(),
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}
