class CategorySidebarItemModel {
  final String id;
  final String name;
  final String? badgeText;
  final int? count; 

  const CategorySidebarItemModel({
    required this.id,
    required this.name,
    this.badgeText,
    this.count,
  });

  factory CategorySidebarItemModel.fromJson(Map<String, dynamic> json) {
    return CategorySidebarItemModel(
      id: json['category_id']?.toString() ?? json['id']?.toString() ?? '',
      name: json['category_name']?.toString() ?? json['name']?.toString() ?? '',
      badgeText: json['badgeText']?.toString() ?? json['badge_text']?.toString(),
      count: json['count'] is int 
          ? json['count'] 
          : int.tryParse(json['count']?.toString() ?? ''),
    );
  }
}