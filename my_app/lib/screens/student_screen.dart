import 'package:flutter/material.dart';
import '../models/student_model.dart';
import '../services/student_services.dart';
import 'student_screen/create_student_screen.dart';
import 'student_screen/update_student_screen.dart';

class StudentScreen extends StatefulWidget {
  const StudentScreen({super.key});

  @override
  State<StudentScreen> createState() => _StudentScreenState();
}

class _StudentScreenState extends State<StudentScreen> {
  final StudentService _service = StudentService();
  List<Student> students = [];

  @override
  void initState() {
    super.initState();
    _loadStudents();
  }

  Future<void> _loadStudents() async {
    final data = await _service.fetchStudents();
    setState(() {
      students = data;
    });
  }

  Future<void> _deleteStudent(String code) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text("Confirm Delete"),
        content: const Text("Are you sure you want to delete this student?"),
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
      final success = await _service.deleteStudent(code);
      if (success) {
        _loadStudents();
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Failed to delete student")),
        );
      }
    }
  }

  void _goToCreate() async {
    final created = await Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const CreateStudentScreen()),
    );
    if (created == true) _loadStudents();
  }

  void _goToUpdate(Student student) async {
    final updated = await Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => UpdateStudentScreen(student: student)),
    );
    if (updated == true) _loadStudents();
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
        onRefresh: _loadStudents,
        child: ListView.builder(
          itemCount: students.length,
          itemBuilder: (context, index) {
            final student = students[index];
            return ListTile(
              title: Text(student.studentName),
              subtitle: Text(
                  "Code: ${student.studentCode}, Gender: ${student.gender}"),
              trailing: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  IconButton(
                    icon: const Icon(Icons.edit, color: Colors.blue),
                    onPressed: () => _goToUpdate(student),
                  ),
                  IconButton(
                    icon: const Icon(Icons.delete, color: Colors.red),
                    onPressed: () => _deleteStudent(student.studentCode),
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
