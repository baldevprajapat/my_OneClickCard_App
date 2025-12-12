import 'package:flutter/material.dart';

// Gold/Yellow
const _accentColor = Color(0xFFFDD835);
const _backgroundColor = Color(0xFFF6F6F6);
const _cardColor = Color(0xFFF1F1F1);

// Template Selection
class TemplateOption {
  final String title;
  final String description;
  final String tag;

  TemplateOption(this.title, this.description, this.tag);
}

// make card input form
class CreateCardDialog extends StatefulWidget {
  final String selectedPlan; // Basic & Premium
  final Function({
    required String title,
    required String tag1,
    required String tag2,
    required bool isPremium,
  }) onCardCreated;

  const CreateCardDialog({
    super.key,
    required this.selectedPlan,
    required this.onCardCreated, // adding in constructor
  });

  @override
  State<CreateCardDialog> createState() => _CreateCardDialogState();
}

class _CreateCardDialogState extends State<CreateCardDialog> {

  String? _selectedTemplate;
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _jobController = TextEditingController();
  final TextEditingController _companyController = TextEditingController();

  // tempalte selector
  final List<TemplateOption> templates = [
    TemplateOption('Modern', 'Clean and professional', 'Modern'),
    TemplateOption('Minimal', 'Simple and elegant', 'Minimal'),
    TemplateOption('Creative', 'Bold and colorful', 'Creative'),
    TemplateOption('Corporate', 'Traditional business', 'Corporate'),
  ];

  @override
  void initState() {
    super.initState();
    //default 1st template
    _selectedTemplate = templates.first.title;
  }

  // template card widget
  Widget _buildTemplateCard(TemplateOption option) {
    final isSelected = _selectedTemplate == option.title;

    return GestureDetector(
      onTap: () {
        setState(() {
          _selectedTemplate = option.title;
        });
      },
      child: Container(
        padding: const EdgeInsets.all(3),
        decoration: BoxDecoration(
          color: _cardColor,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(
            color: isSelected ? _accentColor : Colors.grey.shade300,
            width: isSelected ? 1 : 1,
          ),
          boxShadow: isSelected
              ? [
            BoxShadow(
              color: _accentColor.withOpacity(0.4),
              blurRadius: 3,
            ),
          ]
              : null,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              option.title,
              style: TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 13,
                color: isSelected ? _accentColor : Colors.black87,
              ),
            ),
            const SizedBox(height: 1),
            Text(
              option.description,
              style: TextStyle(
                fontSize: 10,
                color: Colors.grey.shade600,
              ),
            ),
          ],
        ),
      ),
    );
  }

  // input field widget
  Widget _buildInputField(
      String label, TextEditingController controller) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 12,
            color: Colors.black87,
          ),
        ),
        const SizedBox(height: 5),
        TextField(
          controller: controller,
          decoration: InputDecoration(
            isDense: true,
            contentPadding: const EdgeInsets.symmetric(vertical: 8, horizontal: 12),
            filled: true,
            fillColor: Colors.grey.shade100,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: BorderSide(color: Colors.grey.shade300),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: BorderSide(color: Colors.grey.shade300),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: const BorderSide(color: _accentColor, width: 1),
            ),
          ),
        ),
        const SizedBox(height: 16),
      ],
    );
  }

  // card generate function
  void _saveCard(BuildContext context) {

    if (_nameController.text.isEmpty ||
        _jobController.text.isEmpty ||
        _companyController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please fill all fields')),
      );

      return;
    }

    // यहाँ पर कार्ड डेटाबेस/स्टेट में सेव होगा।
    // अभी हम सिर्फ एक स्नैकबार दिखा रहे हैं।

    final newCardTitle = "${_nameController.text} - ${_companyController.text}";
    final isPremium = widget.selectedPlan == 'Premium';

    // call back function are call to send data back
    widget.onCardCreated(
        title: newCardTitle,
        tag1: _selectedTemplate ?? templates.first.tag,
        tag2: widget.selectedPlan,
        isPremium: isPremium,
    );

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          // ignore: unnecessary_string_interpolations
          'Card created: $newCardTitle',
        ),
        duration: const Duration(seconds: 1),
      ),
    );

    // dialog off
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      elevation: 2,
      shadowColor: Colors.orangeAccent,
      backgroundColor: _backgroundColor,
      contentPadding: const EdgeInsets.all(0),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      content: SingleChildScrollView(
        child: Container(
          width: MediaQuery.of(context).size.width * 0.9,
          padding: const EdgeInsets.fromLTRB(15, 15, 15, 18),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // close button
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Create Your Card',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: Colors.black87,
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.close_rounded, color: Colors.black54),
                    onPressed: () {
                      Navigator.of(context).pop();
                    },
                  ),
                ],
              ),
              const SizedBox(height: 5),

              // Select Template Section
              const Text(
                'Select Template',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 15,
                  color: Colors.black87,
                ),
              ),
              const SizedBox(height: 12),

              // template grid
              GridView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  crossAxisSpacing: 5,
                  mainAxisSpacing: 12,
                  childAspectRatio: 1.60,
                ),
                itemCount: templates.length,
                itemBuilder: (context, index) {
                  return _buildTemplateCard(templates[index]);
                },
              ),

              const SizedBox(height: 15),

              // Form Inputs
              _buildInputField('Full Name', _nameController),
              _buildInputField('Job Title', _jobController),
              _buildInputField('Company', _companyController),

              const SizedBox(height: 15),

              // Action Buttons
              Row(
                children: [
                  // Cancel Button
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () {
                        Navigator.of(context).pop();
                      },
                      style: OutlinedButton.styleFrom(
                        minimumSize: const Size(double.infinity, 48),
                        side: BorderSide(color: Colors.grey, width: 1.5),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                      ),
                      child: const Text('Cancel', style: TextStyle(color: Colors.black54, fontWeight: FontWeight.bold)),
                    ),
                  ),
                  const SizedBox(width: 12),

                  // Save Card Button
                  Expanded(
                    child: ElevatedButton(
                      onPressed: () => _saveCard(context),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: _accentColor,
                        minimumSize: const Size(double.infinity, 48),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                        elevation: 1,
                        shadowColor: _accentColor.withOpacity(0.3),
                      ),
                      child: const Text('Save Card', style: TextStyle(color: Colors.black87, fontWeight: FontWeight.bold)),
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
}
