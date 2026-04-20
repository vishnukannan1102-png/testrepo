import 'package:flutter/material.dart';
import 'pages/students_page.dart';
import 'pages/attendance_page.dart';
import 'pages/assignments_page.dart';
import 'pages/profile_page.dart';
import 'login.dart';

class InstructorHome extends StatefulWidget {

  final String phoneNumber;
  final String instructorId;

  const InstructorHome({
    super.key,
    required this.phoneNumber,
    required this.instructorId,
  });

  @override
  State<InstructorHome> createState() => _InstructorHomeState();
}

class _InstructorHomeState extends State<InstructorHome> {

  int selectedIndex = 0;

  List<Widget> get pages => [
    AttendancePage(instructorId: widget.instructorId),
    StudentsPage(instructorId: widget.instructorId),
    AssignmentsPage(instructorId: widget.instructorId),
    const ProfilePage(),
  ];

  final List<String> titles = [
    "Attendance",
    "Students",
    "Assignments",
    "My Profile",
  ];

  final List<IconData> icons = [
    Icons.fact_check,
    Icons.people,
    Icons.assignment,
    Icons.person,
  ];

  void logout() {

    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (_) => const Login()),
          (route) => false,
    );

  }

  @override
  Widget build(BuildContext context) {

    return Scaffold(

      appBar: AppBar(
        title: Text(titles[selectedIndex]),
        actions: [

          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: logout,
          ),

        ],
      ),

      body: pages[selectedIndex],

      bottomNavigationBar: Container(
        margin: const EdgeInsets.all(15),
        padding: const EdgeInsets.all(6),
        decoration: BoxDecoration(
          color: const Color(0xFFFF6FD8),
          borderRadius: BorderRadius.circular(30),
        ),

        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,

          children: List.generate(titles.length, (index) {

            bool selected = selectedIndex == index;

            return GestureDetector(

              onTap: () {
                setState(() {
                  selectedIndex = index;
                });
              },

              child: AnimatedContainer(
                duration: const Duration(milliseconds: 300),
                curve: Curves.easeInOut,

                padding: const EdgeInsets.symmetric(
                    horizontal: 14, vertical: 10),

                decoration: BoxDecoration(
                  color: selected
                      ? const Color(0xFF5F8CFF)
                      : Colors.transparent,
                  borderRadius: BorderRadius.circular(25),
                ),

                child: Column(
                  mainAxisSize: MainAxisSize.min,

                  children: [

                    Icon(
                      icons[index],
                      color: Colors.white,
                    ),

                    const SizedBox(height: 3),

                    Text(
                      titles[index],
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 12,
                      ),
                    )

                  ],
                ),
              ),
            );
          }),
        ),
      ),
    );
  }
}