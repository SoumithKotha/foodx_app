import 'package:flutter/material.dart';

class EditProfilePage extends StatefulWidget {
  final String firstName;
  final String lastName;
  final String mobile;
  final String email;

  const EditProfilePage({
    super.key,
    required this.firstName,
    required this.lastName,
    required this.mobile,
    required this.email,
  });

  @override
  State<EditProfilePage> createState() => _EditProfilePageState();
}

class _EditProfilePageState extends State<EditProfilePage> {
  static const Color gold = Color(0xFFFFD54F);
  static const Color darkBg = Color(0xFF0F0F0F);

  late TextEditingController firstNameController;
  late TextEditingController lastNameController;
  late TextEditingController mobileController;
  late TextEditingController emailController;

  @override
  void initState() {
    super.initState();
    firstNameController = TextEditingController(text: widget.firstName);
    lastNameController = TextEditingController(text: widget.lastName);
    mobileController = TextEditingController(text: widget.mobile);
    emailController = TextEditingController(text: widget.email);
  }

  @override
  void dispose() {
    firstNameController.dispose();
    lastNameController.dispose();
    mobileController.dispose();
    emailController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: darkBg,
      appBar: AppBar(
        backgroundColor: Colors.black,
        foregroundColor: gold,
        title: const Text('Edit Profile'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            _field('First Name', firstNameController),
            const SizedBox(height: 14),

            _field('Last Name', lastNameController),
            const SizedBox(height: 14),

            _field('Mobile Number', mobileController,
                keyboard: TextInputType.phone),
            const SizedBox(height: 14),

            _field('Email', emailController,
                keyboard: TextInputType.emailAddress),

            const Spacer(),

            SizedBox(
              width: double.infinity,
              height: 48,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: gold,
                ),
                onPressed: () {
                  // 🔁 SEND UPDATED DATA BACK
                  Navigator.pop(context, {
                    'firstName': firstNameController.text.trim(),
                    'lastName': lastNameController.text.trim(),
                    'mobile': mobileController.text.trim(),
                    'email': emailController.text.trim(),
                  });
                },
                child: const Text(
                  'Save Changes',
                  style: TextStyle(color: Colors.black, fontSize: 16),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _field(
    String label,
    TextEditingController controller, {
    TextInputType keyboard = TextInputType.text,
  }) {
    return TextField(
      controller: controller,
      keyboardType: keyboard,
      style: const TextStyle(color: Colors.white),
      decoration: InputDecoration(
        labelText: label,
        labelStyle: const TextStyle(color: gold),
        enabledBorder: OutlineInputBorder(
          borderSide: const BorderSide(color: gold),
          borderRadius: BorderRadius.circular(10),
        ),
        focusedBorder: OutlineInputBorder(
          borderSide: const BorderSide(color: gold, width: 2),
          borderRadius: BorderRadius.circular(10),
        ),
      ),
    );
  }
}