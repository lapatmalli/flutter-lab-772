import 'package:flutter/material.dart';
import '../../models/course_model.dart';
import '../../services/course_services.dart';
import 'package:flutter/services.dart';

import '../course_screen/max_min.dart';

class CreateCourseScreen extends StatefulWidget {
  const CreateCourseScreen({super.key});

  @override
  State<CreateCourseScreen> createState() => _CreateCourseScreenState();
}

class _CreateCourseScreenState extends State<CreateCourseScreen> {
  final _formKey = GlobalKey<FormState>();
  final _courseCodeController = TextEditingController();
  final _courseNameController = TextEditingController();
  final _creditController = TextEditingController();
  final CourseService _service = CourseService();

  Future<void> _createCourse() async {
    if (!_formKey.currentState!.validate()) return;

    final course = Course(
      courseCode: _courseCodeController.text,
      courseName: _courseNameController.text,
      credit: int.tryParse(_creditController.text) ?? 0,
    );

    final success = await _service.createCourse(course);
    if (success) {
      Navigator.pop(context, true);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Failed to create course")),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Create Student")),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              TextFormField(
                controller: _courseCodeController,
                decoration: const InputDecoration(labelText: "Course Code"),
                validator: (v) => v == null || v.isEmpty ? "Required" : null,
                  inputFormatters: [
                  LengthLimitingTextInputFormatter(8),
                ],
              ),
              TextFormField(
                  controller: _courseNameController,
                  decoration: const InputDecoration(labelText: "Course Name"),
                  validator: (v) => v == null || v.isEmpty ? "Required" : null,
                  inputFormatters: [
                    LengthLimitingTextInputFormatter(50),
                  ]),
              TextFormField(
                controller: _creditController,
                decoration: const InputDecoration(labelText: "Credits"),
                keyboardType: TextInputType.number,
                validator: (v) => v == null || v.isEmpty ? "Required" : null,
                // limit min 1 and max 5
                inputFormatters: [
                  FilteringTextInputFormatter.digitsOnly,
                  MinMaxTextInputFormatter(1, 5),
                ],
              ),
              const SizedBox(height: 16),
              ElevatedButton(
                  onPressed: _createCourse, child: const Text("Save")),
            ],
          ),
        ),
      ),
    );
  }
}

