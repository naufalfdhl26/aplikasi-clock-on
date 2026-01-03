class DivisionModel {
  final String id;
  final String name;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  DivisionModel({
    required this.id,
    required this.name,
    this.createdAt,
    this.updatedAt,
  });

  Map<String, dynamic> toMap() => {
    'id': id,
    'name': name,
    'createdAt': createdAt?.toIso8601String(),
    'updatedAt': updatedAt?.toIso8601String(),
  };
  factory DivisionModel.fromMap(Map<String, dynamic> m) {
    String asString(dynamic v) => v == null ? '' : v.toString();

    DateTime? parseDate(dynamic v) {
      if (v == null) return null;
      try {
        return DateTime.parse(v.toString());
      } catch (_) {
        return null;
      }
    }

    final id = asString(m['id'] ?? m['_id']);
    final name = asString(m['name'] ?? m['nama']);
    final createdAt = parseDate(
      m['createdAt'] ?? m['createdat'] ?? m['created_at'],
    );
    final updatedAt = parseDate(
      m['updatedAt'] ?? m['updateat'] ?? m['updated_at'],
    );

    return DivisionModel(
      id: id,
      name: name,
      createdAt: createdAt,
      updatedAt: updatedAt,
    );
  }
}
