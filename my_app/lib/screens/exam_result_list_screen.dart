import 'package:flutter/material.dart';
import '../../models/course_model.dart';
import '../../models/exam_result.dart';
import '../../models/student_model.dart';
import '../../services/course_services.dart';
import '../../services/exam_result_services.dart';
import '../../services/student_services.dart';
import './exam_result_screen/course_dropdown.dart';
import './exam_result_screen/create_button.dart';
import './exam_result_screen/exam_result_list.dart';
import './exam_result_screen/edit_dialog.dart';
import './exam_result_screen/create_dialog.dart';

class ExamResultScreen extends StatefulWidget {
  @override
  _ExamResultScreenState createState() => _ExamResultScreenState();
}

class _ExamResultScreenState extends State<ExamResultScreen> {
  final CourseService courseService = CourseService();
  final ExamResultService examService = ExamResultService();
  final StudentService studentService = StudentService();

  List<Course> courses = [];
  List<ExamResult> results = [];
  List<Student> studentsWithoutResults = [];

  Course? selectedCourse;
  ExamResult? selectedResult;
  Student? selectedStudent;

  bool isEditing = false;
  bool isCreating = false;

  @override
  void initState() {
    super.initState();
    loadCourses();
  }

  Future<void> loadCourses() async {
    courses = await courseService.fetchCourses();
    setState(() {});
  }

  Future<void> loadResults(String courseCode) async {
    results = await examService.fetchExamResultByCourseCode(courseCode);
    setState(() {});
  }

  Future<void> loadStudentsWithoutResults() async {
    if (selectedCourse == null) return;
    final allStudents = await studentService.fetchStudents();
    final studentsWithResults = results.map((r) => r.studentCode).toSet();
    studentsWithoutResults = allStudents
        .where((s) => !studentsWithResults.contains(s.studentCode))
        .toList();
    setState(() {});
  }

  Future<void> saveResult(double point) async {
    if (isEditing && selectedResult != null) {
      final updated = ExamResult(
        id: selectedResult!.id,
        studentCode: selectedResult!.studentCode,
        courseCode: selectedResult!.courseCode,
        point: point,
      );
      await examService.updateExamResult(
        studentCode: updated.studentCode,
        courseCode: updated.courseCode,
        updated: updated,
      );
      await loadResults(selectedCourse!.courseCode);
    } else if (isCreating && selectedStudent != null && selectedCourse != null) {
      final newResult = ExamResult(
        id: 0,
        studentCode: selectedStudent!.studentCode,
        courseCode: selectedCourse!.courseCode,
        point: point,
      );
      await examService.createExamResult(newResult);
      await loadResults(selectedCourse!.courseCode);
    }
    cancelEditOrCreate();
  }

  void cancelEditOrCreate() {
    isEditing = false;
    isCreating = false;
    selectedResult = null;
    selectedStudent = null;
    setState(() {});
  }

  Future<void> deleteResult(int id) async {
    await examService.deleteExamResult(id);
    if (selectedCourse != null) {
      await loadResults(selectedCourse!.courseCode);
    }
  }

  void openEditDialog(ExamResult result) {
    selectedResult = result;
    isEditing = true;
    showDialog(
      context: context,
      builder: (_) => EditDialog(
        examResult: result,
        onSave: (point) async => await saveResult(point),
        onCancel: cancelEditOrCreate,
      ),
    );
  }

  void openCreateDialog() async {
    selectedStudent = null;
    isCreating = true;
    await loadStudentsWithoutResults();
    showDialog(
      context: context,
      builder: (_) => CreateDialog(
        students: studentsWithoutResults,
        onSelectStudent: (student) => selectedStudent = student,
        onSave: (point) async => await saveResult(point),
        onCancel: cancelEditOrCreate,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text("Exam Results")),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            CourseDropdown(
              courses: courses,
              selectedCourse: selectedCourse,
              onChange: (course) async {
                selectedCourse = course;
                cancelEditOrCreate();
                if (course != null) await loadResults(course.courseCode);
                setState(() {});
              },
            ),
            SizedBox(height: 16),
            CreateButton(
              selectedCourse: selectedCourse,
              isEditing: isEditing,
              isCreating: isCreating,
              onPressed: openCreateDialog,
            ),
            SizedBox(height: 16),
            ExamResultList(
              results: results,
              onEdit: openEditDialog,
              onDelete: deleteResult,
            ),
          ],
        ),
      ),
    );
  }
}
