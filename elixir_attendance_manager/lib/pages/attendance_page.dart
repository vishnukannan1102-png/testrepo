import 'package:flutter/material.dart';
import 'package:sqflite/sqflite.dart';
import '../database/database_helper.dart';

class AttendancePage extends StatefulWidget {

  final String instructorId;

  const AttendancePage({super.key, required this.instructorId});

  @override
  State<AttendancePage> createState() => _AttendancePageState();
}

class _AttendancePageState extends State<AttendancePage> {

  List<Map<String,dynamic>> courses = [];
  List<Map<String,dynamic>> students = [];

  String? selectedCourseId;
  DateTime selectedDate = DateTime.now();

  Map<String,String> attendance = {};

  Map<String,int> presentCount = {};
  Map<String,int> absentCount = {};

  @override
  void initState() {
    super.initState();
    loadCourses();
  }

  /// LOAD COURSES
  Future<void> loadCourses() async {

    final db = await DatabaseHelper.instance.database;

    final data = await db.query(
      "course_table",
      where: "instructor_id = ?",
      whereArgs: [widget.instructorId],
    );

    setState(() {
      courses = data;
    });

  }

  /// LOAD STUDENTS
  Future<void> loadStudents() async {

    if(selectedCourseId == null) return;

    final db = await DatabaseHelper.instance.database;

    final data = await db.query(
      "student_table",
      where: "course_id = ?",
      whereArgs: [selectedCourseId],
    );

    students = data;

    await calculateAttendance();

    setState(() {});
  }

  /// CALCULATE PRESENT / ABSENT
  Future<void> calculateAttendance() async {

    final db = await DatabaseHelper.instance.database;

    presentCount.clear();
    absentCount.clear();

    for(var student in students){

      String studentId = student["student_id"];

      final present = await db.rawQuery(
          "SELECT COUNT(*) as c FROM attendance_table WHERE student_id=? AND status='Present'",
          [studentId]);

      final absent = await db.rawQuery(
          "SELECT COUNT(*) as c FROM attendance_table WHERE student_id=? AND status='Absent'",
          [studentId]);

      presentCount[studentId] = present.first["c"] as int;
      absentCount[studentId] = absent.first["c"] as int;
    }

  }

  /// DATE PICKER
  Future<void> pickDate() async {

    DateTime? picked = await showDatePicker(
      context: context,
      initialDate: selectedDate,
      firstDate: DateTime(2024),
      lastDate: DateTime(2100),
    );

    if(picked != null){
      setState(() {
        selectedDate = picked;
      });
    }

  }

  /// SAVE ATTENDANCE
  Future<void> saveAttendance() async {

    final db = await DatabaseHelper.instance.database;

    String date =
        "${selectedDate.year}-${selectedDate.month}-${selectedDate.day}";

    for(var student in students){

      String studentId = student["student_id"];

      String status = attendance[studentId] ?? "Absent";

      await db.insert("attendance_table", {
        "student_id": studentId,
        "course_id": selectedCourseId,
        "date": date,
        "status": status
      });

    }

    await calculateAttendance();

    setState(() {});

    ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Attendance Saved"))
    );

  }

  /// TILE COLOR BASED ON %
  Color getTileColor(String studentId){

    int present = presentCount[studentId] ?? 0;
    int absent = absentCount[studentId] ?? 0;

    int total = present + absent;

    double percent = total == 0 ? 0 : (present / total) * 100;

    if(percent > 85){
      return Colors.green.shade100;
    }
    else if(percent >= 75){
      return Colors.yellow.shade200;
    }
    else{
      return Colors.red.shade200;
    }

  }

  @override
  Widget build(BuildContext context) {

    return Scaffold(


      body: Column(
        children: [

          const SizedBox(height:10),

          /// COURSE + DATE ROW
          Padding(
            padding: const EdgeInsets.symmetric(horizontal:15),

            child: Row(
              children: [

                Expanded(
                  child: DropdownButtonFormField<String>(

                    hint: const Text("Select Course"),

                    items: courses.map((course){

                      return DropdownMenuItem<String>(
                        value: course["course_id"],
                        child: Text(course["course_name"]),
                      );

                    }).toList(),

                    onChanged: (value){

                      setState(() {
                        selectedCourseId = value;
                      });

                      loadStudents();
                    },

                  ),
                ),

                const SizedBox(width:10),

                ElevatedButton.icon(

                  onPressed: pickDate,

                  icon: const Icon(Icons.calendar_today),

                  label: Text(
                      "${selectedDate.year}-${selectedDate.month}-${selectedDate.day}"
                  ),

                ),

              ],
            ),
          ),

          const Divider(),

          /// STUDENT LIST
          Expanded(

            child: students.isEmpty
                ? const Center(child: Text("No Students"))
                : ListView.builder(

              itemCount: students.length,

              itemBuilder: (context,index){

                final student = students[index];

                String studentId = student["student_id"];
                String name = student["student_name"];

                int present = presentCount[studentId] ?? 0;
                int absent = absentCount[studentId] ?? 0;

                int total = present + absent;

                double percent = total == 0
                    ? 0
                    : (present / total) * 100;

                return Card(

                  color: getTileColor(studentId),

                  margin: const EdgeInsets.symmetric(
                      horizontal:10,
                      vertical:6
                  ),

                  child: ListTile(

                    title: Text(
                      name,
                      style: const TextStyle(
                          fontWeight: FontWeight.bold),
                    ),

                    subtitle: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [

                        Text("ID : $studentId"),

                        Text("Attended : $present"),

                        Text("Absent : $absent"),

                        Text(
                          "Attendance : ${percent.toStringAsFixed(1)}%",
                          style: const TextStyle(
                              fontWeight: FontWeight.bold),
                        ),

                      ],
                    ),

                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [

                        ChoiceChip(

                          label: const Text("Present"),

                          selected:
                          attendance[studentId] == "Present",

                          onSelected: (_){

                            setState(() {
                              attendance[studentId] = "Present";
                            });

                          },

                        ),

                        const SizedBox(width:8),

                        ChoiceChip(

                          label: const Text("Absent"),

                          selected:
                          attendance[studentId] == "Absent",

                          onSelected: (_){

                            setState(() {
                              attendance[studentId] = "Absent";
                            });

                          },

                        ),

                      ],
                    ),

                  ),

                );

              },

            ),

          ),

          /// SAVE BUTTON
          Padding(

            padding: const EdgeInsets.all(12),

            child: ElevatedButton(

              onPressed: saveAttendance,

              style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.symmetric(
                    horizontal:30,
                    vertical:12
                ),
              ),

              child: const Text("Save Attendance"),

            ),

          )

        ],
      ),

    );

  }
}