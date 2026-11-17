class CategoryModel {
  final int categoryId;
  final String categoryName;
  final String? description;
  final String? iconName;

  CategoryModel({
    required this.categoryId,
    required this.categoryName,
    this.description,
    this.iconName,
  });

  int get id => categoryId;
  String get name => categoryName;
  String get job => categoryName;

  factory CategoryModel.fromJson(Map<String, dynamic> json) {
    return CategoryModel(
      categoryId: json['category_id'] ?? json['CategoryId'] ?? 0,
      categoryName: json['category_name'] ?? json['CategoryName'] ?? '',
      description: json['description'] ?? json['Description'],
      iconName: json['icon_name'] ?? json['IconName'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'category_id': categoryId,
      'category_name': categoryName,
      'description': description,
      'icon_name': iconName,
    };
  }
}
