class CategoryModel {
  final int id;
  final String name;
  final String slug;
  final String? description;
  final String? icon;
  final String? color;
  final bool isActive;
  final int sortOrder;
  final List<SubCategoryModel> children;
  final int quizCount;

  CategoryModel({
    required this.id,
    required this.name,
    required this.slug,
    this.description,
    this.icon,
    this.color,
    required this.isActive,
    required this.sortOrder,
    this.children = const [],
    this.quizCount = 0,
  });

  factory CategoryModel.fromJson(Map<String, dynamic> json) {
    // L'API retourne "sub_categories", pas "children"
    List<SubCategoryModel> subCategories = [];
    if (json['sub_categories'] != null && json['sub_categories'] is List) {
      subCategories = (json['sub_categories'] as List)
          .map((c) => SubCategoryModel.fromJson(c))
          .toList();
    }

    return CategoryModel(
      id: json['id'] ?? 0,
      name: json['name'] ?? '',
      slug: json['slug'] ?? '',
      description: json['description'],
      icon: json['icon'],
      color: json['color'],
      isActive: json['is_active'] ?? true,
      sortOrder: json['sort_order'] ?? 0,
      children: subCategories,   // On utilise le champ "children" en interne
      quizCount: json['quiz_count'] ?? 0,
    );
  }
}

class SubCategoryModel {
  final int id;
  final int categoryId;
  final String name;
  final String slug;
  final String? description;
  final bool isActive;
  final int sortOrder;
  final int quizCount;

  SubCategoryModel({
    required this.id,
    required this.categoryId,
    required this.name,
    required this.slug,
    this.description,
    required this.isActive,
    required this.sortOrder,
    this.quizCount = 0,
  });

  factory SubCategoryModel.fromJson(Map<String, dynamic> json) {
    return SubCategoryModel(
      id: json['id'] ?? 0,
      categoryId: json['category_id'] ?? 0,
      name: json['name'] ?? '',
      slug: json['slug'] ?? '',
      description: json['description'],
      isActive: json['is_active'] ?? true,
      sortOrder: json['sort_order'] ?? 0,
      quizCount: json['quiz_count'] ?? 0,
    );
  }
}