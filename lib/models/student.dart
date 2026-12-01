
class Student {
  // Unique ID belonging to the student's Supabase account.
  final String id;

  // Student's personal and academic information.
  final String fullName;
  final String email;
  final String studentNumber;
  final String course;
  final int academicYear;

  // Constructor used to create a Student object.
  Student({
    required this.id,
    required this.fullName,
    required this.email,
    required this.studentNumber,
    required this.course,
    required this.academicYear,
  });

  // Converts a Supabase database record into a Student object.
  factory Student.fromMap(Map<String, dynamic> map) {
    return Student(
      id: map['id']?.toString() ?? '',
      fullName: map['full_name']?.toString() ?? '',
      email: map['email']?.toString() ?? '',
      studentNumber: map['student_number']?.toString() ?? '',
      course: map['course']?.toString() ?? '',
      academicYear: (map['year_of_study'] as num?)?.toInt() ?? 1,
    );
  }

  // Converts a Student object into a format Supabase understands.
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'full_name': fullName,
      'email': email,
      'student_number': studentNumber,
      'course': course,
      'year_of_study': academicYear,
    };
  }

  // Creates an updated copy without changing the original object.
  Student copyWith({
    String? id,
    String? fullName,
    String? email,
    String? studentNumber,
    String? course,
    int? academicYear,
  }) {
    return Student(
      id: id ?? this.id,
      fullName: fullName ?? this.fullName,
      email: email ?? this.email,
      studentNumber: studentNumber ?? this.studentNumber,
      course: course ?? this.course,
      academicYear: academicYear ?? this.academicYear,
    );
  }
}
