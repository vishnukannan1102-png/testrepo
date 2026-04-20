import 'package:flutter/material.dart';
import 'package:sqflite/sqflite.dart';
import '../database/database_helper.dart';

class InstructorsPage extends StatefulWidget {
  const InstructorsPage({super.key});

  @override
  State<InstructorsPage> createState() => _InstructorsPageState();
}

class _InstructorsPageState extends State<InstructorsPage> {
  List<Map<String, dynamic>> instructors = [];

  @override
  void initState() {
    super.initState();
    loadInstructors();
  }

  Future<void> loadInstructors() async {
    final db = await DatabaseHelper.instance.database;
    final data = await db.query("instructor_tb");
    setState(() {
      instructors = data;
    });
  }

  Future<double> getAttendance(String instructorId) async {
    final db = await DatabaseHelper.instance.database;

    final present = await db.rawQuery(
      "SELECT COUNT(*) as c FROM instructor_attendance_tb WHERE instructor_id=? AND status='Present'",
      [instructorId],
    );

    final absent = await db.rawQuery(
      "SELECT COUNT(*) as c FROM instructor_attendance_tb WHERE instructor_id=? AND status='Absent'",
      [instructorId],
    );

    final int p = (present.first["c"] as int?) ?? 0;
    final int a = (absent.first["c"] as int?) ?? 0;
    final int total = p + a;

    if (total == 0) return 0;
    return (p / total) * 100;
  }

  String formatDate(DateTime date) {
    return "${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}";
  }

