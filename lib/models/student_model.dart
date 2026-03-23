class Student {
  int? id;
  String registrationNumber;
  String fullName;
  DateTime birthDate;
  String phone;
  String address;
  int schoolId;
  String level;
  int juzCompleted;
  bool isExcellent; // Changed from enum to bool
  bool isCompleted; // Changed from enum to bool
  DateTime enrollmentDate;
  String? guardianName;
  String? guardianPhone;

  Student({
    this.id,
    required this.registrationNumber,
    required this.fullName,
    required this.birthDate,
    required this.phone,
    required this.address,
    required this.schoolId,
    required this.level,
    required this.juzCompleted,
    this.isExcellent = false,
    this.isCompleted = false,
    required this.enrollmentDate,
    this.guardianName,
    this.guardianPhone,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'registration_number': registrationNumber,
      'full_name': fullName,
      'birth_date': birthDate.toIso8601String(),
      'phone': phone,
      'address': address,
      'school_id': schoolId,
      'level': level,
      'juz_completed': juzCompleted,
      'is_excellent': isExcellent ? 1 : 0,
      'is_completed': isCompleted ? 1 : 0,
      'enrollment_date': enrollmentDate.toIso8601String(),
      'guardian_name': guardianName,
      'guardian_phone': guardianPhone,
    };
  }

  factory Student.fromMap(Map<String, dynamic> map) {
    return Student(
      id: map['id'],
      registrationNumber: map['registration_number'],
      fullName: map['full_name'],
      birthDate: DateTime.parse(map['birth_date']),
      phone: map['phone'],
      address: map['address'],
      schoolId: map['school_id'],
      level: map['level'],
      juzCompleted: map['juz_completed'] ?? 0,
      isExcellent: (map['is_excellent'] ?? 0) == 1,
      isCompleted: (map['is_completed'] ?? 0) == 1,
      enrollmentDate: DateTime.parse(map['enrollment_date']),
      guardianName: map['guardian_name'],
      guardianPhone: map['guardian_phone'],
    );
  }
}
