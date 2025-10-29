class ExamResult {
  final int id;
  final String studentCode;
  final String courseCode;
  final double point;

  ExamResult({
    required this.id,
    required this.studentCode,
    required this.courseCode,
    required this.point,
  });
 
  // ส่วนของ name constructor ที่จะแปลง json string มาเป็น ExamResult object
  factory ExamResult.fromJson(Map<String, dynamic> json) {
    return ExamResult(
      id: int.parse(json['id'].toString()),
      studentCode: json['student_code'],
      courseCode: json['course_code'],
      point: double.parse(json['point']),
    );
  }

  // ส่วนของ method ที่จะแปลง ExamResult object เป็น json string
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'student_code': studentCode,
      'course_code': courseCode,
      'point': point,
    };
  }
}