import 'package:flutter/material.dart';
import '../../../models/exam_result.dart';

class EditDialog extends StatefulWidget {
  final ExamResult examResult;
  final Function(double) onSave;
  final VoidCallback onCancel;

  const EditDialog({
    required this.examResult,
    required this.onSave,
    required this.onCancel,
  });

  @override
  _EditDialogState createState() => _EditDialogState();
}

class _EditDialogState extends State<EditDialog> {
  late TextEditingController pointController;

  @override
  void initState() {
    super.initState();
    pointController = TextEditingController(text: widget.examResult.point.toString());
  }

  @override
  void dispose() {
    pointController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text("Edit Exam Result"),
      content: TextField(
        controller: pointController,
        keyboardType: TextInputType.number,
        decoration: InputDecoration(labelText: "Point"),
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
            final point = double.tryParse(pointController.text) ?? 0;
            widget.onSave(point);
            Navigator.of(context).pop();
          },
          child: Text("Save"),
        ),
      ],
    );
  }
}
