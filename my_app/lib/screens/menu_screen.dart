import 'package:flutter/material.dart';

import 'student_screen.dart';
import 'course_screen.dart';
import 'exam_result_list_screen.dart';

class MenuScreen extends StatefulWidget {
  const MenuScreen({super.key});

  @override
  State<MenuScreen> createState() => _MenuScreenState();
}

class _MenuScreenState extends State<MenuScreen> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Menu'),
        backgroundColor: Colors.greenAccent,
      ),
      body: SafeArea(
        child: Center( // จัด Column ให้อยู่ตรงกลาง
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              TextButton(
                child: const Column(
                  children: [
                    Icon(
                      Icons.person_rounded,
                      size: 100.0,
                      color: Colors.blueAccent,
                    ),
                    Text('Student')
                  ],
                ),
                onPressed: () {
                  Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => const StudentScreen(),
                      ));
                },
              ),
              SizedBox(height: 20),
              TextButton(
                child: const Column(
                  children: [
                    Icon(
                      Icons.import_contacts,
                      size: 100.0,
                      color: Colors.redAccent,
                    ),
                    Text('Course')
                  ],
                ),
                onPressed: () {
                  Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => const CourseScreen(),
                      ));
                },
              ),
              SizedBox(height: 20),
              TextButton(
                child: const Column(
                  children: [
                    Icon(
                      Icons.grading,
                      size: 100.0,
                      color: Colors.yellow,
                    ),
                    Text('Exam Result')
                  ],
                ),
                onPressed: () {
                  Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => ExamResultScreen(),
                      ));
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}
