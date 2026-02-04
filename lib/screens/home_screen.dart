import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../database/database_helper.dart';
import '../models/journal_entry.dart';
import '../models/app_settings.dart';
import '../theme/app_theme.dart';
import 'entry_form_screen.dart';
import 'entry_detail_screen.dart';
import 'settings_screen.dart';

class HomeScreen extends StatefulWidget {
  final AppSettings settings;
  final Function(AppSettings) onSettingsChanged;

  const HomeScreen({
    super.key,
    required this.settings,
    required this.onSettingsChanged,
  });

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  List<JournalEntry> _entries = [];
  List<JournalEntry> _filteredEntries = [];
  bool _isLoading = true;
  DateTime _selectedMonth = DateTime.now();
  String? _selectedTagFilter;

  @override
  void initState() {
    super.initState();
    _loadEntries();
  }

  Future<void> _loadEntries() async {
    setState(() => _isLoading = true);
    final entries = await DatabaseHelper.instance.readEntriesForMonth(
      _selectedMonth.year,
      _selectedMonth.month,
    );
    setState(() {
      _entries = entries;
      _applyFilter();
      _isLoading = false;
    });
  }

  void _applyFilter() {
    if (_selectedTagFilter == null) {
      _filteredEntries = _entries;
    } else {
      _filteredEntries = _entries.where((entry) {
        return entry.tags.contains(_selectedTagFilter);
      }).toList();
    }
  }

  void _setTagFilter(String? tag) {
    setState(() {
      _selectedTagFilter = tag;
      _applyFilter();
    });
  }

