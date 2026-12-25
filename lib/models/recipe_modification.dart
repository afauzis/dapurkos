class RecipeModification {
  final String recipeId;
  final String recipeName;
  final String note;
  final DateTime updatedAt;
  final bool isSynced;

  const RecipeModification({
    required this.recipeId,
    required this.recipeName,
    required this.note,
    required this.updatedAt,
    this.isSynced = false,
  });

  RecipeModification copyWith({
    String? recipeId,
    String? recipeName,
    String? note,
    DateTime? updatedAt,
    bool? isSynced,
  }) {
    return RecipeModification(
      recipeId: recipeId ?? this.recipeId,
      recipeName: recipeName ?? this.recipeName,
      note: note ?? this.note,
      updatedAt: updatedAt ?? this.updatedAt,
      isSynced: isSynced ?? this.isSynced,
    );
  }

  Map<String, dynamic> toMap() => {
        'recipe_id': recipeId,
        'recipe_name': recipeName,
        'note': note,
        'updated_at': updatedAt.toIso8601String(),
        'is_synced': isSynced ? 1 : 0,
      };

  factory RecipeModification.fromMap(Map<String, dynamic> map) {
    return RecipeModification(
      recipeId: map['recipe_id'] as String? ?? '',
      recipeName: map['recipe_name'] as String? ?? '',
      note: map['note'] as String? ?? '',
      updatedAt: DateTime.tryParse(map['updated_at'] as String? ?? '') ??
          DateTime.now(),
      isSynced: (map['is_synced'] as int? ?? 0) == 1,
    );
  }
}