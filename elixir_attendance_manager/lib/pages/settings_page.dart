import 'package:flutter/material.dart';
import 'package:sqflite/sqflite.dart';
import '../database/database_helper.dart';

class SettingsPage extends StatefulWidget {
  const SettingsPage({super.key});

  @override
  State<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends State<SettingsPage> {

  List<Map<String,dynamic>> students = [];
  List<Map<String,dynamic>> instructors = [];
  List<Map<String,dynamic>> courses = [];

  bool showStudents = false;
  bool showInstructors = false;
  bool showCourses = false;

  @override
  void initState() {
    super.initState();
    loadData();
  }

  Future<void> loadData() async {

    final db = await DatabaseHelper.instance.database;

    final s = await db.rawQuery('''
    SELECT student_table.*,course_table.course_name
    FROM student_table
    LEFT JOIN course_table
    ON student_table.course_id = course_table.course_id
    ''');

    final i = await db.query("instructor_tb");

    final c = await db.rawQuery('''
    SELECT course_table.*,instructor_tb.instructor_name
    FROM course_table
    LEFT JOIN instructor_tb
    ON course_table.instructor_id = instructor_tb.instructor_id
    ''');

    setState(() {
      students = s;
      instructors = i;
      courses = c;
    });

  }

  /// ---------------- ADD MENU ----------------

  void showAddMenu(){

    showModalBottomSheet(
      context: context,
      builder: (_) => Column(
        mainAxisSize: MainAxisSize.min,
        children: [

          ListTile(
            leading: const Icon(Icons.person_add),
            title: const Text("Add Student"),
            onTap: (){
              Navigator.pop(context);
              openAddStudentForm();
            },
          ),

          ListTile(
            leading: const Icon(Icons.school),
            title: const Text("Add Instructor"),
            onTap: (){
              Navigator.pop(context);
              openAddInstructorForm();
            },
          ),

          ListTile(
            leading: const Icon(Icons.menu_book),
            title: const Text("Add Course"),
            onTap: (){
              Navigator.pop(context);
              openAddCourseForm();
            },
          ),

        ],
      ),
    );
  }

  /// ---------------- ADD STUDENT ----------------

  void openAddStudentForm() async {

    final db = await DatabaseHelper.instance.database;

    final nameController = TextEditingController();
    final phoneController = TextEditingController();
    final addressController = TextEditingController();

    List<Map<String,dynamic>> courseList =
    await db.query("course_table");

    String? selectedCourse;

    DateTime dob = DateTime(2000);

    showDialog(
      context: context,
      builder: (_) => StatefulBuilder(
        builder:(context,setStateDialog){

          return AlertDialog(

            title: const Text("Add Student"),

            content: SingleChildScrollView(
              child: Column(
                children: [

                  TextField(
                    controller: nameController,
                    decoration: const InputDecoration(labelText:"Name"),
                  ),

                  TextField(
                    controller: phoneController,
                    decoration: const InputDecoration(labelText:"Phone"),
                  ),

                  TextField(
                    controller: addressController,
                    decoration: const InputDecoration(labelText:"Address"),
                  ),

                  const SizedBox(height:10),

                  DropdownButtonFormField<String>(

                    hint: const Text("Select Course"),

                    items: courseList.map((c){
                      return DropdownMenuItem<String>(
                        value: c["course_id"],
                        child: Text(c["course_name"]),
                      );
                    }).toList(),

                    onChanged:(v){
                      selectedCourse = v;
                    },

                  ),

                  const SizedBox(height:10),

                  ElevatedButton.icon(

                    icon: const Icon(Icons.calendar_today),

                    label: Text(
                        "${dob.year}-${dob.month}-${dob.day}"
                    ),

                    onPressed: () async {

                      DateTime? picked =
                      await showDatePicker(
                        context: context,
                        initialDate: dob,
                        firstDate: DateTime(1980),
                        lastDate: DateTime.now(),
                      );

                      if(picked != null){
                        setStateDialog(() {
                          dob = picked;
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
                child: const Text("Cancel"),
              ),

              ElevatedButton(

                child: const Text("Add"),

                onPressed: () async {

                  List<Map<String,dynamic>> count =
                  await db.rawQuery(
                      "SELECT COUNT(*) as c FROM student_table"
                  );

                  int num = (count.first["c"] as int) + 1;

                  String id =
                      "EST${num.toString().padLeft(2,'0')}";

                  await db.insert("student_table",{

                    "student_id":id,
                    "student_name":nameController.text,
                    "course_id":selectedCourse,
                    "phone_num":phoneController.text,
                    "address":addressController.text,
                    "dob":"${dob.year}-${dob.month}-${dob.day}",
                    "date_joined":
                    DateTime.now().toString().split(" ")[0],
                    "profileImage":""

                  });

                  Navigator.pop(context);

                  loadData();

                },

              )

            ],

          );

        },
      ),
    );
  }

  /// ---------------- EDIT STUDENT ----------------

  void editStudent(Map student) async {

    final db = await DatabaseHelper.instance.database;

    final nameController =
    TextEditingController(text: student["student_name"]);

    final phoneController =
    TextEditingController(text: student["phone_num"]);

    final addressController =
    TextEditingController(text: student["address"]);

    List<Map<String,dynamic>> courseList =
    await db.query("course_table");

    String? selectedCourse = student["course_id"];

    DateTime dob = DateTime.parse(student["dob"]);

    showDialog(
      context: context,
      builder: (_) => StatefulBuilder(
        builder:(context,setStateDialog){

          return AlertDialog(

            title: const Text("Edit Student"),

            content: SingleChildScrollView(
              child: Column(
                children: [

                  TextField(
                    controller: nameController,
                    decoration: const InputDecoration(labelText:"Name"),
                  ),

                  TextField(
                    controller: phoneController,
                    decoration: const InputDecoration(labelText:"Phone"),
                  ),

                  TextField(
                    controller: addressController,
                    decoration: const InputDecoration(labelText:"Address"),
                  ),

                  DropdownButtonFormField<String>(

                    value: selectedCourse,

                    items: courseList.map((c){
                      return DropdownMenuItem<String>(
                        value: c["course_id"],
                        child: Text(c["course_name"]),
                      );
                    }).toList(),

                    onChanged:(v){
                      setStateDialog(() {
                        selectedCourse = v;
                      });
                    },

                  ),

                  const SizedBox(height:10),

                  ElevatedButton.icon(

                    icon: const Icon(Icons.calendar_today),

                    label: Text(
                        "${dob.year}-${dob.month}-${dob.day}"
                    ),

                    onPressed: () async {

                      DateTime? picked =
                      await showDatePicker(
                        context: context,
                        initialDate: dob,
                        firstDate: DateTime(1980),
                        lastDate: DateTime.now(),
                      );

                      if(picked != null){
                        setStateDialog(() {
                          dob = picked;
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
                child: const Text("Cancel"),
              ),

              ElevatedButton(

                child: const Text("Update"),

                onPressed: () async {

                  await db.update(
                    "student_table",
                    {
                      "student_name":nameController.text,
                      "phone_num":phoneController.text,
                      "address":addressController.text,
                      "course_id":selectedCourse,
                      "dob":"${dob.year}-${dob.month}-${dob.day}"
                    },
                    where:"student_id=?",
                    whereArgs:[student["student_id"]],
                  );

                  Navigator.pop(context);

                  loadData();

                },

              )

            ],

          );

        },
      ),
    );

  }

  /// ---------------- ADD INSTRUCTOR ----------------

  void openAddInstructorForm(){

    final nameController = TextEditingController();
    final phoneController = TextEditingController();

    showDialog(
      context: context,
      builder: (_) => AlertDialog(

        title: const Text("Add Instructor"),

        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [

            TextField(
              controller: nameController,
              decoration:
              const InputDecoration(labelText:"Name"),
            ),

            TextField(
              controller: phoneController,
              decoration:
              const InputDecoration(labelText:"Phone"),
            ),

          ],
        ),

        actions: [

          TextButton(
            onPressed: (){
              Navigator.pop(context);
            },
            child: const Text("Cancel"),
          ),

          ElevatedButton(

            child: const Text("Add"),

            onPressed: () async {

              final db =
              await DatabaseHelper.instance.database;

              List<Map<String,dynamic>> count =
              await db.rawQuery(
                  "SELECT COUNT(*) as c FROM instructor_tb"
              );

              int num = (count.first["c"] as int) + 1;

              String instructorID =
                  "EIID${num.toString().padLeft(2,'0')}";

              await db.insert("instructor_tb",{

                "instructor_id":instructorID,
                "instructor_name":nameController.text

              });

              await db.insert("user_table",{

                "user_id":instructorID,
                "phone_number":phoneController.text,
                "password":"admin",
                "type_of_user":"i"

              });

              Navigator.pop(context);

              loadData();

            },

          )

        ],

      ),
    );

  }

  /// ---------------- EDIT INSTRUCTOR ----------------

  void editInstructor(Map inst){

    final nameController =
    TextEditingController(text: inst["instructor_name"]);

    showDialog(
      context: context,
      builder: (_) => AlertDialog(

        title: const Text("Edit Instructor"),

        content: TextField(
          controller: nameController,
          decoration:
          const InputDecoration(labelText:"Instructor Name"),
        ),

        actions: [

          TextButton(
            onPressed: (){
              Navigator.pop(context);
            },
            child: const Text("Cancel"),
          ),

          ElevatedButton(

            child: const Text("Update"),

            onPressed: () async {

              final db =
              await DatabaseHelper.instance.database;

              await db.update(
                "instructor_tb",
                {"instructor_name":nameController.text},
                where:"instructor_id=?",
                whereArgs:[inst["instructor_id"]],
              );

              Navigator.pop(context);

              loadData();

            },

          )

        ],

      ),
    );

  }

  /// ---------------- ADD COURSE ----------------

  void openAddCourseForm() async {

    final db = await DatabaseHelper.instance.database;

    final courseController = TextEditingController();
    final feeController = TextEditingController();

    List<Map<String,dynamic>> inst =
    await db.query("instructor_tb");

    String? selectedInstructor;

    showDialog(
      context: context,
      builder: (_) => AlertDialog(

        title: const Text("Add Course"),

        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [

            TextField(
              controller: courseController,
              decoration:
              const InputDecoration(labelText:"Course Name"),
            ),

            TextField(
              controller: feeController,
              keyboardType: TextInputType.number,
              decoration:
              const InputDecoration(labelText:"Fees"),
            ),

            const SizedBox(height:10),

            DropdownButtonFormField<String>(

              hint: const Text("Select Instructor"),

              items: inst.map((i){

                return DropdownMenuItem<String>(
                  value: i["instructor_id"],
                  child: Text(i["instructor_name"]),
                );

              }).toList(),

              onChanged:(v){
                selectedInstructor = v;
              },

            ),

          ],
        ),

        actions: [

          TextButton(
            onPressed: (){
              Navigator.pop(context);
            },
            child: const Text("Cancel"),
          ),

          ElevatedButton(

            child: const Text("Add"),

            onPressed: () async {

              List<Map<String,dynamic>> count =
              await db.rawQuery(
                  "SELECT COUNT(*) as c FROM course_table"
              );

              int num = (count.first["c"] as int) + 1;

              String id =
                  "CRS${num.toString().padLeft(2,'0')}";

              await db.insert("course_table",{

                "course_id":id,
                "course_name":courseController.text,
                "instructor_id":selectedInstructor,
                "fees":double.parse(feeController.text)

              });

              Navigator.pop(context);

              loadData();

            },

          )

        ],

      ),
    );

  }

  /// ---------------- EDIT COURSE ----------------

  void editCourse(Map course) async {

    final db = await DatabaseHelper.instance.database;

    final nameController =
    TextEditingController(text: course["course_name"]);

    final feeController =
    TextEditingController(text: course["fees"].toString());

    List<Map<String,dynamic>> instructors =
    await db.query("instructor_tb");

    String? selectedInstructor = course["instructor_id"];

    showDialog(
      context: context,
      builder: (_) => StatefulBuilder(
        builder:(context,setStateDialog){

          return AlertDialog(

            title: const Text("Edit Course"),

            content: Column(
              mainAxisSize: MainAxisSize.min,
              children: [

                TextField(
                  controller: nameController,
                  decoration:
                  const InputDecoration(labelText:"Course Name"),
                ),

                TextField(
                  controller: feeController,
                  keyboardType: TextInputType.number,
                  decoration:
                  const InputDecoration(labelText:"Fees"),
                ),

                const SizedBox(height:10),

                DropdownButtonFormField<String>(

                  value: selectedInstructor,

                  items: instructors.map((i){

                    return DropdownMenuItem<String>(
                      value: i["instructor_id"],
                      child: Text(i["instructor_name"]),
                    );

                  }).toList(),

                  onChanged:(v){
                    setStateDialog(() {
                      selectedInstructor = v;
                    });
                  },

                )

              ],
            ),

            actions: [

              TextButton(
                onPressed: (){
                  Navigator.pop(context);
                },
                child: const Text("Cancel"),
              ),

              ElevatedButton(

                child: const Text("Update"),

                onPressed: () async {

                  await db.update(
                    "course_table",
                    {
                      "course_name":nameController.text,
                      "fees":double.parse(feeController.text),
                      "instructor_id":selectedInstructor
                    },
                    where:"course_id=?",
                    whereArgs:[course["course_id"]],
                  );

                  Navigator.pop(context);

                  loadData();

                },

              )

            ],

          );

        },
      ),
    );

  }

  /// ---------------- DELETE ----------------

  Future<void> deleteStudent(String id) async {
    final db = await DatabaseHelper.instance.database;
    await db.delete("student_table",where:"student_id=?",whereArgs:[id]);
    loadData();
  }

  Future<void> deleteInstructor(String id) async {
    final db = await DatabaseHelper.instance.database;
    await db.delete("instructor_tb",where:"instructor_id=?",whereArgs:[id]);
    await db.delete("user_table",where:"user_id=?",whereArgs:[id]);
    loadData();
  }

  Future<void> deleteCourse(String id) async {
    final db = await DatabaseHelper.instance.database;
    await db.delete("course_table",where:"course_id=?",whereArgs:[id]);
    loadData();
  }

  Widget header(String title,bool expanded,VoidCallback tap){

    return Card(
      child: ListTile(
        title: Text(title,
            style: const TextStyle(
                fontSize:18,fontWeight:FontWeight.bold)),
        trailing: Icon(
            expanded ? Icons.expand_less : Icons.expand_more),
        onTap: tap,
      ),
    );

  }

  @override
  Widget build(BuildContext context){

    return Scaffold(

      appBar: AppBar(
        title: const Text("Office Management"),
      ),

      floatingActionButton: FloatingActionButton(
        onPressed: showAddMenu,
        child: const Icon(Icons.add),
      ),

      body: ListView(
        padding: const EdgeInsets.all(10),
        children: [

          /// STUDENTS
          header("Students",showStudents,(){
            setState(() {
              showStudents=!showStudents;
            });
          }),

          if(showStudents)

            ...students.map((s){

              return Card(
                child: ListTile(

                  title: Text(s["student_name"]),

                  subtitle: Text(
                      "Course : ${s["course_name"] ?? "None"}"
                  ),

                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [

                      IconButton(
                        icon: const Icon(Icons.edit,color:Colors.blue),
                        onPressed: (){
                          editStudent(s);
                        },
                      ),

                      IconButton(
                        icon: const Icon(Icons.delete,color:Colors.red),
                        onPressed: (){
                          deleteStudent(s["student_id"]);
                        },
                      ),

                    ],
                  ),

                ),
              );

            }),

          /// INSTRUCTORS
          header("Instructors",showInstructors,(){
            setState(() {
              showInstructors=!showInstructors;
            });
          }),

          if(showInstructors)

            ...instructors.map((i){

              return Card(
                child: ListTile(

                  title: Text(i["instructor_name"]),

                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [

                      IconButton(
                        icon: const Icon(Icons.edit,color:Colors.blue),
                        onPressed: (){
                          editInstructor(i);
                        },
                      ),

                      IconButton(
                        icon: const Icon(Icons.delete,color:Colors.red),
                        onPressed: (){
                          deleteInstructor(i["instructor_id"]);
                        },
                      ),

                    ],
                  ),

                ),
              );

            }),

          /// COURSES
          header("Courses",showCourses,(){
            setState(() {
              showCourses=!showCourses;
            });
          }),

          if(showCourses)

            ...courses.map((c){

              return Card(
                child: ListTile(

                  title: Text(c["course_name"]),

                  subtitle: Text(
                      "Instructor : ${c["instructor_name"]}\nFees : ₹${c["fees"]}"
                  ),

                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [

                      IconButton(
                        icon: const Icon(Icons.edit,color:Colors.blue),
                        onPressed: (){
                          editCourse(c);
                        },
                      ),

                      IconButton(
                        icon: const Icon(Icons.delete,color:Colors.red),
                        onPressed: (){
                          deleteCourse(c["course_id"]);
                        },
                      ),

                    ],
                  ),

                ),
              );

            }),

        ],
      ),

    );
  }
}