import 'package:flutter/material.dart';
import 'package:sqflite/sqflite.dart';

import 'database/database_helper.dart';
import 'office_home.dart';
import 'instructor_home.dart';
import 'student_home.dart';

class Login extends StatefulWidget {
  const Login({super.key});

  @override
  State<Login> createState() => _LoginState();
}

class _LoginState extends State<Login> {

  bool _obscure = true;

  final TextEditingController phoneController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();

  String errorText = "";

  /// LOGIN FUNCTION
  Future<void> login() async {

    final Database db = await DatabaseHelper.instance.database;

    List<Map<String, dynamic>> result = await db.query(
      "user_table",
      where: "phone_number=? AND password=?",
      whereArgs: [
        phoneController.text.trim(),
        passwordController.text.trim()
      ],
    );

    if(result.isNotEmpty){

      String userId =
      result.first["user_id"].toString();

      String type =
      result.first["type_of_user"].toString();

      /// ADMIN LOGIN
      if(userId.startsWith("AD")){

        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: (_) => OfficeHome(
              adminId: userId,
            ),
          ),
        );

      }

      /// INSTRUCTOR LOGIN
      else if(type == "i"){

        String instructorId =
        userId.replaceAll("USR", "EIID");

        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: (_) => InstructorHome(
              phoneNumber: phoneController.text,
              instructorId: instructorId,
            ),
          ),
        );

      }

      /// STUDENT LOGIN
      else{

        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: (_) => StudentHome(
              phoneNumber: phoneController.text,
            ),
          ),
        );

      }

    }
    else{

      setState(() {
        errorText = "Incorrect credentials";
      });

    }

  }

  @override
  Widget build(BuildContext context) {

    return Scaffold(

      body: Container(

        decoration: const BoxDecoration(

          gradient: LinearGradient(

            colors: [
              Color(0xFF5F8CFF),
              Color(0xFFFF6FD8),
            ],

            begin: Alignment.topLeft,
            end: Alignment.bottomRight,

          ),

        ),

        child: Center(

          child: Column(

            mainAxisSize: MainAxisSize.min,

            children: [

              Container(

                width: 320,

                padding: const EdgeInsets.all(20),

                decoration: BoxDecoration(

                  color: Colors.white,

                  borderRadius: BorderRadius.circular(12),

                  boxShadow: const [

                    BoxShadow(
                      blurRadius: 10,
                      color: Colors.black26,
                      offset: Offset(0, 4),
                    )

                  ],

                ),

                child: Column(

                  children: [

                    Image.asset(
                      "assets/logo.png",
                      height: 140,
                      fit: BoxFit.contain,
                    ),

                    const SizedBox(height: 20),

                    /// PHONE FIELD
                    TextField(

                      controller: phoneController,

                      keyboardType: TextInputType.phone,

                      decoration: const InputDecoration(
                        labelText: "Phone Number",
                        border: OutlineInputBorder(),
                      ),

                    ),

                    const SizedBox(height: 20),

                    /// PASSWORD FIELD
                    TextField(

                      controller: passwordController,

                      obscureText: _obscure,

                      decoration: InputDecoration(

                        labelText: "Password",

                        border: const OutlineInputBorder(),

                        errorText:
                        errorText.isEmpty
                            ? null
                            : errorText,

                        suffixIcon: IconButton(

                          icon: Icon(
                            _obscure
                                ? Icons.visibility
                                : Icons.visibility_off,
                          ),

                          onPressed: (){

                            setState(() {
                              _obscure = !_obscure;
                            });

                          },

                        ),

                      ),

                    ),

                    const SizedBox(height: 20),

                    /// LOGIN BUTTON
                    SizedBox(

                      width: double.infinity,

                      child: ElevatedButton(

                        onPressed: login,

                        style: ElevatedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(
                              vertical: 14),
                        ),

                        child: const Text("Login"),

                      ),

                    ),

                  ],

                ),

              ),

              const SizedBox(height: 10),

              TextButton(

                onPressed: () {},

                child: const Text(
                  "Forgot Password?",
                  style: TextStyle(color: Colors.white),
                ),

              ),

            ],

          ),

        ),

      ),

    );

  }

}