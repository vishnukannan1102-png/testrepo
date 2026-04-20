import 'package:flutter/material.dart';
import '../database/database_helper.dart';

class CoursesPage extends StatefulWidget {
  const CoursesPage({super.key});

  @override
  State<CoursesPage> createState() => _CoursesPageState();
}

class _CoursesPageState extends State<CoursesPage> {
  List<Map<String, dynamic>> courses = [];
  List<Map<String, dynamic>> instructors = [];

  String? selectedInstructorId;

  @override
  void initState() {
    super.initState();
    loadCourses();
    loadInstructors();
  }

  Future<void> loadCourses() async {
    final db = await DatabaseHelper.instance.database;
    final data = await db.query("course_table");
    setState(() {
      courses = data;
    });
  }

  Future<void> loadInstructors() async {
    final db = await DatabaseHelper.instance.database;
    final data = await db.query("instructor_tb");
    setState(() {
      instructors = data;
    });
  }

  String getInstructorName(String id) {
    final inst = instructors.firstWhere(
          (e) => e["instructor_id"] == id,
      orElse: () => {},
    );
    return inst["instructor_name"] ?? "Unknown";
  }

  String generateCourseId(int num) {
    return "EC${num.toString().padLeft(2, '0')}";
  }

  // ================= ADD COURSE =================
  Future<void> addCourse() async {
    final nameController = TextEditingController();
    final feesController = TextEditingController();
    selectedInstructorId = null;

    await showDialog(
      context: context,
      builder: (_) => StatefulBuilder(
        builder: (context, setStateDialog) {
          return AlertDialog(
            title: const Text("Add Course"),
            content: SingleChildScrollView(
              child: Column(
                children: [
                  TextField(
                    controller: nameController,
                    decoration:
                    const InputDecoration(labelText: "Course Name"),
                  ),
                  const SizedBox(height: 10),

                  DropdownButtonFormField<String>(
                    value: selectedInstructorId,
                    decoration: const InputDecoration(
                        labelText: "Select Instructor"),
                    items: instructors.map((inst) {
                      return DropdownMenuItem<String>(
                        value: inst["instructor_id"],
                        child: Text(inst["instructor_name"]),
                      );
                    }).toList(),
                    onChanged: (value) {
                      setStateDialog(() {
                        selectedInstructorId = value;
                      });
                    },
                  ),

                  const SizedBox(height: 10),

                  TextField(
                    controller: feesController,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(labelText: "Fees"),
                  ),
                ],
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text("Cancel"),
              ),
              ElevatedButton(
                onPressed: () async {
                  if (nameController.text.trim().isEmpty ||
                      selectedInstructorId == null ||
                      feesController.text.trim().isEmpty) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text("Fill all fields")),
                    );
                    return;
                  }

                  final db = await DatabaseHelper.instance.database;

                  final count = await db.rawQuery(
                    "SELECT COUNT(*) as c FROM course_table",
                  );

                  final int num = ((count.first["c"] as int?) ?? 0) + 1;
                  final String courseID = generateCourseId(num);

                  await db.insert("course_table", {
                    "course_id": courseID,
                    "course_name": nameController.text.trim(),
                    "instructor_id": selectedInstructorId,
                    "fees": double.parse(feesController.text.trim()),
                  });

                  Navigator.pop(context);
                  loadCourses();

                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text("Course $courseID added")),
                  );
                },
                child: const Text("Add"),
              ),
            ],
          );
        },
      ),
    );
  }

  // ================= EDIT COURSE =================
  Future<void> editCourse(Map course) async {
    final nameController =
    TextEditingController(text: course["course_name"]);
    final feesController =
    TextEditingController(text: course["fees"].toString());

    selectedInstructorId = course["instructor_id"];

    await showDialog(
      context: context,
      builder: (_) => StatefulBuilder(
        builder: (context, setStateDialog) {
          return AlertDialog(
            title: const Text("Edit Course"),
            content: SingleChildScrollView(
              child: Column(
                children: [
                  TextField(
                    controller: nameController,
                    decoration:
                    const InputDecoration(labelText: "Course Name"),
                  ),
                  const SizedBox(height: 10),

                  DropdownButtonFormField<String>(
                    value: selectedInstructorId,
                    decoration: const InputDecoration(
                        labelText: "Select Instructor"),
                    items: instructors.map((inst) {
                      return DropdownMenuItem<String>(
                        value: inst["instructor_id"],
                        child: Text(inst["instructor_name"]),
                      );
                    }).toList(),
                    onChanged: (value) {
                      setStateDialog(() {
                        selectedInstructorId = value;
                      });
                    },
                  ),

                  const SizedBox(height: 10),

                  TextField(
                    controller: feesController,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(labelText: "Fees"),
                  ),
                ],
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text("Cancel"),
              ),
              ElevatedButton(
                onPressed: () async {
                  if (nameController.text.trim().isEmpty ||
                      selectedInstructorId == null ||
                      feesController.text.trim().isEmpty) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text("Fill all fields")),
                    );
                    return;
                  }

                  final db = await DatabaseHelper.instance.database;

                  await db.update(
                    "course_table",
                    {
                      "course_name": nameController.text.trim(),
                      "instructor_id": selectedInstructorId,
                      "fees": double.parse(feesController.text.trim()),
                    },
                    where: "course_id=?",
                    whereArgs: [course["course_id"]],
                  );

                  Navigator.pop(context);
                  loadCourses();

                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text("Course updated")),
                  );
                },
                child: const Text("Update"),
              ),
            ],
          );
        },
      ),
    );
  }

  // ================= DELETE =================
  Future<void> deleteCourse(String id) async {
    final db = await DatabaseHelper.instance.database;

    await db.delete(
      "course_table",
      where: "course_id=?",
      whereArgs: [id],
    );

    loadCourses();
  }

  // ================= UI =================
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Courses"),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: addCourse,
        child: const Icon(Icons.add),
      ),
      body: courses.isEmpty
          ? const Center(child: Text("No courses found"))
          : ListView.builder(
        itemCount: courses.length,
        itemBuilder: (context, index) {
          final course = courses[index];

          return Card(
            margin: const EdgeInsets.all(10),
            child: ListTile(
              title: Text(
                course["course_name"],
                style:
                const TextStyle(fontWeight: FontWeight.bold),
              ),
              subtitle: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text("ID : ${course["course_id"]}"),
                  Text(
                    "Instructor : ${getInstructorName(course["instructor_id"])}",
                  ),
                  Text("Fees : ₹${course["fees"]}"),
                ],
              ),
              trailing: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  IconButton(
                    icon: const Icon(Icons.edit,
                        color: Colors.blue),
                    onPressed: () {
                      editCourse(course);
                    },
                  ),
                  IconButton(
                    icon: const Icon(Icons.delete,
                        color: Colors.red),
                    onPressed: () {
                      deleteCourse(course["course_id"]);
                    },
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