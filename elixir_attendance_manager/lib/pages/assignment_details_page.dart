import 'package:flutter/material.dart';
import 'package:sqflite/sqflite.dart';
import '../database/database_helper.dart';

class AssignmentDetailsPage extends StatefulWidget {
  final String assignmentId;
  final String courseId;
  final String dueDate;

  const AssignmentDetailsPage({
    super.key,
    required this.assignmentId,
    required this.courseId,
    required this.dueDate,
  });

  @override
  State<AssignmentDetailsPage> createState() => _AssignmentDetailsPageState();
}

class _AssignmentDetailsPageState extends State<AssignmentDetailsPage> {

  List<Map<String,dynamic>> students = [];

  Map<String,TextEditingController> markControllers = {};

  String description = "";
  int maxMarks = 0;

  @override
  void initState() {
    super.initState();
    loadAssignment();
    loadStudents();
  }

  /// LOAD ASSIGNMENT INFO
  Future<void> loadAssignment() async {

    final db = await DatabaseHelper.instance.database;

    final data = await db.query(
      "assignment_table",
      where: "assignment_id=?",
      whereArgs: [widget.assignmentId],
    );

    if(data.isNotEmpty){

      setState(() {

        description =
            (data.first["description"] ?? "").toString();

        maxMarks =
            int.tryParse(data.first["max_marks"].toString()) ?? 0;

      });

    }

  }

  /// LOAD STUDENTS OF COURSE
  Future<void> loadStudents() async {

    final db = await DatabaseHelper.instance.database;

    final data = await db.query(
      "student_table",
      where: "course_id=?",
      whereArgs: [widget.courseId],
    );

    students = data;

    for(var student in students){

      String studentId = student["student_id"].toString();

      final sub = await db.query(
        "submission_table",
        where: "assignment_id=? AND student_id=?",
        whereArgs: [widget.assignmentId,studentId],
      );

      if(sub.isNotEmpty){

        int mark =
            int.tryParse(sub.first["marks"].toString()) ?? 0;

        markControllers[studentId] =
            TextEditingController(text: mark.toString());

      }else{

        markControllers[studentId] =
            TextEditingController();

      }

    }

    setState(() {});

  }

  /// SAVE ALL MARKS
  Future<void> saveMarks() async {

    final db = await DatabaseHelper.instance.database;

    for(var student in students){

      String studentId = student["student_id"].toString();

      String text =
          markControllers[studentId]?.text ?? "";

      if(text.isEmpty) continue;

      int mark = int.parse(text);

      final sub = await db.query(
        "submission_table",
        where: "assignment_id=? AND student_id=?",
        whereArgs: [widget.assignmentId,studentId],
      );

      if(sub.isEmpty){

        await db.insert("submission_table",{

          "assignment_id":widget.assignmentId,
          "student_id":studentId,
          "submitted":1,
          "marks":mark,
          "submission_date":
          DateTime.now().toIso8601String()

        });

      }else{

        await db.update(
          "submission_table",
          {"marks":mark},
          where:"assignment_id=? AND student_id=?",
          whereArgs:[widget.assignmentId,studentId],
        );

      }

    }

    ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Marks Saved Successfully"))
    );

    setState(() {});
  }

  /// TILE COLOR
  Color tileColor(String studentId){

    String mark = markControllers[studentId]?.text ?? "";

    if(mark.isNotEmpty){
      return Colors.green.shade200;
    }

    return Colors.red.shade200;
  }

  @override
  Widget build(BuildContext context) {

    return Scaffold(

      appBar: AppBar(
        title: const Text("Assignment Details"),
      ),

      body: Column(

        children: [

          /// ASSIGNMENT INFO CARD
          Container(

            width: double.infinity,
            padding: const EdgeInsets.all(15),
            color: Colors.grey.shade200,

            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [

                const Text(
                  "Description",
                  style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 16
                  ),
                ),

                const SizedBox(height:5),

                Text(description),

                const SizedBox(height:10),

                Text("Due Date : ${widget.dueDate}"),

                Text("Max Marks : $maxMarks"),

              ],
            ),
          ),

          const SizedBox(height:10),

          /// STUDENTS LIST
          Expanded(

            child: students.isEmpty
                ? const Center(child: Text("No Students"))
                : ListView.builder(

              itemCount: students.length,

              itemBuilder:(context,index){

                final student = students[index];

                String studentId =
                student["student_id"].toString();

                String name =
                student["student_name"].toString();

                return Card(

                  color: tileColor(studentId),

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

                        if(markControllers[studentId]!
                            .text
                            .isNotEmpty)

                          Text(
                            "Marks : ${markControllers[studentId]!.text} / $maxMarks",
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                            ),
                          ),

                      ],
                    ),

                    trailing: SizedBox(

                      width:80,

                      child: TextField(

                        controller:
                        markControllers[studentId],

                        keyboardType:
                        TextInputType.number,

                        decoration:
                        const InputDecoration(
                          labelText:"Marks",
                        ),

                      ),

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

              onPressed: saveMarks,

              style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.symmetric(
                    horizontal:30,
                    vertical:12
                ),
              ),

              child: const Text("Save Marks"),

            ),

          )

        ],

      ),

    );

  }

}