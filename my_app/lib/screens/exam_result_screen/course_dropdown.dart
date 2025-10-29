import 'package:flutter/material.dart';
import '../../../models/course_model.dart';

class CourseDropdown extends StatelessWidget {
  final List<Course> courses;
  final Course? selectedCourse;
  final ValueChanged<Course?> onChange;

  const CourseDropdown({
    required this.courses,
    required this.selectedCourse,
    required this.onChange,
  });

  @override
  Widget build(BuildContext context) {
    return DropdownButton<Course>(
      hint: Text("Select Course"),
      value: selectedCourse,
      items: courses
          .map((course) => DropdownMenuItem(
                value: course,
                child: Text("${course.courseCode} - ${course.courseName}"),
              ))
          .toList(),
      onChanged: onChange,
    );
  }
}
