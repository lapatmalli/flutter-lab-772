import 'package:flutter/material.dart';
import '../../models/student_model.dart';
import '../../services/student_services.dart';

class CreateStudentScreen extends StatefulWidget {
  const CreateStudentScreen({super.key});

  @override
  State<CreateStudentScreen> createState() => _CreateStudentScreenState();
}

class _CreateStudentScreenState extends State<CreateStudentScreen> {
  final _formKey = GlobalKey<FormState>();
  final _codeController = TextEditingController();
  final _nameController = TextEditingController();
  String? _gender;
  final StudentService _service = StudentService();

  Future<void> _createStudent() async {
    if (!_formKey.currentState!.validate() || _gender == null) return;

    final student = Student(
      studentCode: _codeController.text,
      studentName: _nameController.text,
      gender: _gender!,
    );

    final success = await _service.createStudent(student);
    if (success) {
      Navigator.pop(context, true); // ส่ง true กลับไปเพื่อ refresh
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Failed to create student")),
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
              ElevatedButton(onPressed: _createStudent, child: const Text("Save")),
            ],
          ),
        ),
      ),
    );
  }
}
