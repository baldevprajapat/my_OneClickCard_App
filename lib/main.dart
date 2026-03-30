import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';
import 'dart:io'; // 👈 Ye import zaroori hai
import 'package:flutter/material.dart';
import 'package:onesignal_flutter/onesignal_flutter.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:visiting_card/features%20screen/profile_form.dart';
import 'package:visiting_card/features%20screen/Setpin_screen.dart';
import 'package:visiting_card/features%20screen/card_profile_Form.dart';
import 'package:visiting_card/features%20screen/loginScreen.dart';
import 'package:visiting_card/pinScreen/pin_enter_screen.dart';
import 'package:visiting_card/screens/onboarding_screen.dart';
import 'package:visiting_card/screens/splash_screen.dart';
import 'package:visiting_card/screens/home_screen.dart';  // easy localization
import 'package:flutter/services.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:provider/provider.dart'; // <-- NEW: Add this
//import 'package:google_fonts/google_fonts.dart';

void main() async {
  // 👇 STEP 1: Ye line add karo (Sabse pehli line honi chahiye bypass)
  if (kDebugMode) {
    HttpOverrides.global = MyHttpOverrides();
  }

  WidgetsFlutterBinding.ensureInitialized();
  await EasyLocalization.ensureInitialized(); // 👈 Init karein
  await Firebase.initializeApp();
  // स्टेटस बार को ट्रांसपेरेंट बनाने के लिए
  SystemChrome.setSystemUIOverlayStyle(const SystemUiOverlayStyle(
    statusBarColor: Colors.transparent,
    statusBarIconBrightness: Brightness.dark,
  ));

  // 🔥 NEW CHANGE: OneSignal Initialization Start
  if (kDebugMode) {
    OneSignal.Debug.setLogLevel(OSLogLevel.verbose); // Sirf debug mode mein logs dikhayega
  }

  OneSignal.initialize("e1fd2d5c-4f05-49fc-88eb-06d75577f004");

  // OS Permission Request (Optional: Aap chahein to isko hata kar sirf Toggle par rakh sakte hain)
  OneSignal.Notifications.requestPermission(true);
  // 🔥 NEW CHANGE: OneSignal Initialization End

  WidgetsFlutterBinding.ensureInitialized();
  runApp(
    EasyLocalization(
      supportedLocales:[Locale('en'), Locale('hi')], // 👈 Languages
      fallbackLocale: Locale('en'),
      path: 'assets/translations', // 👈 Path
      child: const Visiting_Card(),
       )

  );

}

class Visiting_Card extends StatefulWidget {
  const Visiting_Card({super.key});

  @override
  State<Visiting_Card> createState() => _Visiting_CardState();
}

class _Visiting_CardState extends State<Visiting_Card> {
      ThemeMode _themeMode = ThemeMode.light; // 👈 Default Light

      void _toggleTheme(bool isDark) {
        setState(() {
          _themeMode = isDark ? ThemeMode.dark : ThemeMode.light;
        });
      }

      // 👇 STEP 2: Ye Function Add karo (Login Status Check karne ke liye)
      // ✅ NEW FUNCTION START
      Future<Widget> checkLoginStatus() async {
        // Thoda delay taaki Splash Screen dikhe (Optional)
        await Future.delayed(const Duration(seconds: 2));

        SharedPreferences prefs = await SharedPreferences.getInstance();

        String? token = prefs.getString('auth_token');
        bool? isPinSet = prefs.getBool('is_pin_set');

        // Debugging ke liye print
        print("Main Check -> Token: $token, IsPinSet: $isPinSet");

        // 1. Agar Token hi nahi hai -> LOGIN
        if (token == null || token.isEmpty) {
          return const LoginScreen();
        }

        // 2. Agar Token hai, lekin PIN set nahi hai -> SET PIN
        if (isPinSet == null || isPinSet == false) {
          return const CreatePinScreen();
        }

        // 3. Agar Sab kuch hai -> ENTER PIN (Unlock Screen)
        return const PinEnterScreen();
      }
      // ✅ NEW FUNCTION END

      Future<Widget> decideFirstScreen() async {
        SharedPreferences prefs = await SharedPreferences.getInstance();
        bool seen = prefs.getBool('onboarding_seen') ?? false;

        if (!seen) {
          return const OnboardingScreen();
        }

        return const SplashScreen();
      }


      @override
  Widget build(BuildContext context) {
        // CHANGE 2: MaterialApp को Consumer में लपेटें
        // इससे जैसे ही भाषा बदलेगी, पूरा MaterialApp रिफ्रेश हो जाएगा
        return MaterialApp(
          debugShowCheckedModeBanner: false,
          localizationsDelegates: context.localizationDelegates, // 👈 Ye 3 line important hai
          supportedLocales: context.supportedLocales,
          locale: context.locale,
          color: Colors.white,
          //themeMode: ThemeMode.system,
          title: 'Visiting Card',
          theme: ThemeData(
            //fontFamily: GoogleFonts.roboto().fontFamily,
            splashFactory: NoSplash.splashFactory,
            // ripple effect disable
            highlightColor: Colors.transparent,
            // long press to remove highlight
            splashColor: Colors.transparent,
            // tap splash remove
            colorScheme: ColorScheme.fromSeed(seedColor: Colors.white),
            useMaterial3: true,
            brightness: Brightness.light,
            scaffoldBackgroundColor: Colors.white,
            appBarTheme: AppBarTheme(
              surfaceTintColor: Colors
                  .transparent, // <-- ye important hai
            ),
          ),
          darkTheme: ThemeData(
            brightness: Brightness.dark,
            primarySwatch: Colors.yellow,
            scaffoldBackgroundColor: Colors.black,
          ),
          themeMode: _themeMode,
          // 👇 STEP 3: Home ko FutureBuilder se Badalo
          // 🔄 CHANGED: Pehle yaha 'home: const SplashScreen()' tha

          home: FutureBuilder(
            future: decideFirstScreen(),
            builder: (context, snapshot) {

              // Jab tak decision ho raha hai
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const SplashScreen();
              }

              // Decision ke baad
              if (snapshot.hasData) {
                return snapshot.data as Widget;
              }

              // Fallback
              return const SplashScreen();
            },
          ),


          // home: FutureBuilder(
          //   future: checkLoginStatus(), // Upar wala function call kiya
          //   builder: (context, snapshot) {
          //
          //     // Jab tak check ho raha hai, tab tak Splash Screen dikhao
          //     if (snapshot.connectionState == ConnectionState.waiting) {
          //       return const SplashScreen();
          //     }
          //
          //     // Check complete hone ke baad sahi screen dikhao
          //     if (snapshot.hasData) {
          //       return snapshot.data as Widget;
          //     }
          //
          //     // Fallback (Agar kuch gadbad ho)
          //     return const LoginScreen();
          //   },
          // ),

          // // Routes (screen mapping)
          routes: {
            '/login': (context) => const LoginScreen(),
            '/setpin': (context) => CreatePinScreen(),
            '/enter_pin': (context) => const PinEnterScreen(),
            '/create_pin': (context) => const CreatePinScreen(),
            '/form': (context) => profileForm(),
            '/home': (context) => HomeScreen(),
            // '/enquiry': (context) => EnquiryScreen(),
          },
        );
  }
}
//...........................security bypass
class MyHttpOverrides extends HttpOverrides {
  @override
  HttpClient createHttpClient(SecurityContext? context) {
    return super.createHttpClient(context)
      ..badCertificateCallback = (X509Certificate cert, String host, int port) => true;
  }
}


