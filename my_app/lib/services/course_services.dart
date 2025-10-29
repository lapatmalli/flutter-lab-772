import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/course_model.dart';

class CourseService {
  final String apiUrl = "http://10.96.10.222/flutter-lab-7/src/course.php";

  Future<List<Course>> fetchCourses() async {
    final response = await http.get(Uri.parse(apiUrl));
    if (response.statusCode == 200) {
      List<dynamic> data = jsonDecode(response.body);
      return data.map((json) => Course.fromJson(json)).toList();
    } else {
      throw Exception("Failed to load courses");
    }
  }

  Future<bool> createCourse(Course course) async {
    final response = await http.post(
      Uri.parse(apiUrl),
      headers: {"Content-Type": "application/json"},
      body: jsonEncode(course.toJson()),
    );
    return response.statusCode == 201;
  }

  Future<bool> updateCourse({
    required String currentCode,
    required Course updated,
  }) async {
    final response = await http.put(
      Uri.parse(apiUrl),
      headers: {"Content-Type": "application/json"},
      body: jsonEncode({
        "current_course_code": currentCode,
        "edit_course_code": updated.courseCode,
        "current_course_name":
            updated.courseName, // ถ้า PHP ต้องการใช้เปรียบเทียบชื่อเดิม
        "edit_course_name": updated.courseName, // หรือใช้ชื่อใหม่แทน
        "credit": updated.credit,
      }),
    );
    return response.statusCode == 200;
  }

  Future<bool> deleteCourse(String courseCode) async {
    final response = await http.delete(
      Uri.parse("$apiUrl?course_code=$courseCode"),
    );
    return response.statusCode == 204;
  }
}
