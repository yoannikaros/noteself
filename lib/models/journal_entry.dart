class JournalEntry {
  final int? id;
  final DateTime date;
  final String mood;
  final Map<String, bool> habits;
  final String reflection;
  final List<String> photos;
  final List<String> tags;

  JournalEntry({
    this.id,
    required this.date,
    required this.mood,
    required this.habits,
    required this.reflection,
    this.photos = const [],
    this.tags = const [],
  });

  // Convert to Map for database
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'date': date.toIso8601String(),
      'mood': mood,
      'habits': _habitsToJson(habits),
      'reflection': reflection,
      'photos': _listToJson(photos),
      'tags': _listToJson(tags),
    };
  }

  // Create from Map
  factory JournalEntry.fromMap(Map<String, dynamic> map) {
    return JournalEntry(
      id: map['id'] as int?,
      date: DateTime.parse(map['date'] as String),
      mood: map['mood'] as String,
      habits: _habitsFromJson(map['habits'] as String),
      reflection: map['reflection'] as String,
      photos: _listFromJson(map['photos'] as String? ?? '[]'),
      tags: _listFromJson(map['tags'] as String? ?? '[]'),
    );
  }

  // Convert habits map to JSON string
  static String _habitsToJson(Map<String, bool> habits) {
    final entries = habits.entries
        .map((e) => '"${e.key}":${e.value}')
        .join(',');
    return '{$entries}';
  }

  // Convert JSON string to habits map
  static Map<String, bool> _habitsFromJson(String json) {
    final Map<String, bool> habits = {};

    // Remove curly braces
    final content = json.substring(1, json.length - 1);
    if (content.isEmpty) return habits;

    // Split by comma and parse each entry
    final entries = content.split(',');
    for (final entry in entries) {
      final parts = entry.split(':');
      if (parts.length == 2) {
        final key = parts[0].replaceAll('"', '').trim();
        final value = parts[1].trim() == 'true';
        habits[key] = value;
      }
    }

    return habits;
  }

  // Convert list to JSON string
  static String _listToJson(List<String> list) {
    if (list.isEmpty) return '[]';
    final items = list
        .map((item) => '"${item.replaceAll('"', '\\"')}"')
        .join(',');
    return '[$items]';
  }

  // Convert JSON string to list
  static List<String> _listFromJson(String json) {
    if (json.isEmpty || json == '[]') return [];

    final content = json.substring(1, json.length - 1);
    if (content.isEmpty) return [];

    final List<String> result = [];
    final regex = RegExp(r'"([^"\\]*(\\.[^"\\]*)*)"');
    final matches = regex.allMatches(content);

    for (final match in matches) {
      if (match.group(1) != null) {
        result.add(match.group(1)!.replaceAll('\\"', '"'));
      }
    }

    return result;
  }

  // Copy with method for easy updates
  JournalEntry copyWith({
    int? id,
    DateTime? date,
    String? mood,
    Map<String, bool>? habits,
    String? reflection,
    List<String>? photos,
    List<String>? tags,
  }) {
    return JournalEntry(
      id: id ?? this.id,
      date: date ?? this.date,
      mood: mood ?? this.mood,
      habits: habits ?? this.habits,
      reflection: reflection ?? this.reflection,
      photos: photos ?? this.photos,
      tags: tags ?? this.tags,
    );
  }

  // Get date without time for comparison
  DateTime get dateOnly {
    return DateTime(date.year, date.month, date.day);
  }
}
