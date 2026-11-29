/// Категория в виде, общем для разных модулей (задачи и т.д.).
/// Сами списки категорий у каждого модуля свои.
class CategoryItem {
  const CategoryItem({required this.id, required this.name});

  final String id;
  final String name;

  @override
  bool operator ==(Object other) =>
      other is CategoryItem && other.id == id && other.name == name;

  @override
  int get hashCode => Object.hash(id, name);
}
