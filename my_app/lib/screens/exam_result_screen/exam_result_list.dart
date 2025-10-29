import 'package:flutter/material.dart';
import '../../../models/exam_result.dart';

class ExamResultList extends StatelessWidget {
  final List<ExamResult> results;
  final Function(ExamResult) onEdit;
  final Future<void> Function(int) onDelete;

  const ExamResultList({
    required this.results,
    required this.onEdit,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: ListView.builder(
        itemCount: results.length,
        itemBuilder: (context, index) {
          final r = results[index];
          return ListTile(
            title: Text("${r.studentCode} - ${r.point}"),
            trailing: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                IconButton(icon: Icon(Icons.edit, color: Colors.blue), onPressed: () => onEdit(r)),
                IconButton(
                  icon: Icon(Icons.delete, color: Colors.red),
                  onPressed: () async {
                    final confirm = await showDialog<bool>(
                      context: context,
                      builder: (_) => AlertDialog(
                        title: Text("Confirm Delete"),
                        content: Text(
                            "Are you sure you want to delete this exam result?"),
                        actions: [
                          TextButton(
                              onPressed: () => Navigator.of(context).pop(false),
                              child: Text("Cancel")),
                          TextButton(
                              onPressed: () => Navigator.of(context).pop(true),
                              child: Text("Delete")),
                        ],
                      ),
                    );
                    if (confirm == true) await onDelete(r.id);
                  },
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
