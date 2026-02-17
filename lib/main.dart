import 'package:classroom_task/provider/auth_provider.dart';
import 'package:classroom_task/provider/classroom_provider.dart';
import 'package:classroom_task/provider/student_provider.dart';
import 'package:classroom_task/screen/login_screen.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
void main(){
  runApp(MultiProvider(providers: [
    ChangeNotifierProvider(create: (context) => AuthProvider(),),
    ChangeNotifierProvider(create: (context) => ClassroomProvider(),),
    ChangeNotifierProvider(create: (context) => StudentProvider(),),
  ],child:MyApp() ,)
      );
}
class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      home: LoginScreen(),
    );
  }
}
