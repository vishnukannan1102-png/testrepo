import 'package:flutter/material.dart';
import '../database/database_helper.dart';

class OfficeStudentsPage extends StatefulWidget {
  const OfficeStudentsPage({super.key});

  @override
  State<OfficeStudentsPage> createState() => _OfficeStudentsPageState();
}

class _OfficeStudentsPageState extends State<OfficeStudentsPage> {
  List<Map<String, dynamic>> students = [];
  List<Map<String, dynamic>> courses = [];

  String? selectedCourseId;

  @override
  void initState() {
    super.initState();
    loadStudents();
    loadCourses();
  }

  Future<void> loadStudents() async {
    final db = await DatabaseHelper.instance.database;
    final data = await db.query("student_table");
    setState(() {
      students = data;
    });
  }

  Future<void> loadCourses() async {
    final db = await DatabaseHelper.instance.database;
    final data = await db.query("course_table");
    setState(() {
      courses = data;
    });
  }

  String getCourseName(String id) {
    final course = courses.firstWhere(
          (e) => e["course_id"] == id,
      orElse: () => {},
    );
    return course["course_name"] ?? "Unknown";
  }

  String formatDate(DateTime date) {
    return "${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}";
  }

  String generateStudentId(int num) {
    return "EST${num.toString().padLeft(2, '0')}";
  }

