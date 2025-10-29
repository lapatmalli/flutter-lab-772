class Student {
  final String studentCode;
  final String studentName;
  final String gender;

  Student({
    required this.studentCode,
    required this.studentName,
    required this.gender,
  });

  //JSON → Object
  factory Student.fromJson(Map<String, dynamic> json) {
    return Student(
      studentCode: json['student_code'],
      studentName: json['student_name'],
      gender: json['gender'],
    );
  }

  //Object → JSON
  Map<String, dynamic> toJson() {
    return {
      'student_code': studentCode,
      'student_name': studentName,
      'gender': gender,
    };
  }
}
