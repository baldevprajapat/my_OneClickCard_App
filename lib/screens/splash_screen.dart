import 'package:flutter/material.dart';
import 'dart:async';
import 'package:lottie/lottie.dart';
import 'package:visiting_card/screens/storage_service.dart';

   class SplashScreen extends StatefulWidget {
   const SplashScreen({super.key});

   @override
   State<SplashScreen> createState() => _SplashScreenState();
 }

 class _SplashScreenState extends State<SplashScreen> {
   final StorageService _storageService = StorageService();

   @override
   void initState() {
     super.initState();
     _navigateNext();
     // 3 second baad HomeScreen pe navigate
     // Timer(const Duration(seconds: 3), () {
     //   Navigator.pushReplacementNamed(context, '/login');
     // });
   }
   _navigateNext() async {
     // 2 Second ka delay splash dikhane ke liye
     await Future.delayed(const Duration(seconds: 2));

     // Check karein user ka status kya hai
     String nextRoute = await _storageService.checkAppFlow();

     //Agar screen abhi bhi user ke samne hai (closed nahi hui), tab navigate karein
     if (!mounted) return;

     // Route ke hisab se navigate karein
     if (nextRoute == 'LOGIN') {
       Navigator.pushReplacementNamed(context, '/login');
     } else if (nextRoute == 'CREATE_PIN') {
       Navigator.pushReplacementNamed(context, '/create_pin');
     } else if (nextRoute == 'ENTER_PIN') {
       // Yahan wo screen aayegi jo aap chahte hain (Sirf PIN maange)
       Navigator.pushReplacementNamed(context, '/enter_pin');
     }
     else {
       // Fallback: Agar kuch samajh na aaye to Login par bhej do
       Navigator.pushReplacementNamed(context, '/login');
     }
   }

   @override
   Widget build(BuildContext context) {
     return Scaffold(
       backgroundColor: Colors.white,
       body: Column(
         mainAxisAlignment: MainAxisAlignment.center,
         children: [
           // Center me logo
           Expanded(
             child: Center(
               child:  Lottie.asset('assets/icons/ripple-yellow.json', width: 150,),
             ),
           ),
           // Bottom me loader...................................
           // const Padding(
           //   padding: EdgeInsets.only(bottom: 70),
           //   child: CircularProgressIndicator(
           //     color: Colors.yellow,
           //   ),
           // ),
         ],
       ),
     );
   }
 }