  // ================= ADD STUDENT =================
  Future<void> addStudent() async {
    final nameController = TextEditingController();
    final phoneController = TextEditingController();
    final addressController = TextEditingController();

    DateTime dob = DateTime(2005, 1, 1);
    DateTime joinedDate = DateTime.now();

    selectedCourseId = null;

    await showDialog(
      context: context,
      builder: (_) => StatefulBuilder(
        builder: (context, setStateDialog) {
          return AlertDialog(
            title: const Text("Add Student"),
            content: SingleChildScrollView(
              child: Column(
                children: [
                  TextField(
                    controller: nameController,
                    decoration: const InputDecoration(labelText: "Student Name"),
                  ),
                  const SizedBox(height: 10),
                  TextField(
                    controller: phoneController,
                    keyboardType: TextInputType.phone,
                    decoration: const InputDecoration(labelText: "Phone"),
                  ),
                  const SizedBox(height: 10),
                  TextField(
                    controller: addressController,
                    decoration: const InputDecoration(labelText: "Address"),
                  ),
                  const SizedBox(height: 10),

                  /// Course Dropdown
                  DropdownButtonFormField<String>(
                    value: selectedCourseId,
                    decoration: const InputDecoration(labelText: "Select Course"),
                    items: courses.map((course) {
                      return DropdownMenuItem<String>(
                        value: course["course_id"],
                        child: Text(course["course_name"]),
                      );
                    }).toList(),
                    onChanged: (value) {
                      setStateDialog(() {
                        selectedCourseId = value;
                      });
                    },
                  ),

                  const SizedBox(height: 10),

                  /// DOB
                  Row(
                    children: [
                      const Expanded(child: Text("DOB")),
                      TextButton(
                        onPressed: () async {
                          final picked = await showDatePicker(
                            context: context,
                            initialDate: dob,
                            firstDate: DateTime(1990),
                            lastDate: DateTime.now(),
                          );
                          if (picked != null) {
                            setStateDialog(() => dob = picked);
                          }
                        },
                        child: Text(formatDate(dob)),
                      ),
                    ],
                  ),

                  /// Joined Date
                  Row(
                    children: [
                      const Expanded(child: Text("Joined Date")),
                      TextButton(
                        onPressed: () async {
                          final picked = await showDatePicker(
                            context: context,
                            initialDate: joinedDate,
                            firstDate: DateTime(2000),
                            lastDate: DateTime.now(),
                          );
                          if (picked != null) {
                            setStateDialog(() => joinedDate = picked);
                          }
                        },
                        child: Text(formatDate(joinedDate)),
                      ),
                    ],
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
                      phoneController.text.trim().isEmpty ||
                      addressController.text.trim().isEmpty ||
                      selectedCourseId == null) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text("Fill all fields")),
                    );
                    return;
                  }

                  final db = await DatabaseHelper.instance.database;

                  final count = await db.rawQuery(
                    "SELECT COUNT(*) as c FROM student_table",
                  );

                  final int num = ((count.first["c"] as int?) ?? 0) + 1;
                  final String studentID = generateStudentId(num);

                  /// Insert student
                  await db.insert("student_table", {
                    "student_id": studentID,
                    "student_name": nameController.text.trim(),
                    "course_id": selectedCourseId,
                    "phone_num": phoneController.text.trim(),
                    "address": addressController.text.trim(),
                    "dob": formatDate(dob),
                    "date_joined": formatDate(joinedDate),
                    "profileImage": "",
                  });

                  /// Insert login
                  await db.insert("user_table", {
                    "user_id": studentID,
                    "phone_number": phoneController.text.trim(),
                    "password": "stud",
                    "type_of_user": "s",
                  });

                  Navigator.pop(context);
                  loadStudents();

                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text("Student $studentID added")),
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

  // ================= EDIT =================
  Future<void> editStudent(Map student) async {
    final nameController =
    TextEditingController(text: student["student_name"]);
    final phoneController =
    TextEditingController(text: student["phone_num"]);
    final addressController =
    TextEditingController(text: student["address"]);

    DateTime dob =
        DateTime.tryParse(student["dob"] ?? "") ?? DateTime(2005, 1, 1);
    DateTime joinedDate =
        DateTime.tryParse(student["date_joined"] ?? "") ?? DateTime.now();

    selectedCourseId = student["course_id"];

    await showDialog(
      context: context,
      builder: (_) => StatefulBuilder(
        builder: (context, setStateDialog) {
          return AlertDialog(
            title: const Text("Edit Student"),
            content: SingleChildScrollView(
              child: Column(
                children: [
                  TextField(
                    controller: nameController,
                    decoration: const InputDecoration(labelText: "Student Name"),
                  ),
                  const SizedBox(height: 10),
                  TextField(
                    controller: phoneController,
                    decoration: const InputDecoration(labelText: "Phone"),
                  ),
                  const SizedBox(height: 10),
                  TextField(
                    controller: addressController,
                    decoration: const InputDecoration(labelText: "Address"),
                  ),
                  const SizedBox(height: 10),

                  DropdownButtonFormField<String>(
                    value: selectedCourseId,
                    decoration: const InputDecoration(labelText: "Select Course"),
                    items: courses.map((course) {
                      return DropdownMenuItem<String>(
                        value: course["course_id"],
                        child: Text(course["course_name"]),
                      );
                    }).toList(),
                    onChanged: (value) {
                      setStateDialog(() {
                        selectedCourseId = value;
                      });
                    },
                  ),

                  const SizedBox(height: 10),

                  Row(
                    children: [
                      const Expanded(child: Text("DOB")),
                      TextButton(
                        onPressed: () async {
                          final picked = await showDatePicker(
                            context: context,
                            initialDate: dob,
                            firstDate: DateTime(1990),
                            lastDate: DateTime.now(),
                          );
                          if (picked != null) {
                            setStateDialog(() => dob = picked);
                          }
                        },
                        child: Text(formatDate(dob)),
                      ),
                    ],
                  ),

                  Row(
                    children: [
                      const Expanded(child: Text("Joined Date")),
                      TextButton(
                        onPressed: () async {
                          final picked = await showDatePicker(
                            context: context,
                            initialDate: joinedDate,
                            firstDate: DateTime(2000),
                            lastDate: DateTime.now(),
                          );
                          if (picked != null) {
                            setStateDialog(() => joinedDate = picked);
                          }
                        },
                        child: Text(formatDate(joinedDate)),
                      ),
                    ],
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
                  final db = await DatabaseHelper.instance.database;

                  await db.update(
                    "student_table",
                    {
                      "student_name": nameController.text.trim(),
                      "course_id": selectedCourseId,
                      "phone_num": phoneController.text.trim(),
                      "address": addressController.text.trim(),
                      "dob": formatDate(dob),
                      "date_joined": formatDate(joinedDate),
                    },
                    where: "student_id=?",
                    whereArgs: [student["student_id"]],
                  );

                  await db.update(
                    "user_table",
                    {
                      "phone_number": phoneController.text.trim(),
                    },
                    where: "user_id=?",
                    whereArgs: [student["student_id"]],
                  );

                  Navigator.pop(context);
                  loadStudents();

                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text("Student updated")),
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
  Future<void> deleteStudent(String id) async {
    final db = await DatabaseHelper.instance.database;

    await db.delete("student_table",
        where: "student_id=?", whereArgs: [id]);

    await db.delete("user_table",
        where: "user_id=?", whereArgs: [id]);

    loadStudents();
  }

  // ================= UI =================
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Students"),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: addStudent,
        child: const Icon(Icons.add),
      ),
      body: students.isEmpty
          ? const Center(child: Text("No students found"))
          : ListView.builder(
        itemCount: students.length,
        itemBuilder: (context, index) {
          final student = students[index];

          return Card(
            margin: const EdgeInsets.all(10),
            child: ListTile(
              title: Text(
                student["student_name"],
                style:
                const TextStyle(fontWeight: FontWeight.bold),
              ),
              subtitle: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text("ID : ${student["student_id"]}"),
                  Text(
                      "Course : ${getCourseName(student["course_id"])}"),
                  Text("Phone : ${student["phone_num"]}"),
                  Text("Joined : ${student["date_joined"]}"),
                ],
              ),
              trailing: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  IconButton(
                    icon:
                    const Icon(Icons.edit, color: Colors.blue),
                    onPressed: () {
                      editStudent(student);
                    },
                  ),
                  IconButton(
                    icon:
                    const Icon(Icons.delete, color: Colors.red),
                    onPressed: () {
                      deleteStudent(student["student_id"]);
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