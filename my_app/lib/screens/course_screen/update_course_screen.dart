import 'package:flutter/material.dart';
import '../../models/course_model.dart';
import '../../services/course_services.dart';
import 'package:flutter/services.dart';
import '../course_screen/max_min.dart';

class UpdateCourseScreen extends StatefulWidget {
  final Course course;
  const UpdateCourseScreen({super.key, required this.course});

  @override
  State<UpdateCourseScreen> createState() => _UpdateCourseScreenState();
}

class _UpdateCourseScreenState extends State<UpdateCourseScreen> {
  final _formKey = GlobalKey<FormState>();
  final _courseCodeController = TextEditingController();
  final _courseNameController = TextEditingController();
  final _creditController = TextEditingController();
  final CourseService _service = CourseService();

  @override
  void initState() {
    super.initState();
    _courseCodeController.text = widget.course.courseCode;
    _courseNameController.text = widget.course.courseName;
    _creditController.text = widget.course.credit.toString();
  }

  Future<void> _updateCourse() async {
    if (!_formKey.currentState!.validate()) return;

    final updated = Course(
      courseCode: _courseCodeController.text,
      courseName: _courseNameController.text,
      credit: int.tryParse(_creditController.text) ?? 0,
    );

    final success = await _service.updateCourse(
      currentCode: widget.course.courseCode,
      updated: updated,
    );

    if (success) {
      Navigator.pop(context, true);
    } else {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text("Failed to update course")));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Update Course")),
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
                inputFormatters: [LengthLimitingTextInputFormatter(8)],
              ),
              TextFormField(
                controller: _courseNameController,
                decoration: const InputDecoration(labelText: "Course Name"),
                validator: (v) => v == null || v.isEmpty ? "Required" : null,
                inputFormatters: [LengthLimitingTextInputFormatter(50)],
              ),
              TextFormField(
                controller: _creditController,
                decoration: const InputDecoration(labelText: "Credit"),
                keyboardType: TextInputType.number,
                validator: (v) {
                  if (v == null || v.isEmpty) return "Required";
                  if (int.tryParse(v) == null) return "Must be a number";
                  return null;
                },
                // limit min 1 and max 5
                inputFormatters: [
                  FilteringTextInputFormatter.digitsOnly,
                  MinMaxTextInputFormatter(1, 7),
                ],
              ),
              const SizedBox(height: 16),
              ElevatedButton(
                onPressed: _updateCourse,
                child: const Text("Update"),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
