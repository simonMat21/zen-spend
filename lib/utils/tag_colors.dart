import 'dart:ui';

/// A deterministic color palette for tags.
/// Each tag gets a consistent color based on its hash.
class TagColors {
  TagColors._();

  static const List<Color> _palette = [
    Color(0xFFE91E63), // Pink
    Color(0xFF9C27B0), // Purple
    Color(0xFF673AB7), // Deep Purple
    Color(0xFF3F51B5), // Indigo
    Color(0xFF2196F3), // Blue
    Color(0xFF00BCD4), // Cyan
    Color(0xFF009688), // Teal
    Color(0xFF4CAF50), // Green
    Color(0xFF8BC34A), // Light Green
    Color(0xFFFF9800), // Orange
    Color(0xFFFF5722), // Deep Orange
    Color(0xFF795548), // Brown
    Color(0xFF607D8B), // Blue Grey
    Color(0xFFCDDC39), // Lime
    Color(0xFFFFC107), // Amber
  ];

  /// Returns a deterministic color for the given tag name.
  static Color colorFor(String tag) {
    final index = tag.hashCode.abs() % _palette.length;
    return _palette[index];
  }
}
