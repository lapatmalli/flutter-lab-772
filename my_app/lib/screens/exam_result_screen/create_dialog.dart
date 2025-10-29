import 'package:flutter/material.dart';
import '../../../models/student_model.dart';

class CreateDialog extends StatefulWidget {
  final List<Student> students;
  final Function(Student) onSelectStudent;
  final Function(double) onSave;
  final VoidCallback onCancel;

  const CreateDialog({
    required this.students,
    required this.onSelectStudent,
    required this.onSave,
    required this.onCancel,
  });

  @override
  _CreateDialogState createState() => _CreateDialogState();
}

class _CreateDialogState extends State<CreateDialog> {
  Student? selectedStudent;
  final TextEditingController pointController = TextEditingController();

  @override
  void dispose() {
    pointController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text("Create Exam Result"),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          DropdownButton<Student>(
            hint: Text("Select Student"),
            value: selectedStudent,
            items: widget.students
                .map((s) => DropdownMenuItem(
                      value: s,
                      child: Text("${s.studentCode} - ${s.studentName}"),
                    ))
                .toList(),
            onChanged: (s) {
              selectedStudent = s;
              if (s != null) widget.onSelectStudent(s);
              setState(() {});
            },
          ),
          TextField(
            controller: pointController,
            keyboardType: TextInputType.number,
            decoration: InputDecoration(labelText: "Point"),
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () {
            widget.onCancel();
            Navigator.of(context).pop();
          },
          child: Text("Cancel"),
        ),
        ElevatedButton(
          onPressed: () {
            if (selectedStudent != null) {
              final point = double.tryParse(pointController.text) ?? 0;
              widget.onSave(point);
              Navigator.of(context).pop();
            } else {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text("Please select a student")),
              );
            }
          },
          child: Text("Save"),
        ),
      ],
    );
  }
}
