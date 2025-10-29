import 'package:flutter/material.dart';
import '../../models/student_model.dart';
import '../../services/student_services.dart';

class UpdateStudentScreen extends StatefulWidget {
  final Student student;
  const UpdateStudentScreen({super.key, required this.student});

  @override
  State<UpdateStudentScreen> createState() => _UpdateStudentScreenState();
}

class _UpdateStudentScreenState extends State<UpdateStudentScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _codeController = TextEditingController();
  String? _gender;
  final StudentService _service = StudentService();

  @override
  void initState() {
    super.initState();
    _codeController.text = widget.student.studentCode;
    _nameController.text = widget.student.studentName;
    _gender = widget.student.gender;
  }

  Future<void> _updateStudent() async {
    if (!_formKey.currentState!.validate() || _gender == null) return;

    final updated = Student(
      studentCode: _codeController.text,
      studentName: _nameController.text,
      gender: _gender!,
    );

    final success = await _service.updateStudent(
      currentCode: widget.student.studentCode,
      updated: updated,
    );

    if (success) {
      Navigator.pop(context, true);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Failed to update student")),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Update Student")),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              TextFormField(
                controller: _codeController,
                decoration: const InputDecoration(labelText: "Student Code"),
                validator: (v) => v == null || v.isEmpty ? "Required" : null,
              ),
              TextFormField(
                controller: _nameController,
                decoration: const InputDecoration(labelText: "Student Name"),
                validator: (v) => v == null || v.isEmpty ? "Required" : null,
              ),
              DropdownButtonFormField<String>(
                value: _gender,
                items: const [
                  DropdownMenuItem(value: "M", child: Text("Male")),
                  DropdownMenuItem(value: "F", child: Text("Female")),
                ],
                onChanged: (val) => setState(() => _gender = val),
                decoration: const InputDecoration(labelText: "Gender"),
                validator: (val) => val == null ? "Select gender" : null,
              ),
              const SizedBox(height: 16),
              ElevatedButton(onPressed: _updateStudent, child: const Text("Update")),
            ],
          ),
        ),
      ),
    );
  }
}
