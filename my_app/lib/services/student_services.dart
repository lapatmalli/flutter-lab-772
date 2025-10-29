import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/student_model.dart';

class StudentService {
  final String apiUrl = "http://10.96.10.222/flutter-lab-7/src/student.php";

  Future<List<Student>> fetchStudents() async {
    final response = await http.get(Uri.parse(apiUrl));
    if (response.statusCode == 200) {
      List<dynamic> data = jsonDecode(response.body);
      return data.map((json) => Student.fromJson(json)).toList();
    } else {
      throw Exception("Failed to load students");
    }
  }

  Future<bool> createStudent(Student student) async {
    final response = await http.post(
      Uri.parse(apiUrl),
      headers: {"Content-Type": "application/json"},
      body: jsonEncode(student.toJson()),
    );
    return response.statusCode == 201;
  }

  Future<bool> updateStudent({
    required String currentCode,
    required Student updated,
  }) async {
    final response = await http.put(
      Uri.parse(apiUrl),
      headers: {"Content-Type": "application/json"},
      body: jsonEncode({
        "current_student_code": currentCode,
        "edit_student_code": updated.studentCode,
        "student_name": updated.studentName,
        "gender": updated.gender,
      }),
    );
    return response.statusCode == 200;
  }

  Future<bool> deleteStudent(String studentCode) async {
    final response = await http.delete(
      Uri.parse("$apiUrl?student_code=$studentCode"),
    );
    return response.statusCode == 204;
  }
}
