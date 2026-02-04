import 'package:flutter/material.dart';

class TagsSelector extends StatefulWidget {
  final List<String> initialTags;
  final Function(List<String>) onTagsChanged;

  const TagsSelector({
    super.key,
    required this.initialTags,
    required this.onTagsChanged,
  });

  @override
  State<TagsSelector> createState() => _TagsSelectorState();
}

class _TagsSelectorState extends State<TagsSelector> {
  late Set<String> _selectedTags;

  // Predefined tags with emojis
  static const List<Map<String, String>> availableTags = [
    {'label': 'Work', 'emoji': '💼'},
    {'label': 'Personal', 'emoji': '👤'},
    {'label': 'Travel', 'emoji': '✈️'},
    {'label': 'Health', 'emoji': '💪'},
    {'label': 'Family', 'emoji': '👨‍👩‍👧'},
    {'label': 'Learning', 'emoji': '📚'},
    {'label': 'Finance', 'emoji': '💰'},
    {'label': 'Hobbies', 'emoji': '🎨'},
  ];

  @override
  void initState() {
    super.initState();
    _selectedTags = Set.from(widget.initialTags);
  }

  void _toggleTag(String tag) {
    setState(() {
      if (_selectedTags.contains(tag)) {
        _selectedTags.remove(tag);
      } else {
        _selectedTags.add(tag);
      }
    });
    widget.onTagsChanged(_selectedTags.toList());
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            const Icon(Icons.label_outline, size: 20),
            const SizedBox(width: 8),
            Text('Tags', style: Theme.of(context).textTheme.titleMedium),
          ],
        ),
        const SizedBox(height: 12),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: availableTags.map((tagData) {
            final label = tagData['label']!;
            final emoji = tagData['emoji']!;
            final isSelected = _selectedTags.contains(label);

            return FilterChip(
              label: Row(
                mainAxisSize: MainAxisSize.min,
                children: [Text(emoji), const SizedBox(width: 6), Text(label)],
              ),
              selected: isSelected,
              onSelected: (_) => _toggleTag(label),
              selectedColor: Theme.of(context).colorScheme.primaryContainer,
              checkmarkColor: Theme.of(context).colorScheme.primary,
              backgroundColor: Theme.of(
                context,
              ).colorScheme.surfaceContainerHighest,
              side: BorderSide(
                color: isSelected
                    ? Theme.of(context).colorScheme.primary
                    : Theme.of(context).colorScheme.outline.withOpacity(0.3),
                width: isSelected ? 1.5 : 1,
              ),
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
            );
          }).toList(),
        ),
      ],
    );
  }
}
