import 'package:flutter/material.dart';
import 'package:pinput/pinput.dart';
import 'package:flutter/services.dart';
import 'package:visiting_card/features%20screen/update_pin.dart';
import 'package:visiting_card/pinScreen/encryptionPin.dart';
import 'package:visiting_card/pinScreen/pinReset.dart';

class PinEnterScreen extends StatefulWidget {
  const PinEnterScreen({Key? key}) : super(key: key);

  @override
  State<PinEnterScreen> createState() => _PinEntryScreenState();
}

class _PinEntryScreenState extends State<PinEnterScreen> {
  // Key for form validation
  final _formKey = GlobalKey<FormState>();
  // Controller to handle the PIN input text
  final _pinController = TextEditingController();

  // SERVICE INSTANCE ADDED
  final PinService _pinService = PinService();

  @override
  void dispose() {
    _pinController.dispose();
    super.dispose();
  }

  // <--- 3. VERIFICATION LOGIC ADDED
  void _verifyPin(String inputPin) async {
    // A. Stored PIN ko secure storage se read karein
    String? storedPin = await _pinService.readPin();

    if (!mounted) return;

    // B. Check karein match hota hai ya nahi
    if (storedPin == inputPin) {
      // SUCCESS: Home Screen par bhejein
      Navigator.pushReplacementNamed(context, '/home');
    } else {
      // ERROR: Galat PIN
      HapticFeedback.heavyImpact(); // Vibration for error
      _pinController.clear(); // Field clear karein
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Incorrect PIN. Please try again."),
          backgroundColor: Colors.red,
          duration: Duration(seconds: 1),
        ),
      );
    }
  }

  // // <--- 4. FORGOT PIN LOGIC ADDED (Optional)
  // void _handleForgotPin() async {
  //   // Logout Logic: Agar PIN bhul gaye to wapas Login karwana padega
  //   // Iske liye stored data clear karna padega
  //   await _pinService.deletePin(); // PinService me delete logic hona chahiye
  //   if(!mounted) return;
  //   Navigator.pushNamedAndRemoveUntil(context, '/login', (route) => false);
  // }

  @override
  Widget build(BuildContext context) {
    // Define colors from the design
    //const Color iconColor = Color(0xFFFFC107); // Amber/Yellow for lock
    const Color buttonColor = Color(0xFFFFDA14); // Green button
    const Color textColor = Color(0xFF333333);
    const Color subtitleColor = Colors.grey;

    // Pinput default styling for the boxes
    final defaultPinTheme = PinTheme(
      width: 56,
      height: 65,
      textStyle: const TextStyle(
        fontSize: 22,
        color: textColor,
        fontWeight: FontWeight.w600,
      ),
      decoration: BoxDecoration(
        color: Colors.grey.shade50,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey.shade400),
      ),
    );

    // Styling when a box is focused
    final focusedPinTheme = defaultPinTheme.copyDecorationWith(
      border: Border.all(color: buttonColor, width: 1.5),
      color: Colors.white,
    );

    // Styling when input shows an error
    final errorPinTheme = defaultPinTheme.copyDecorationWith(
      border: Border.all(color: Colors.redAccent, width: 1.5),
      color: Colors.red.shade50,
    );

    return Scaffold(
      // Using Center and SingleChildScrollView to ensure it stays centered
      // and handles smaller screens without overflowing.
      body: AnimatedContainer(
        duration: const Duration(milliseconds: 500),
        decoration: const BoxDecoration(
          image: DecorationImage(
            image: AssetImage('assets/background-bg.jpg'),
            fit: BoxFit.cover,
          ),
        ),
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(12.0),
            child: Card(
              elevation: 2.5,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
              ),
              child: Container(
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [
                      Color(0xFFFFFCF4),
                      Color(0xFFFDE4BB),
                    ],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    stops: [0.2, 1.0],
                  ),
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(20),
                ),

                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 30.0, horizontal: 24.0),
                  child: Form(
                    key: _formKey,
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        // 5. Removed trailing top cross icon as requested.

                        // Lock Icon Placeholder (Replace with your asset image if you have it)
                        Image.asset(
                          'assets/icons/password.png',
                          width: 80.0,
                        ),

                        const SizedBox(height: 10),

                        // 1. Title Changed
                        const Text(
                          "Enter Your Pin",
                          style: TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.bold,
                            color: textColor,
                          ),
                        ),
                        const SizedBox(height: 8.0),

                        // 4. Subtitle text changed relevant to PIN
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 16.0),
                          child: Text(
                            "Please enter your 4-digit security PIN to verify your identity.",
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: 14,
                              color: subtitleColor,
                              height: 1.5,
                            ),
                          ),
                        ),
                        const SizedBox(height: 25),

                        // 2. 6 inputs changed to 4 PIN inputs with validation and obscured text
                        Pinput(
                          length: 4, // Set length to 4
                          controller: _pinController,
                          obscureText: true, // Hides inputs as dots
                          // 1. Jab bhi user koi digit enter karega, halki vibration hogi
                          onChanged: (value) {
                            HapticFeedback.lightImpact();
                          },
                          // 2. Jab PIN complete ho jaye, thodi heavy vibration de sakte hain
                          onCompleted: (pin) {
                            // _verifyPin(pin); // Function call kar rahe hain jis se autamatic login hota hain
                            // Yaha aapka submit logic aayega
                            print("Completed: $pin");
                          },
                          // Custom character for obfuscation (optional)
                          obscuringWidget: Container(
                            width: 12, height: 12,
                            decoration: BoxDecoration(color: subtitleColor, shape: BoxShape.circle),
                          ),
                          defaultPinTheme: defaultPinTheme,
                          focusedPinTheme: focusedPinTheme,
                          errorPinTheme: errorPinTheme,
                          pinputAutovalidateMode: PinputAutovalidateMode.onSubmit,
                          validator: (value) {
                            // error message is controlled by the `errorTextStyle` property.
                            if (value == null || value.length < 4) {
                              HapticFeedback.heavyImpact(); // Error vibration
                              return 'Please enter all 4 digits';
                            }
                            // You can add more complex validation logic here later
                            return null;
                          },
                          errorTextStyle: TextStyle(
                            fontSize: 12, // Adjust font size for the error message
                            color: Colors.redAccent,
                          ),
                          // Auto focus the first digit on screen load
                          autofocus: true,
                        ),
                        const SizedBox(height: 0),

                        // 3. Resend code changed to Forgot pin
                        Align(
                          alignment: Alignment.topRight, // Ye button ko right side dhakel dega
                          child: TextButton(
                            onPressed: () {
                              // ❌ GALAT: const ChangePinScreen();

                              // ✅ SAHI: Navigator ka use karein
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) => const ForgotPinFlow(),
                                ),
                              );
                            },
                            child: Text(
                              "Forgot pin?",
                              style: TextStyle(
                                color: Color(0xFFFFDA14),
                                fontWeight: FontWeight.w700,
                                fontSize: 14,
                                //decoration: TextDecoration.underline,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 20),

                        // Verify Button
                        SizedBox(
                          width: double.infinity,
                          height: 55,
                          child: ElevatedButton(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: buttonColor,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(30),
                              ),
                              elevation: 1,
                            ),
                            // BUTTON ACTION UPDATED
                            onPressed: () {
                              // Validate returns true if the form is valid, or false otherwise.
                              if (_formKey.currentState!.validate()) {
                               // HapticFeedback.mediumImpact();
                                _verifyPin(_pinController.text);
                                // TODO: Add your actual PIN verification logic here later
                              }
                            },
                            child: const Text(
                              "Verify Code",
                              style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                                color: Colors.black87,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}