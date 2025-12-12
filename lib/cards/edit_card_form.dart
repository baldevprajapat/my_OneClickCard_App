import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
// A- Import the color picker package
import 'package:flutter_colorpicker/flutter_colorpicker.dart';

class EditCardDialog extends StatefulWidget {
  // A- Accept an initial color, defaulting to yellow
  final Color initialColor;

  const EditCardDialog({
    super.key,
    this.initialColor = const Color(0xFFFFD600), // Default: Colors.yellow[700]
  });

  @override
  State<EditCardDialog> createState() => _EditCardDialogState();
}

class _EditCardDialogState extends State<EditCardDialog> {
  final _formKey = GlobalKey<FormState>();

  final TextEditingController fullNameController = TextEditingController();
  final TextEditingController designationController = TextEditingController();
  final TextEditingController companyController = TextEditingController();
  final TextEditingController mobileController = TextEditingController();
  final TextEditingController emailController = TextEditingController();
  final TextEditingController addressController = TextEditingController();

  // A- State variable to hold the currently selected color
  late Color _currentColor;

  @override
  void initState() {
    super.initState();
    // A- Initialize the color from the widget's property
    _currentColor = widget.initialColor;

    // Note: If you were editing an existing card,
    // you would also initialize your controllers here, e.g.:
    // fullNameController.text = widget.cardData.fullName;
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      backgroundColor: Colors.white,
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text(
                "Edit Card Details",
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 6),
              const Text(
                "Update your business card information",
                style: TextStyle(color: Colors.grey, fontSize: 13),
              ),
              const SizedBox(height: 20),

              // Full Name
              _buildTextField(
                controller: fullNameController,
                label: "Full Name",
                icon: Icons.person_outline,
                keyboardType: TextInputType.name,
                validator: (value) =>
                value!.isEmpty ? 'Enter your full name' : null,
              ),

              // Designation
              _buildTextField(
                controller: designationController,
                label: "Designation",
                icon: Icons.work_outline,
                keyboardType: TextInputType.text,
              ),

              // Company
              _buildTextField(
                controller: companyController,
                label: "Company Name",
                icon: Icons.apartment_outlined,
                keyboardType: TextInputType.text,
              ),

              // Mobile
              _buildTextField(
                controller: mobileController,
                label: "Mobile Number",
                icon: Icons.phone_outlined,


                // Better keyboard for numbers
                keyboardType: TextInputType.phone,

                // STRICT RULES: Only numbers, Max 10
                inputFormatters: [
                  FilteringTextInputFormatter.digitsOnly, // No dots, commas, dashes
                  LengthLimitingTextInputFormatter(10),   // Stops typing after 10
                ],


                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Enter mobile number';
                  }
                  // Check strict length because user might type 9 and stop
                  if (value.length != 10) {
                    return 'Mobile number must be 10 digits';
                  }
                  return null;
                },
              ),

              // Email
              _buildTextField(
                controller: emailController,
                label: "Email",
                icon: Icons.email_outlined,
                keyboardType: TextInputType.emailAddress,
                validator: (value) {
                  if (value!.isEmpty) return 'Enter your email';
                  if (!RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$')
                      .hasMatch(value)) {
                    return 'Invalid email';
                  }
                  return null;
                },
              ),

              // Address
              _buildTextField(
                controller: addressController,
                label: "Address / Website",
                icon: Icons.location_on_outlined,
                keyboardType: TextInputType.text,
              ),

              // A- Add the color picker UI element
              _buildColorPicker(),

              const SizedBox(height: 20),

              // Buttons
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () => Navigator.pop(context),
                      style: OutlinedButton.styleFrom(
                        side: const BorderSide(color: Colors.grey),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                        padding: const EdgeInsets.symmetric(vertical: 14),
                      ),
                      child: const Text("Cancel",
                          style: TextStyle(color: Colors.black87)),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: () {
                        if (_formKey.currentState!.validate()) {
                          // A- Create a map to return all the data
                          final cardData = {
                            'fullName': fullNameController.text,
                            'designation': designationController.text,
                            'company': companyController.text,
                            'mobile': mobileController.text,
                            'email': emailController.text,
                            'address': addressController.text,
                            'color': _currentColor, // A- Include the selected color
                          };
                          // A- Pass the data map back when popping
                          Navigator.pop(context, cardData);
                        }
                      },
                      style: ElevatedButton.styleFrom(
                        // A- Use the current color for the button
                        backgroundColor: _currentColor,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                        padding: const EdgeInsets.symmetric(vertical: 14),
                      ),
                      child: Text(
                        "Save Changes",
                        style: TextStyle(
                          // A- Adjust text color for better contrast
                          color: _currentColor.computeLuminance() > 0.5
                              ? Colors.black
                              : Colors.white,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  // A- Widget for the color picker row
  Widget _buildColorPicker() {
    return Padding(
      padding: const EdgeInsets.only(top: 12, bottom: 12),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          const Text(
            "Card Color Theme",
            style: TextStyle(fontSize: 16, color: Colors.black54),
          ),
          GestureDetector(
            onTap: _showColorPickerDialog, // A- Open picker on tap
            child: Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: _currentColor,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: Colors.grey[300]!),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // A- Method to show the color picker dialog
  void _showColorPickerDialog() {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        Color pickerColor = _currentColor; // Temp color for the picker
        return AlertDialog(
          title: const Text('Pick a color'),
          content: SingleChildScrollView(
            child: ColorPicker(
              pickerColor: pickerColor,
              onColorChanged: (Color color) {
                pickerColor = color; // Update temp color
              },
              pickerAreaHeightPercent: 0.8,
              enableAlpha: false, // You can set this to true if you want opacity
              labelTypes: const [ColorLabelType.hex],
              displayThumbColor: true,
              portraitOnly: true,
            ),
          ),
          actions: <Widget>[
            TextButton(
              child: const Text('Cancel', style: TextStyle(color: Colors.grey)),
              onPressed: () {
                Navigator.of(context).pop();
              },
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(backgroundColor: pickerColor),
              child: Text(
                'Select',
                style: TextStyle(
                  color: pickerColor.computeLuminance() > 0.5
                      ? Colors.black
                      : Colors.white,
                ),
              ),
              onPressed: () {
                setState(() {
                  _currentColor = pickerColor; // A- Set the chosen color to state
                });
                Navigator.of(context).pop();
              },
            ),
          ],
        );
      },
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String label,
    required IconData icon,
    required TextInputType keyboardType,
    String? Function(String?)? validator,
    List<TextInputFormatter>? inputFormatters, // B- Added this missing parameter
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: TextFormField(
        controller: controller,
        keyboardType: keyboardType,
        validator: validator,
        inputFormatters: inputFormatters, // B- Pass it to the TextFormField
        decoration: InputDecoration(
          // A- Use the selected color for the icon
          prefixIcon: Icon(icon, color: _currentColor),
          labelText: label,
          labelStyle: const TextStyle(color: Colors.black54),
          filled: true,
          fillColor: Colors.grey[100],
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(10),
            borderSide: BorderSide.none,
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(10),
            // A- Use the selected color for the focused border
            borderSide: BorderSide(color: _currentColor, width: 2),
          ),
        ),
      ),
    );
  }
}