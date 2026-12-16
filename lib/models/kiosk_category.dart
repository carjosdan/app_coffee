class KioskCategory {
  final int id;
  final String name;

  const KioskCategory({required this.id, required this.name});

  factory KioskCategory.fromJson(Map<String, dynamic> json) {
    final id = json['id'];
    final name = json['name'];
    if (id is! int || name is! String || name.isEmpty) {
      throw const FormatException('La categoría tiene un formato no válido.');
    }

    return KioskCategory(id: id, name: name);
  }
}
