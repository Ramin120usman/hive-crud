import 'package:flutter/material.dart';
import 'package:flutter_application_1/login_screen.dart';


class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {

  

  @override
  void initState() {
    super.initState();
    Future.delayed(Duration(seconds: 3),(){
      Navigator.pushReplacement(context, MaterialPageRoute(builder: (_)=>LoginScreen()));
    });
  }
  @override
  Widget build(BuildContext context) {
    return Scaffold(
     backgroundColor: Colors.amber.shade50,
      body: Center(
        child: Icon(Icons.flutter_dash,
       color: Colors.brown,
        size: 400, 
        ),
      ),
    );
  }
}


