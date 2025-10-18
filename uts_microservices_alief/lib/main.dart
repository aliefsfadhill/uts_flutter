import 'package:uts_microservices_alief/screen/register.dart';
import 'package:flutter/material.dart';
import '../screen/login.dart';

void main() {
  runApp(MyApp());
}

class MyApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Data Pegawai',
      home: RegisterPage(),
      debugShowCheckedModeBanner: false,
    );
  }
}