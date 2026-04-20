import 'package:flutter/material.dart';

class StudentHome extends StatelessWidget {
  const StudentHome({super.key, required String phoneNumber});

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      body: Center(
        child: Text("Student Home"),
      ),
    );
  }
}