  Future<void> addInstructor() async {
    final nameController = TextEditingController();
    final phoneController = TextEditingController();
    final emailController = TextEditingController();
    final ageController = TextEditingController();

    DateTime dob = DateTime(2000, 1, 1);
    DateTime joinedDate = DateTime.now();

    await showDialog(
      context: context,
      builder: (_) => StatefulBuilder(
        builder: (context, setStateDialog) {
          return AlertDialog(
            title: const Text("Add Instructor"),
            content: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextField(
                    controller: nameController,
                    decoration: const InputDecoration(labelText: "Name"),
                  ),
                  const SizedBox(height: 10),
                  TextField(
                    controller: phoneController,
                    keyboardType: TextInputType.phone,
                    decoration: const InputDecoration(labelText: "Phone Number"),
                  ),
                  const SizedBox(height: 10),
                  TextField(
                    controller: emailController,
                    keyboardType: TextInputType.emailAddress,
                    decoration: const InputDecoration(labelText: "Email"),
                  ),
                  const SizedBox(height: 10),
                  TextField(
                    controller: ageController,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(labelText: "Age"),
                  ),
                  const SizedBox(height: 14),

                  // DOB
                  Row(
                    children: [
                      const Expanded(
                        child: Text("Date of Birth",
                            style: TextStyle(fontWeight: FontWeight.w500)),
                      ),
                      TextButton.icon(
                        onPressed: () async {
                          final picked = await showDatePicker(
                            context: context,
                            initialDate: dob,
                            firstDate: DateTime(1960),
                            lastDate: DateTime.now(),
                          );
                          if (picked != null) {
                            setStateDialog(() => dob = picked);
                          }
                        },
                        icon: const Icon(Icons.calendar_month),
                        label: Text(formatDate(dob)),
                      ),
                    ],
                  ),

                  // Joined Date
                  Row(
                    children: [
                      const Expanded(
                        child: Text("Joined Date",
                            style: TextStyle(fontWeight: FontWeight.w500)),
                      ),
                      TextButton.icon(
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
                        icon: const Icon(Icons.calendar_today),
                        label: Text(formatDate(joinedDate)),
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
                      emailController.text.trim().isEmpty ||
                      ageController.text.trim().isEmpty) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text("Please fill all fields")),
                    );
                    return;
                  }

                  final db = await DatabaseHelper.instance.database;

                  // 🔹 Generate Instructor ID
                  final count = await db.rawQuery(
                    "SELECT COUNT(*) as c FROM instructor_tb",
                  );

                  final int num = ((count.first["c"] as int?) ?? 0) + 1;
                  final String instructorID =
                      "EIID${num.toString().padLeft(2, '0')}";

                  // 🔹 Insert into instructor_tb
                  await db.insert(
                    "instructor_tb",
                    {
                      "instructor_id": instructorID,
                      "instructor_name": nameController.text.trim(),
                      "phone": phoneController.text.trim(),
                      "email": emailController.text.trim(),
                      "age": int.parse(ageController.text.trim()),
                      "dob": formatDate(dob),
                      "joined_date": formatDate(joinedDate),
                    },
                  );

                  // 🔥 Insert into user_table (LOGIN CREATION)
                  await db.insert(
                    "user_table",
                    {
                      "user_id": instructorID,
                      "phone_number": phoneController.text.trim(),
                      "password": "admin", // default password
                      "type_of_user": "i",
                    },
                  );

                  Navigator.pop(context);
                  loadInstructors();

                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(
                          "Instructor $instructorID added with login (pass: admin)"),
                    ),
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

  Future<void> deleteInstructor(String id) async {
    final db = await DatabaseHelper.instance.database;

    await db.delete(
      "instructor_tb",
      where: "instructor_id=?",
      whereArgs: [id],
    );

    loadInstructors();
  }

  Future<void> editInstructor(Map instructor) async {
    final nameController =
    TextEditingController(text: (instructor["instructor_name"] ?? "").toString());
    final phoneController =
    TextEditingController(text: (instructor["phone"] ?? "").toString());
    final emailController =
    TextEditingController(text: (instructor["email"] ?? "").toString());
    final ageController =
    TextEditingController(text: (instructor["age"] ?? "").toString());

    DateTime dob = DateTime.tryParse((instructor["dob"] ?? "").toString()) ??
        DateTime(2000, 1, 1);
    DateTime joinedDate =
        DateTime.tryParse((instructor["joined_date"] ?? "").toString()) ??
            DateTime.now();

    await showDialog(
      context: context,
      builder: (_) => StatefulBuilder(
        builder: (context, setStateDialog) {
          return AlertDialog(
            title: const Text("Edit Instructor"),
            content: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextField(
                    controller: nameController,
                    decoration: const InputDecoration(labelText: "Name"),
                  ),
                  const SizedBox(height: 10),
                  TextField(
                    controller: phoneController,
                    keyboardType: TextInputType.phone,
                    decoration: const InputDecoration(labelText: "Phone Number"),
                  ),
                  const SizedBox(height: 10),
                  TextField(
                    controller: emailController,
                    keyboardType: TextInputType.emailAddress,
                    decoration: const InputDecoration(labelText: "Email"),
                  ),
                  const SizedBox(height: 10),
                  TextField(
                    controller: ageController,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(labelText: "Age"),
                  ),
                  const SizedBox(height: 14),
                  Row(
                    children: [
                      const Expanded(
                        child: Text(
                          "Date of Birth",
                          style: TextStyle(fontWeight: FontWeight.w500),
                        ),
                      ),
                      TextButton.icon(
                        onPressed: () async {
                          final picked = await showDatePicker(
                            context: context,
                            initialDate: dob,
                            firstDate: DateTime(1960),
                            lastDate: DateTime.now(),
                          );
                          if (picked != null) {
                            setStateDialog(() {
                              dob = picked;
                            });
                          }
                        },
                        icon: const Icon(Icons.calendar_month),
                        label: Text(formatDate(dob)),
                      ),
                    ],
                  ),
                  Row(
                    children: [
                      const Expanded(
                        child: Text(
                          "Joined Date",
                          style: TextStyle(fontWeight: FontWeight.w500),
                        ),
                      ),
                      TextButton.icon(
                        onPressed: () async {
                          final picked = await showDatePicker(
                            context: context,
                            initialDate: joinedDate,
                            firstDate: DateTime(2000),
                            lastDate: DateTime.now(),
                          );
                          if (picked != null) {
                            setStateDialog(() {
                              joinedDate = picked;
                            });
                          }
                        },
                        icon: const Icon(Icons.calendar_today),
                        label: Text(formatDate(joinedDate)),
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
                      emailController.text.trim().isEmpty ||
                      ageController.text.trim().isEmpty) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text("Please fill all fields")),
                    );
                    return;
                  }

                  final db = await DatabaseHelper.instance.database;

                  await db.update(
                    "instructor_tb",
                    {
                      "instructor_name": nameController.text.trim(),
                      "phone": phoneController.text.trim(),
                      "email": emailController.text.trim(),
                      "age": int.parse(ageController.text.trim()),
                      "dob": formatDate(dob),
                      "joined_date": formatDate(joinedDate),
                    },
                    where: "instructor_id=?",
                    whereArgs: [instructor["instructor_id"]],
                  );

                  Navigator.pop(context);
                  loadInstructors();

                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text("Instructor updated successfully")),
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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Instructors"),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: addInstructor,
        child: const Icon(Icons.add),
      ),
      body: instructors.isEmpty
          ? const Center(child: Text("No instructors found"))
          : ListView.builder(
        itemCount: instructors.length,
        itemBuilder: (context, index) {
          final inst = instructors[index];

          return FutureBuilder<double>(
            future: getAttendance((inst["instructor_id"] ?? "").toString()),
            builder: (context, snapshot) {
              final double percent = snapshot.data ?? 0;

              return Card(
                margin: const EdgeInsets.all(10),
                child: ListTile(
                  title: Text(
                    (inst["instructor_name"] ?? "").toString(),
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                  subtitle: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text("ID : ${(inst["instructor_id"] ?? "").toString()}"),
                      Text("Phone : ${(inst["phone"] ?? "").toString()}"),
                      Text("Email : ${(inst["email"] ?? "").toString()}"),
                      Text("Age : ${(inst["age"] ?? "").toString()}"),
                      Text("DOB : ${(inst["dob"] ?? "").toString()}"),
                      Text("Joined : ${(inst["joined_date"] ?? "").toString()}"),
                    ],
                  ),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      IconButton(
                        icon: const Icon(Icons.edit, color: Colors.blue),
                        onPressed: () {
                          editInstructor(inst);
                        },
                      ),
                      IconButton(
                        icon: const Icon(Icons.delete, color: Colors.red),
                        onPressed: () {
                          deleteInstructor(
                            (inst["instructor_id"] ?? "").toString(),
                          );
                        },
                      ),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}