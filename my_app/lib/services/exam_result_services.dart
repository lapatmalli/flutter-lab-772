import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/exam_result.dart';

class ExamResultService {
  final String apiUrl = "http://10.96.10.222/flutter-lab-7/src/exam_result.php";

  // Fetch exam results for a specific course code
  Future<List<ExamResult>> fetchExamResultByCourseCode(
    String courseCode,
  ) async {
    final response = await http.get(
      Uri.parse("$apiUrl?course_code=$courseCode"),
    );
    if (response.statusCode == 200) {
      List<dynamic> data = jsonDecode(response.body);
      return data.map((json) => ExamResult.fromJson(json)).toList();
    } else {
      throw Exception("Failed to load exam results");
    }
  }

  // Fetch exam results for students who do not have results for a specific course code for selection
  Future<List<ExamResult>> fetchStudentsWithoutResults(
    String courseCode,
  ) async {
    final response = await http.get(
      Uri.parse("$apiUrl?course_code=$courseCode&no_results=true"),
    );
    if (response.statusCode == 200) {
      List<dynamic> data = jsonDecode(response.body);
      return data.map((json) => ExamResult.fromJson(json)).toList();
    } else {
      throw Exception("Failed to load students without results");
    }
  }

  // Fetch exam result by id
  Future<ExamResult> fetchExamResultById(int id) async {
    final response = await http.get(Uri.parse("$apiUrl?id=$id"));
    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      return ExamResult.fromJson(data);
    } else {
      throw Exception("Failed to load exam result");
    }
  }

  // Create a new exam result
  Future<bool> createExamResult(ExamResult examResult) async {
    final response = await http.post(
      Uri.parse(apiUrl),
      headers: {"Content-Type": "application/json"},
      body: jsonEncode(examResult.toJson()),
    );
    return response.statusCode == 201;
  }

  // Update an existing exam result
  Future<bool> updateExamResult({
    required String studentCode,
    required String courseCode,
    required ExamResult updated,
  }) async {
    // PHP expects the id to be provided as a query parameter for PUT
    final response = await http.put(
      Uri.parse("$apiUrl?id=${updated.id}"),
      headers: {"Content-Type": "application/json"},
      body: jsonEncode({"point": updated.point}),
    );

    return response.statusCode == 200;
  }

  // Delete an exam result
  Future<bool> deleteExamResult(int id) async {
    final response = await http.delete(Uri.parse("$apiUrl?id=$id"));
    // The PHP endpoint returns HTTP 200 on successful delete (not 204),
    // so accept 200 as success here.
    return response.statusCode == 200;
  }
}
