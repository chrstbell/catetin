class Category {
  const Category({
    required this.id,
    required this.name,
    required this.type,
    required this.icon,
    required this.color,
    this.sortOrder = 0,
    this.isArchived = false,
  });

  final String id;
  final String name;

  /// `expense` atau `income`.
  final String type;
  final String icon;
  final String color;
  final int sortOrder;
  final bool isArchived;

  bool get isExpense => type == 'expense';

  factory Category.fromMap(Map<String, dynamic> map) {
    return Category(
      id: map['id'] as String,
      name: (map['name'] ?? '').toString(),
      type: (map['type'] ?? 'expense').toString(),
      icon: (map['icon'] ?? 'more_horiz').toString(),
      color: (map['color'] ?? '#0E7C66').toString(),
      sortOrder: (map['sort_order'] as num?)?.toInt() ?? 0,
      isArchived: map['is_archived'] == true,
    );
  }

  Map<String, dynamic> toInsertMap() {
    return {
      'name': name.trim(),
      'type': type,
      'icon': icon,
      'color': color,
      'sort_order': sortOrder,
      'is_archived': isArchived,
    };
  }

  Category copyWith({
    String? name,
    String? type,
    String? icon,
    String? color,
    int? sortOrder,
    bool? isArchived,
  }) {
    return Category(
      id: id,
      name: name ?? this.name,
      type: type ?? this.type,
      icon: icon ?? this.icon,
      color: color ?? this.color,
      sortOrder: sortOrder ?? this.sortOrder,
      isArchived: isArchived ?? this.isArchived,
    );
  }
}