  Future<void> _navigateToEntryForm({JournalEntry? entry}) async {
    final result = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) =>
            EntryFormScreen(entry: entry, settings: widget.settings),
      ),
    );

    if (result == true) {
      _loadEntries();
    }
  }

  Future<void> _navigateToEntryDetail(JournalEntry entry) async {
    final result = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) =>
            EntryDetailScreen(entry: entry, settings: widget.settings),
      ),
    );

    if (result == true) {
      _loadEntries();
    }
  }

  void _changeMonth(int delta) {
    setState(() {
      _selectedMonth = DateTime(
        _selectedMonth.year,
        _selectedMonth.month + delta,
        1,
      );
    });
    _loadEntries();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final appBarTextColor = isDark
        ? AppTheme.darkTextPrimaryColor
        : Colors.white;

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
        title: Text(
          'My NoteSelf',
          style: TextStyle(
            color: appBarTextColor,
            fontWeight: FontWeight.w600,
            fontSize: 18,
            letterSpacing: -0.3,
          ),
        ),
        actions: [
          Container(
            margin: const EdgeInsets.only(right: 6),
            decoration: BoxDecoration(
              color: isDark
                  ? AppTheme.darkSurfaceLight.withOpacity(0.5)
                  : Colors.white.withOpacity(0.2),
              borderRadius: BorderRadius.circular(10),
            ),
            child: IconButton(
              iconSize: 20,
              icon: Icon(Icons.settings_outlined, color: appBarTextColor),
              onPressed: () async {
                final result = await Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => SettingsScreen(
                      currentSettings: widget.settings,
                      onSettingsChanged: widget.onSettingsChanged,
                    ),
                  ),
                );
                if (result == true) {
                  _loadEntries();
                }
              },
            ),
          ),
          Container(
            margin: const EdgeInsets.only(right: 10),
            decoration: BoxDecoration(
              color: isDark
                  ? AppTheme.darkSurfaceLight.withOpacity(0.5)
                  : Colors.white.withOpacity(0.2),
              borderRadius: BorderRadius.circular(10),
            ),
            child: IconButton(
              iconSize: 20,
              icon: Icon(Icons.calendar_today_outlined, color: appBarTextColor),
              onPressed: () async {
                final date = await showDatePicker(
                  context: context,
                  initialDate: _selectedMonth,
                  firstDate: DateTime(2000),
                  lastDate: DateTime(2100),
                );
                if (date != null) {
                  setState(() {
                    _selectedMonth = DateTime(date.year, date.month, 1);
                  });
                  _loadEntries();
                }
              },
            ),
          ),
        ],
      ),
      body: Column(
        children: [
          const SizedBox(height: 90), // Space for AppBar
          _buildMonthSelector(),
          _buildTagFilter(),
          Expanded(
            child: _isLoading
                ? const Center(child: CircularProgressIndicator())
                : _filteredEntries.isEmpty
                ? _buildEmptyState()
                : _buildEntriesList(),
          ),
        ],
      ),
      floatingActionButton: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [AppTheme.primaryColor, AppTheme.secondaryColor],
          ),
          borderRadius: BorderRadius.circular(14),
          boxShadow: [
            BoxShadow(
              color: AppTheme.primaryColor.withOpacity(0.3),
              blurRadius: 8,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: () => _navigateToEntryForm(),
            borderRadius: BorderRadius.circular(14),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: const [
                  Icon(Icons.add_rounded, color: Colors.white, size: 20),
                  SizedBox(width: 6),
                  Text(
                    'New Entry',
                    style: TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w600,
                      fontSize: 14,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildMonthSelector() {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final surfaceColor = isDark ? AppTheme.darkSurfaceLight : Colors.white;
    final textColor = isDark
        ? AppTheme.darkTextPrimaryColor
        : AppTheme.textPrimaryColor;
    final secondaryTextColor = isDark
        ? AppTheme.darkTextSecondaryColor
        : AppTheme.textSecondaryColor;

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: isDark ? AppTheme.darkSurfaceColor : surfaceColor,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: isDark
              ? AppTheme.darkSurfaceLight.withOpacity(0.5)
              : AppTheme.primaryColor.withOpacity(0.15),
          width: 1,
        ),
        boxShadow: [
          BoxShadow(
            color: isDark
                ? Colors.black.withOpacity(0.2)
                : AppTheme.primaryColor.withOpacity(0.05),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Container(
            decoration: BoxDecoration(
              color: isDark ? AppTheme.darkSurfaceLight : surfaceColor,
              borderRadius: BorderRadius.circular(8),
              boxShadow: [
                BoxShadow(
                  color: isDark
                      ? Colors.black.withOpacity(0.3)
                      : AppTheme.primaryColor.withOpacity(0.08),
                  blurRadius: 4,
                  offset: const Offset(0, 1),
                ),
              ],
            ),
            child: IconButton(
              iconSize: 20,
              padding: const EdgeInsets.all(6),
              constraints: const BoxConstraints(minWidth: 32, minHeight: 32),
              icon: Icon(
                Icons.chevron_left_rounded,
                color: isDark
                    ? AppTheme.darkTextPrimaryColor
                    : AppTheme.primaryColor,
              ),
              onPressed: () => _changeMonth(-1),
            ),
          ),
          Column(
            children: [
              Text(
                DateFormat('MMMM').format(_selectedMonth),
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                  color: textColor,
                  letterSpacing: -0.3,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                DateFormat('yyyy').format(_selectedMonth),
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
                  color: secondaryTextColor,
                ),
              ),
            ],
          ),
          Container(
            decoration: BoxDecoration(
              color: isDark ? AppTheme.darkSurfaceLight : surfaceColor,
              borderRadius: BorderRadius.circular(8),
              boxShadow: [
                BoxShadow(
                  color: isDark
                      ? Colors.black.withOpacity(0.3)
                      : AppTheme.primaryColor.withOpacity(0.08),
                  blurRadius: 4,
                  offset: const Offset(0, 1),
                ),
              ],
            ),
            child: IconButton(
              iconSize: 20,
              padding: const EdgeInsets.all(6),
              constraints: const BoxConstraints(minWidth: 32, minHeight: 32),
              icon: Icon(
                Icons.chevron_right_rounded,
                color: isDark
                    ? AppTheme.darkTextPrimaryColor
                    : AppTheme.primaryColor,
              ),
              onPressed: () => _changeMonth(1),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTagFilter() {
    // Get all unique tags from entries
    final allTags = <String>{};
    for (final entry in _entries) {
      allTags.addAll(entry.tags);
    }

    if (allTags.isEmpty) return const SizedBox.shrink();

    final tagsList = allTags.toList()..sort();

    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppTheme.spacingM,
        vertical: AppTheme.spacingS,
      ),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(
          children: [
            _buildModernChip(
              label: 'All',
              emoji: '📋',
              isSelected: _selectedTagFilter == null,
              onTap: () => _setTagFilter(null),
            ),
            const SizedBox(width: 10),
            ...tagsList.map((tag) {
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
              return Padding(
                padding: const EdgeInsets.only(right: 10),
                child: _buildModernChip(
                  label: tag,
                  emoji: emoji,
                  isSelected: _selectedTagFilter == tag,
                  onTap: () => _setTagFilter(tag),
                ),
              );
            }).toList(),
          ],
        ),
      ),
    );
  }

  Widget _buildModernChip({
    required String label,
    required String emoji,
    required bool isSelected,
    required VoidCallback onTap,
  }) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final surfaceColor = isDark ? AppTheme.darkSurfaceLight : Colors.white;
    final textColor = isDark
        ? AppTheme.darkTextPrimaryColor
        : AppTheme.textPrimaryColor;
    final borderColor = isDark
        ? AppTheme.darkSurfaceLight
        : AppTheme.dividerColor;

    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          gradient: isSelected
              ? LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [AppTheme.primaryColor, AppTheme.secondaryColor],
                )
              : null,
          color: isSelected ? null : surfaceColor,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: isSelected ? Colors.transparent : borderColor,
            width: 1,
          ),
          boxShadow: [
            BoxShadow(
              color: isSelected
                  ? AppTheme.primaryColor.withOpacity(0.25)
                  : (isDark
                        ? Colors.black.withOpacity(0.3)
                        : Colors.black.withOpacity(0.04)),
              blurRadius: isSelected ? 6 : 3,
              offset: Offset(0, isSelected ? 3 : 1),
            ),
          ],
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(emoji, style: const TextStyle(fontSize: 14)),
            const SizedBox(width: 4),
            Text(
              label,
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: isSelected ? Colors.white : textColor,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEmptyState() {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final textColor = isDark
        ? AppTheme.darkTextPrimaryColor
        : AppTheme.textPrimaryColor;
    final secondaryTextColor = isDark
        ? AppTheme.darkTextSecondaryColor
        : AppTheme.textSecondaryColor;

    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            padding: const EdgeInsets.all(AppTheme.spacingXL),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  AppTheme.primaryColor.withOpacity(0.1),
                  AppTheme.secondaryColor.withOpacity(0.1),
                ],
              ),
              shape: BoxShape.circle,
            ),
            child: Icon(
              Icons.auto_stories_rounded,
              size: 80,
              color: AppTheme.primaryColor,
            ),
          ),
          const SizedBox(height: AppTheme.spacingXL),
          Text(
            'No entries yet',
            style: TextStyle(
              fontSize: 28,
              fontWeight: FontWeight.w700,
              color: textColor,
              letterSpacing: -0.5,
            ),
          ),
          const SizedBox(height: AppTheme.spacingS),
          Text(
            'Start your journaling journey today!',
            style: TextStyle(
              fontSize: 16,
              color: secondaryTextColor,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: AppTheme.spacingXL),
          Container(
            decoration: BoxDecoration(
              color: isDark
                  ? AppTheme.darkSurfaceColor.withOpacity(0.5)
                  : AppTheme.primaryColor.withOpacity(0.05),
              borderRadius: BorderRadius.circular(AppTheme.radiusL),
              border: Border.all(
                color: isDark
                    ? AppTheme.darkSurfaceLight.withOpacity(0.3)
                    : AppTheme.primaryColor.withOpacity(0.1),
                width: 1,
              ),
            ),
            padding: const EdgeInsets.all(AppTheme.spacingL),
            margin: const EdgeInsets.symmetric(horizontal: AppTheme.spacingXL),
            child: Column(
              children: [
                _buildEmptyStateTip(
                  Icons.edit_note_rounded,
                  'Tap the button below to create your first entry',
                ),
                const SizedBox(height: AppTheme.spacingM),
                _buildEmptyStateTip(
                  Icons.mood_rounded,
                  'Track your mood and daily habits',
                ),
                const SizedBox(height: AppTheme.spacingM),
                _buildEmptyStateTip(
                  Icons.local_offer_rounded,
                  'Organize entries with tags',
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyStateTip(IconData icon, String text) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final surfaceColor = isDark ? AppTheme.darkSurfaceLight : Colors.white;
    final textColor = isDark
        ? AppTheme.darkTextPrimaryColor
        : AppTheme.textPrimaryColor;

    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: surfaceColor,
            borderRadius: BorderRadius.circular(8),
            boxShadow: [
              BoxShadow(
                color: isDark
                    ? Colors.black.withOpacity(0.3)
                    : AppTheme.primaryColor.withOpacity(0.05),
                blurRadius: 4,
                offset: const Offset(0, 1),
              ),
            ],
          ),
          child: Icon(icon, size: 20, color: AppTheme.primaryColor),
        ),
        const SizedBox(width: AppTheme.spacingM),
        Expanded(
          child: Text(
            text,
            style: TextStyle(
              fontSize: 14,
              color: textColor,
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildEntriesList() {
    return ListView.builder(
      padding: const EdgeInsets.all(AppTheme.spacingM),
      itemCount: _filteredEntries.length,
      itemBuilder: (context, index) {
        final entry = _filteredEntries[index];
        return _buildEntryCard(entry);
      },
    );
  }

  Widget _buildEntryCard(JournalEntry entry) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final moodColor = AppTheme.moodColors[entry.mood] ?? Colors.grey;
    final moodIcon = AppTheme.moodIcons[entry.mood] ?? Icons.sentiment_neutral;
    final completedHabits = entry.habits.values
        .where((completed) => completed)
        .length;
    final cardColor = isDark ? AppTheme.darkSurfaceColor : Colors.white;
    final borderColor = isDark
        ? AppTheme.darkSurfaceLight.withOpacity(0.5)
        : AppTheme.dividerColor.withOpacity(0.4);
    final textColor = isDark
        ? AppTheme.darkTextPrimaryColor
        : AppTheme.textPrimaryColor;
    final secondaryTextColor = isDark
        ? AppTheme.darkTextSecondaryColor
        : AppTheme.textSecondaryColor;

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: borderColor, width: 1),
        boxShadow: [
          BoxShadow(
            color: isDark
                ? Colors.black.withOpacity(0.3)
                : moodColor.withOpacity(0.08),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: () => _navigateToEntryDetail(entry),
          borderRadius: BorderRadius.circular(12),
          child: Padding(
            padding: const EdgeInsets.all(12),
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
                            moodColor.withOpacity(0.15),
                            moodColor.withOpacity(0.08),
                          ],
                        ),
                        borderRadius: BorderRadius.circular(10),
                        boxShadow: [
                          BoxShadow(
                            color: moodColor.withOpacity(0.15),
                            blurRadius: 4,
                            offset: const Offset(0, 1),
                          ),
                        ],
                      ),
                      child: Icon(moodIcon, color: moodColor, size: 24),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            DateFormat('EEEE, d MMMM yyyy').format(entry.date),
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                              color: textColor,
                              letterSpacing: -0.2,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 3,
                            ),
                            decoration: BoxDecoration(
                              color: moodColor.withOpacity(0.12),
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Text(
                              entry.mood,
                              style: TextStyle(
                                fontSize: 11,
                                color: moodColor,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: isDark
                        ? AppTheme.darkBackgroundColor.withOpacity(0.5)
                        : AppTheme.backgroundColor,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(4),
                        decoration: BoxDecoration(
                          color: isDark
                              ? AppTheme.darkSurfaceLight
                              : Colors.white,
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Icon(
                          Icons.check_circle_rounded,
                          size: 14,
                          color: AppTheme.primaryColor,
                        ),
                      ),
                      const SizedBox(width: 6),
                      Text(
                        '$completedHabits/${entry.habits.length} habits completed',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: textColor,
                        ),
                      ),
                    ],
                  ),
                ),
                if (entry.reflection.isNotEmpty) ...[
                  const SizedBox(height: 8),
                  Text(
                    entry.reflection,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 12,
                      color: secondaryTextColor,
                      height: 1.4,
                    ),
                  ),
                ],
                if (entry.tags.isNotEmpty) ...[
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 6,
                    runSpacing: 6,
                    children: entry.tags.map((tag) {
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
                      return Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: isDark
                              ? AppTheme.darkSurfaceLight
                              : Colors.white,
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(
                            color: isDark
                                ? AppTheme.darkSurfaceLight.withOpacity(0.5)
                                : AppTheme.dividerColor,
                            width: 0.8,
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: isDark
                                  ? Colors.black.withOpacity(0.3)
                                  : Colors.black.withOpacity(0.02),
                              blurRadius: 2,
                              offset: const Offset(0, 1),
                            ),
                          ],
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(emoji, style: const TextStyle(fontSize: 12)),
                            const SizedBox(width: 4),
                            Text(
                              tag,
                              style: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w600,
                                color: textColor,
                              ),
                            ),
                          ],
                        ),
                      );
                    }).toList(),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
