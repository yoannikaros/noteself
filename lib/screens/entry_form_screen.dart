import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../database/database_helper.dart';
import '../models/journal_entry.dart';
import '../models/app_settings.dart';
import '../theme/app_theme.dart';
import '../widgets/mood_selector.dart';
import '../widgets/habit_checklist.dart';
import '../widgets/photo_picker_widget.dart';
import '../widgets/tags_selector.dart';

class EntryFormScreen extends StatefulWidget {
  final JournalEntry? entry;
  final AppSettings? settings;

  const EntryFormScreen({super.key, this.entry, this.settings});

  @override
  State<EntryFormScreen> createState() => _EntryFormScreenState();
}

class _EntryFormScreenState extends State<EntryFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _reflectionController = TextEditingController();

  late DateTime _selectedDate;
  String? _selectedMood;
  Map<String, bool> _habits = {};
  List<String> _photos = [];
  List<String> _tags = [];
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    if (widget.entry != null) {
      _selectedDate = widget.entry!.date;
      _selectedMood = widget.entry!.mood;
      _habits = Map.from(widget.entry!.habits);
      _reflectionController.text = widget.entry!.reflection;
      _photos = List.from(widget.entry!.photos);
      _tags = List.from(widget.entry!.tags);
    } else {
      _selectedDate = DateTime.now();
    }
  }

  @override
  void dispose() {
    _reflectionController.dispose();
    super.dispose();
  }

  Future<void> _saveEntry() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    if (_selectedMood == null) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Please select a mood')));
      return;
    }

    setState(() => _isLoading = true);

    final entry = JournalEntry(
      id: widget.entry?.id,
      date: _selectedDate,
      mood: _selectedMood!,
      habits: _habits,
      reflection: _reflectionController.text,
      photos: _photos,
      tags: _tags,
    );

    try {
      if (widget.entry == null) {
        await DatabaseHelper.instance.create(entry);
      } else {
        await DatabaseHelper.instance.update(entry);
      }

      if (mounted) {
        Navigator.pop(context, true);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Error saving entry: $e')));
      }
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  Future<void> _selectDate() async {
    final date = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime(2000),
      lastDate: DateTime.now(),
    );

    if (date != null) {
      setState(() {
        _selectedDate = date;
      });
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
        title: Text(
          widget.entry == null ? '✨ New Entry' : '📝 Edit Entry',
          style: const TextStyle(
            fontWeight: FontWeight.w700,
            fontSize: 20,
            color: Colors.white,
          ),
        ),
        actions: [
          if (_isLoading)
            const Center(
              child: Padding(
                padding: EdgeInsets.all(AppTheme.spacingM),
                child: SizedBox(
                  width: 20,
                  height: 20,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                  ),
                ),
              ),
            )
          else
            Padding(
              padding: const EdgeInsets.only(right: 8),
              child: Container(
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: Colors.white.withOpacity(0.3),
                    width: 1,
                  ),
                ),
                child: IconButton(
                  icon: const Icon(Icons.check_rounded, size: 24),
                  onPressed: _saveEntry,
                  tooltip: 'Save Entry',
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
        child: Form(
          key: _formKey,
          child: ListView(
            padding: EdgeInsets.only(
              left: AppTheme.spacingM,
              right: AppTheme.spacingM,
              top:
                  MediaQuery.of(context).padding.top +
                  kToolbarHeight +
                  AppTheme.spacingL,
              bottom: AppTheme.spacingXL,
            ),
            children: [
              // Date Section
              _buildSection(
                context: context,
                isDark: isDark,
                child: Container(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: isDark
                          ? [
                              AppTheme.darkSurfaceColor,
                              AppTheme.darkSurfaceLight,
                            ]
                          : [
                              AppTheme.primaryLight.withOpacity(0.1),
                              AppTheme.secondaryLight.withOpacity(0.1),
                            ],
                    ),
                    borderRadius: BorderRadius.circular(AppTheme.radiusL),
                    border: Border.all(
                      color: isDark
                          ? AppTheme.darkSurfaceLight.withOpacity(0.3)
                          : AppTheme.dividerColor.withOpacity(0.5),
                    ),
                  ),
                  child: Material(
                    color: Colors.transparent,
                    child: InkWell(
                      onTap: _selectDate,
                      borderRadius: BorderRadius.circular(AppTheme.radiusL),
                      child: Padding(
                        padding: const EdgeInsets.all(AppTheme.spacingM),
                        child: Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.all(12),
                              decoration: BoxDecoration(
                                gradient: LinearGradient(
                                  begin: Alignment.topLeft,
                                  end: Alignment.bottomRight,
                                  colors: [
                                    AppTheme.primaryColor.withOpacity(0.2),
                                    AppTheme.secondaryColor.withOpacity(0.2),
                                  ],
                                ),
                                borderRadius: BorderRadius.circular(14),
                              ),
                              child: Icon(
                                Icons.calendar_today_rounded,
                                color: AppTheme.primaryColor,
                                size: 24,
                              ),
                            ),
                            const SizedBox(width: AppTheme.spacingM),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Date',
                                    style: Theme.of(context).textTheme.bodySmall
                                        ?.copyWith(
                                          color: isDark
                                              ? AppTheme.darkTextSecondaryColor
                                              : AppTheme.textSecondaryColor,
                                          fontWeight: FontWeight.w500,
                                        ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    DateFormat(
                                      'EEEE, d MMMM yyyy',
                                    ).format(_selectedDate),
                                    style: Theme.of(context)
                                        .textTheme
                                        .titleMedium
                                        ?.copyWith(fontWeight: FontWeight.w600),
                                  ),
                                ],
                              ),
                            ),
                            Icon(
                              Icons.arrow_forward_ios_rounded,
                              color: AppTheme.primaryColor,
                              size: 18,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: AppTheme.spacingXL),

              // Mood Section
              _buildSection(
                context: context,
                isDark: isDark,
                child: MoodSelector(
                  selectedMood: _selectedMood,
                  onMoodSelected: (mood) {
                    setState(() {
                      _selectedMood = mood;
                    });
                  },
                ),
              ),
              const SizedBox(height: AppTheme.spacingXL),

              // Habits Section
              _buildSection(
                context: context,
                isDark: isDark,
                child: HabitChecklist(
                  habits: _habits,
                  defaultHabits: widget.settings?.defaultHabits,
                  onHabitsChanged: (habits) {
                    setState(() {
                      _habits = habits;
                    });
                  },
                ),
              ),
              const SizedBox(height: AppTheme.spacingXL),

              // Tags Section
              _buildSection(
                context: context,
                isDark: isDark,
                child: TagsSelector(
                  initialTags: _tags,
                  onTagsChanged: (tags) {
                    setState(() {
                      _tags = tags;
                    });
                  },
                ),
              ),
              const SizedBox(height: AppTheme.spacingXL),

              // Photos Section
              _buildSection(
                context: context,
                isDark: isDark,
                child: PhotoPickerWidget(
                  initialPhotos: _photos,
                  onPhotosChanged: (photos) {
                    setState(() {
                      _photos = photos;
                    });
                  },
                ),
              ),
              const SizedBox(height: AppTheme.spacingXL),

              // Reflection Section
              _buildSection(
                context: context,
                isDark: isDark,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                              colors: [
                                AppTheme.accentColor.withOpacity(0.2),
                                AppTheme.accentLight.withOpacity(0.2),
                              ],
                            ),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Icon(
                            Icons.edit_note_rounded,
                            color: AppTheme.accentColor,
                            size: 20,
                          ),
                        ),
                        const SizedBox(width: AppTheme.spacingM),
                        Text(
                          'Reflection',
                          style: Theme.of(context).textTheme.titleLarge
                              ?.copyWith(fontWeight: FontWeight.w700),
                        ),
                      ],
                    ),
                    const SizedBox(height: AppTheme.spacingM),
                    Container(
                      decoration: BoxDecoration(
                        color: isDark
                            ? AppTheme.darkSurfaceColor
                            : AppTheme.surfaceColor,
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
                      child: TextFormField(
                        controller: _reflectionController,
                        maxLines: 10,
                        style: Theme.of(context).textTheme.bodyLarge,
                        decoration: InputDecoration(
                          hintText:
                              'Write your thoughts, feelings, and reflections...\n\nWhat made today special?\nHow are you feeling?\nWhat are you grateful for?',
                          hintStyle: TextStyle(
                            color: isDark
                                ? AppTheme.darkTextSecondaryColor.withOpacity(
                                    0.6,
                                  )
                                : AppTheme.textSecondaryColor.withOpacity(0.6),
                            height: 1.5,
                          ),
                          alignLabelWithHint: true,
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(
                              AppTheme.radiusL,
                            ),
                            borderSide: BorderSide.none,
                          ),
                          enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(
                              AppTheme.radiusL,
                            ),
                            borderSide: BorderSide.none,
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(
                              AppTheme.radiusL,
                            ),
                            borderSide: BorderSide(
                              color: AppTheme.primaryColor,
                              width: 2,
                            ),
                          ),
                          filled: true,
                          fillColor: Colors.transparent,
                          contentPadding: const EdgeInsets.all(
                            AppTheme.spacingM,
                          ),
                        ),
                        validator: (value) {
                          if (value == null || value.trim().isEmpty) {
                            return 'Please write a reflection';
                          }
                          return null;
                        },
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSection({
    required BuildContext context,
    required bool isDark,
    required Widget child,
  }) {
    return Container(
      padding: const EdgeInsets.all(AppTheme.spacingM),
      decoration: BoxDecoration(
        color: isDark
            ? AppTheme.darkSurfaceColor.withOpacity(0.5)
            : Colors.white.withOpacity(0.7),
        borderRadius: BorderRadius.circular(AppTheme.radiusXL),
        border: Border.all(
          color: isDark
              ? AppTheme.darkSurfaceLight.withOpacity(0.2)
              : AppTheme.dividerColor.withOpacity(0.3),
          width: 1,
        ),
        boxShadow: [
          BoxShadow(
            color: isDark
                ? Colors.black.withOpacity(0.3)
                : AppTheme.primaryColor.withOpacity(0.08),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: child,
    );
  }
}
