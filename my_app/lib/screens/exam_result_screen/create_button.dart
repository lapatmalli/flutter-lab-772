import 'package:flutter/material.dart';
import '../../../models/course_model.dart';

class CreateButton extends StatelessWidget {
  final Course? selectedCourse;
  final bool isEditing;
  final bool isCreating;
  final VoidCallback onPressed;

  const CreateButton({
    required this.selectedCourse,
    required this.isEditing,
    required this.isCreating,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    if (selectedCourse == null || isEditing || isCreating) return SizedBox();
    return ElevatedButton(
      onPressed: onPressed,
      child: Text("Create Exam Result"),
    );
  }
}
