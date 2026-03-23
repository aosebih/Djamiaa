class School {
  int? id;
  String name;
  String type; // 'boys' or 'girls'
  String principal;
  String manager; // Added manager field
  String address;
  DateTime createdAt;
  int studentCount;

  School({
    this.id,
    required this.name,
    required this.type,
    required this.principal,
    required this.manager,
    required this.address,
    required this.createdAt,
    this.studentCount = 0,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'type': type,
      'principal': principal,
      'manager': manager,
      'address': address,
      'created_at': createdAt.toIso8601String(),
      'student_count': studentCount,
    };
  }

  factory School.fromMap(Map<String, dynamic> map) {
    return School(
      id: map['id'],
      name: map['name'],
      type: map['type'],
      principal: map['principal'],
      manager: map['manager'] ?? '',
      address: map['address'],
      createdAt: DateTime.parse(map['created_at']),
      studentCount: map['student_count'] ?? 0,
    );
  }
}
