import 'package:flutter/material.dart';
import '../database/database_helper.dart';

class FeesPage extends StatefulWidget {
  const FeesPage({super.key});

  @override
  State<FeesPage> createState() => _FeesPageState();
}

class _FeesPageState extends State<FeesPage> {
  List<Map<String, dynamic>> data = [];

  @override
  void initState() {
    super.initState();
    loadFeesData();
  }

  Future<void> loadFeesData() async {
    final db = await DatabaseHelper.instance.database;

    final result = await db.rawQuery('''
      SELECT 
        student_table.student_id,
        student_table.student_name,
        student_table.course_id,
        course_table.course_name,
        course_table.fees,
        IFNULL(SUM(payment_table.amount_paid), 0) as total_paid

      FROM student_table

      LEFT JOIN course_table
      ON student_table.course_id = course_table.course_id

      LEFT JOIN payment_table
      ON student_table.student_id = payment_table.student_id

      GROUP BY student_table.student_id
    ''');

    setState(() {
      data = result;
    });
  }

  String formatDate(DateTime date) {
    return "${date.year}-${date.month}-${date.day}";
  }

  Future<void> addPayment({
    required String studentId,
    required String courseId,
    required double amount,
    required String date,
  }) async {
    final db = await DatabaseHelper.instance.database;

    await db.insert("payment_table", {
      "student_id": studentId,
      "course_id": courseId,
      "amount_paid": amount,
      "payment_date": date,
    });

    loadFeesData();
  }

  void openPaymentDialog(String studentId, String courseId) {
    final amountController = TextEditingController();
    DateTime selectedDate = DateTime.now();

    showDialog(
      context: context,
      builder: (_) => StatefulBuilder(
        builder: (context, setStateDialog) {
          return AlertDialog(
            title: const Text("Add Payment"),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: amountController,
                  keyboardType: TextInputType.number,
                  decoration:
                  const InputDecoration(labelText: "Amount"),
                ),
                const SizedBox(height: 10),
                TextButton(
                  onPressed: () async {
                    final picked = await showDatePicker(
                      context: context,
                      initialDate: selectedDate,
                      firstDate: DateTime(2000),
                      lastDate: DateTime.now(),
                    );
                    if (picked != null) {
                      setStateDialog(() {
                        selectedDate = picked;
                      });
                    }
                  },
                  child: Text(formatDate(selectedDate)),
                ),
              ],
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text("Cancel"),
              ),
              ElevatedButton(
                onPressed: () async {
                  if (amountController.text.trim().isEmpty) return;

                  await addPayment(
                    studentId: studentId,
                    courseId: courseId,
                    amount: double.parse(amountController.text),
                    date: formatDate(selectedDate),
                  );

                  Navigator.pop(context);
                },
                child: const Text("Save"),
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
        title: const Text("Fees Management"),
      ),
      body: data.isEmpty
          ? const Center(child: Text("No data found"))
          : ListView.builder(
        itemCount: data.length,
        itemBuilder: (context, index) {
          final row = data[index];

          double fees = (row["fees"] ?? 0).toDouble();
          double paid = (row["total_paid"] ?? 0).toDouble();
          double remaining = fees - paid;

          return Card(
            margin: const EdgeInsets.all(10),
            child: ListTile(
              title: Text(
                row["student_name"],
                style: const TextStyle(
                    fontWeight: FontWeight.bold),
              ),
              subtitle: Column(
                crossAxisAlignment:
                CrossAxisAlignment.start,
                children: [
                  Text("Course: ${row["course_name"]}"),
                  Text("Total Fee: ₹$fees"),
                  Text("Paid: ₹$paid"),
                  Text(
                    "Remaining: ₹$remaining",
                    style: TextStyle(
                      color: remaining > 0
                          ? Colors.red
                          : Colors.green,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
              onTap: () {
                openPaymentDialog(
                  row["student_id"],
                  row["course_id"],
                );
              },
            ),
          );
        },
      ),
    );
  }
}