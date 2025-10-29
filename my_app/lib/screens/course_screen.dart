import 'package:flutter/material.dart';
import '../models/course_model.dart';
import '../services/course_services.dart';
import 'course_screen/create_course_screen.dart';
import 'course_screen/update_course_screen.dart';

class CourseScreen extends StatefulWidget {
  const CourseScreen({super.key});

  @override
  State<CourseScreen> createState() => _CourseScreenState();
}

class _CourseScreenState extends State<CourseScreen> {
  final CourseService _service = CourseService();
  List<Course> courses = [];

  @override
  void initState() {
    super.initState();
    _loadCourses();
  }

  Future<void> _loadCourses() async {
    final data = await _service.fetchCourses();
    setState(() {
      courses = data;
    });
  }

  Future<void> _deleteCourse(String code) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text("Confirm Delete"),
        content: const Text("Are you sure you want to delete this course?"),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text("Cancel")),
          TextButton(
              onPressed: () => Navigator.pop(ctx, true),
              child: const Text("Delete")),
        ],
      ),
    );

    if (confirm == true) {
      final success = await _service.deleteCourse(code);
      if (success) {
        _loadCourses();
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Failed to delete course")),
        );
      }
    }
  }

  void _goToCreate() async {
    final created = await Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const CreateCourseScreen()),
    );
    if (created == true) _loadCourses();
  }

  void _goToUpdate(Course course) async {
    final updated = await Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => UpdateCourseScreen(course: course)),
    );
    if (updated == true) _loadCourses();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Students")),
      floatingActionButton: FloatingActionButton(
        onPressed: _goToCreate,
        child: const Icon(Icons.add),
      ),
      body: RefreshIndicator(
        onRefresh: _loadCourses,
        child: ListView.builder(
          itemCount: courses.length,
          itemBuilder: (context, index) {
            final course = courses[index];
            return ListTile(
              title: Text(course.courseName),
              subtitle: Text(
                  "Code: ${course.courseCode}, Credits: ${course.credit}"),
              trailing: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  IconButton(
                    icon: const Icon(Icons.edit, color: Colors.blue),
                    onPressed: () => _goToUpdate(course),
                  ),
                  IconButton(
                    icon: const Icon(Icons.delete, color: Colors.red),
                    onPressed: () => _deleteCourse(course.courseCode),
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}
