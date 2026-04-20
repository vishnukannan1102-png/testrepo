import 'package:flutter/material.dart';
import 'package:sqflite/sqflite.dart';
import 'package:url_launcher/url_launcher.dart';
import '../database/database_helper.dart';

class StudentsPage extends StatefulWidget {
  final String instructorId;

  const StudentsPage({super.key, required this.instructorId});

  @override
  State<StudentsPage> createState() => _StudentsPageState();
}

class _StudentsPageState extends State<StudentsPage> {
  List<Map<String, dynamic>> students = [];

  @override
  void initState() {
    super.initState();
    loadStudents();
  }

  Future<void> loadStudents() async {
    final db = await DatabaseHelper.instance.database;

    final data = await db.rawQuery('''
      SELECT student_table.*, course_table.course_name
      FROM student_table
      LEFT JOIN course_table
      ON student_table.course_id = course_table.course_id
      WHERE course_table.instructor_id = ?
    ''', [widget.instructorId]);

    setState(() {
      students = data;
    });
  }

  Future<void> deleteStudent(String id) async {
    final db = await DatabaseHelper.instance.database;

    await db.delete(
      "student_table",
      where: "student_id = ?",
      whereArgs: [id],
    );

    loadStudents();
  }

  Future<void> callStudent(String phone) async {
    if (phone.isEmpty) return;

    final Uri url = Uri.parse("tel:$phone");

    if (await canLaunchUrl(url)) {
      await launchUrl(url);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: students.isEmpty
          ? const Center(child: Text("No students Found"))
          : ListView.builder(
        padding: const EdgeInsets.all(12),
        itemCount: students.length,
        itemBuilder: (context, index) {
          final student = students[index];

          String name =
          (student["student_name"] ?? "").toString();
          String id =
          (student["student_id"] ?? "").toString();
          String phone =
          (student["phone_num"] ?? "").toString();
          String course =
          (student["course_name"] ?? "").toString();
          String joined =
          (student["date_joined"] ?? "").toString();

          return Card(
            elevation: 3,
            margin:
            const EdgeInsets.symmetric(vertical: 8),
            child: ListTile(
              title: Text(
                name,
                style: const TextStyle(
                    fontWeight: FontWeight.bold),
              ),
              subtitle: Column(
                crossAxisAlignment:
                CrossAxisAlignment.start,
                children: [
                  Text("ID: $id"),
                  Text("Course: $course"),
                  Text("Phone: $phone"),
                  Text("Joined: $joined"),
                ],
              ),
              trailing: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  IconButton(
                    icon: const Icon(Icons.call,
                        color: Colors.green),
                    onPressed: phone.isEmpty
                        ? null
                        : () => callStudent(phone),
                  ),
                  IconButton(
                    icon: const Icon(Icons.delete,
                        color: Colors.red),
                    onPressed: () =>
                        deleteStudent(id),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}