class Lesson {
  int? id;
  DateTime date;
  String startTime;
  String bookName;
  List<int> attendeeIds; // List of student IDs

  Lesson({
    this.id,
    required this.date,
    required this.startTime,
    required this.bookName,
    this.attendeeIds = const [],
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'date': date.toIso8601String(),
      'start_time': startTime,
      'book_name': bookName,
    };
  }

  factory Lesson.fromMap(Map<String, dynamic> map, {List<int> attendees = const []}) {
    return Lesson(
      id: map['id'],
      date: DateTime.parse(map['date']),
      startTime: map['start_time'],
      bookName: map['book_name'],
      attendeeIds: attendees,
    );
  }
}
