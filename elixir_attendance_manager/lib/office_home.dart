import 'package:flutter/material.dart';
import 'pages/instructors_page.dart';
import 'pages/courses_page.dart';
import 'login.dart';
import 'pages/office_students_page.dart';
import 'pages/fees_page.dart';

class OfficeHome extends StatelessWidget {
  final String adminId;

  const OfficeHome({
    super.key,
    required this.adminId,
  });

  Widget buildTile({
    required BuildContext context,
    required String title,
    required IconData icon,
    required List<Color> colors,
    required Widget page,
  }) {
    return InkWell(
      borderRadius: BorderRadius.circular(14),
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => page),
        );
      },
      child: Ink(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: colors,
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(14),
        ),
        child: Padding(
          padding: const EdgeInsets.all(6),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                icon,
                color: Colors.white,
                size: 20,
              ),
              const SizedBox(height: 4),
              Flexible(
                child: Text(
                  title,
                  textAlign: TextAlign.center,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 9,
                    fontWeight: FontWeight.bold,
                    height: 1.1,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget buildTopCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [
            Color(0xFF5F8CFF),
            Color(0xFFFF6FD8),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: Colors.purple.withOpacity(0.20),
            blurRadius: 18,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: const Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            "Elixer Learning Hub",
            style: TextStyle(
              color: Colors.white,
              fontSize: 24,
              fontWeight: FontWeight.bold,
            ),
          ),
          SizedBox(height: 8),
          Text(
            "Manage instructors, students, fees, and salary from one place.",
            style: TextStyle(
              color: Colors.white,
              fontSize: 13,
              height: 1.4,
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF6F8FC),
      appBar: AppBar(
        elevation: 0,
        centerTitle: true,
        title: const Text(
          "Office Panel",
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        backgroundColor: Colors.white,
        foregroundColor: Colors.black87,

        // 🔥 LOGOUT BUTTON
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () {
              showDialog(
                context: context,
                builder: (_) => AlertDialog(
                  title: const Text("Logout"),
                  content: const Text("Are you sure you want to logout?"),
                  actions: [
                    TextButton(
                      onPressed: () => Navigator.pop(context),
                      child: const Text("Cancel"),
                    ),
                    ElevatedButton(
                      onPressed: () {
                        Navigator.pop(context);

                        Navigator.pushAndRemoveUntil(
                          context,
                          MaterialPageRoute(
                            builder: (_) => const Login(),
                          ),
                              (route) => false,
                        );
                      },
                      child: const Text("Logout"),
                    ),
                  ],
                ),
              );
            },
          ),
        ],
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              buildTopCard(),
              const SizedBox(height: 22),

              const SizedBox(height: 18),
              Center(
                child: Wrap(
                  spacing: 12,
                  runSpacing: 12,
                  alignment: WrapAlignment.center,
                  children: [
                    SizedBox(
                      width: 76,
                      height: 76,
                      child: buildTile(
                        context: context,
                        title: "Instructors",
                        icon: Icons.school_rounded,
                        colors: const [Color(0xFF4F8CFF), Color(0xFF2357D9)],
                        page: const InstructorsPage(),
                      ),
                    ),
                    SizedBox(
                      width: 76,
                      height: 76,
                      child: buildTile(
                        context: context,
                        title: "Courses",
                        icon: Icons.menu_book_rounded,
                        colors: const [Color(0xFF42A5F5), Color(0xFF1E88E5)],
                        page: const CoursesPage(),
                      ),
                    ),
                    SizedBox(
                      width: 76,
                      height: 76,
                      child: buildTile(
                        context: context,
                        title: "Students",
                        icon: Icons.people_alt_rounded,
                        colors: const [Color(0xFF00BFA5), Color(0xFF00897B)],
                        page: const OfficeStudentsPage(),
                      ),
                    ),
                    SizedBox(
                      width: 76,
                      height: 76,
                      child: buildTile(
                        context: context,
                        title: "Fees",
                        icon: Icons.currency_rupee_rounded,
                        colors: const [Color(0xFFFFB300), Color(0xFFF57C00)],
                        page: const FeesPage(),
                      ),
                    ),
                  ],
                ),
              )
            ],
          ),
        ),
      ),
    );
  }
}