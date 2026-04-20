import 'package:flutter/material.dart';
import 'package:sqflite/sqflite.dart';
import '../database/database_helper.dart';
import 'assignment_details_page.dart';

class AssignmentsPage extends StatefulWidget {

  final String instructorId;

  const AssignmentsPage({super.key, required this.instructorId});

  @override
  State<AssignmentsPage> createState() => _AssignmentsPageState();
}

class _AssignmentsPageState extends State<AssignmentsPage> {

  List<Map<String,dynamic>> assignments = [];
  List<Map<String,dynamic>> courses = [];

  String? selectedCourse;

  @override
  void initState() {
    super.initState();
    loadCourses();
    loadAssignments();
  }

  /// LOAD COURSES FOR THIS INSTRUCTOR
  Future<void> loadCourses() async {

    final db = await DatabaseHelper.instance.database;

    final data = await db.query(
      "course_table",
      where: "instructor_id=?",
      whereArgs: [widget.instructorId],
    );

    setState(() {
      courses = data;
    });

  }

  /// LOAD ASSIGNMENTS
  Future<void> loadAssignments() async {

    final db = await DatabaseHelper.instance.database;

    final data = await db.rawQuery('''
      SELECT assignment_table.*, course_table.course_name
      FROM assignment_table
      LEFT JOIN course_table
      ON assignment_table.course_id = course_table.course_id
      WHERE course_table.instructor_id = ?
    ''', [widget.instructorId]);

    setState(() {
      assignments = data;
    });

  }

  /// ADD ASSIGNMENT
  void openAddAssignment() {

    final titleController = TextEditingController();
    final descController = TextEditingController();
    final marksController = TextEditingController();

    DateTime dueDate = DateTime.now();

    showDialog(
      context: context,
      builder: (_) => StatefulBuilder(
        builder:(context,setStateDialog){

          return AlertDialog(

            title: const Text("Create Assignment"),

            content: SingleChildScrollView(
              child: Column(
                children: [

                  DropdownButtonFormField<String>(
                    hint: const Text("Select Course"),

                    items: courses.map<DropdownMenuItem<String>>((c){

                      return DropdownMenuItem<String>(
                        value: c["course_id"].toString(),
                        child: Text(c["course_name"].toString()),
                      );

                    }).toList(),

                    onChanged: (v){
                      setStateDialog(() {
                        selectedCourse = v;
                      });
                    },
                  ),

                  TextField(
                    controller: titleController,
                    decoration: const InputDecoration(labelText:"Title"),
                  ),

                  TextField(
                    controller: descController,
                    decoration: const InputDecoration(labelText:"Description"),
                  ),

                  TextField(
                    controller: marksController,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(labelText:"Max Marks"),
                  ),

                  const SizedBox(height:15),

                  ElevatedButton.icon(

                    icon: const Icon(Icons.calendar_today),

                    label: Text(
                      "${dueDate.year}-${dueDate.month.toString().padLeft(2,'0')}-${dueDate.day.toString().padLeft(2,'0')}",
                    ),

                    onPressed: () async {

                      DateTime? picked = await showDatePicker(
                        context: context,
                        initialDate: dueDate,
                        firstDate: DateTime(2024),
                        lastDate: DateTime(2100),
                      );

                      if(picked != null){
                        setStateDialog(() {
                          dueDate = picked;
                        });
                      }

                    },
                  )

                ],
              ),
            ),

            actions: [

              TextButton(
                  onPressed: (){
                    Navigator.pop(context);
                  },
                  child: const Text("Cancel")
              ),

              ElevatedButton(

                child: const Text("Create"),

                onPressed: () async {

                  if(selectedCourse == null ||
                      titleController.text.isEmpty ||
                      marksController.text.isEmpty){
                    return;
                  }

                  final db = await DatabaseHelper.instance.database;

                  List<Map<String,dynamic>> count =
                  await db.rawQuery(
                      "SELECT COUNT(*) as c FROM assignment_table"
                  );

                  int num = (count.first["c"] as int) + 1;

                  String id = "ASN${num.toString().padLeft(2,'0')}";

                  await db.insert("assignment_table", {

                    "assignment_id": id,
                    "course_id": selectedCourse,
                    "title": titleController.text,
                    "description": descController.text,

                    "due_date":
                    "${dueDate.year}-${dueDate.month.toString().padLeft(2,'0')}-${dueDate.day.toString().padLeft(2,'0')}",

                    "max_marks": int.parse(marksController.text)

                  });

                  Navigator.pop(context);

                  loadAssignments();

                },
              )

            ],

          );

        },
      ),
    );

  }

  /// TILE COLOR BASED ON DUE DATE
  Color tileColor(Map assignment){

    try{

      DateTime due =
      DateTime.parse(assignment["due_date"].toString());

      if(DateTime.now().isAfter(due)){
        return Colors.red.shade200;
      }

      return Colors.yellow.shade200;

    }catch(e){

      return Colors.grey.shade200;

    }

  }

  @override
  Widget build(BuildContext context) {

    return Scaffold(

      body: assignments.isEmpty
          ? const Center(child: Text("No Assignments"))
          : ListView.builder(

        itemCount: assignments.length,

        itemBuilder:(context,index){

          final a = assignments[index];

          return Card(

            color: tileColor(a),

            margin: const EdgeInsets.all(10),

            child: ListTile(

              title: Text(a["title"].toString()),

              subtitle: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [

                  Text("Course : ${a["course_name"]}"),
                  Text("Due : ${a["due_date"]}"),

                ],
              ),

              trailing: const Icon(Icons.arrow_forward_ios),

              onTap: () {

                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => AssignmentDetailsPage(
                      assignmentId: a["assignment_id"],
                      courseId: a["course_id"],
                      dueDate: a["due_date"],
                    ),
                  ),
                );

              },

            ),

          );

        },

      ),

      floatingActionButton: FloatingActionButton(
        onPressed: openAddAssignment,
        child: const Icon(Icons.add),
      ),

    );

  }
}