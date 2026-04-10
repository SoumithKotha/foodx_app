import 'package:flutter/material.dart';
import 'edit_profile_page.dart';

class ProfilePage extends StatefulWidget {
  final String firstName;
  final String lastName;
  final String mobile;
  final String email;

  const ProfilePage({
    super.key,
    required this.firstName,
    required this.lastName,
    required this.mobile,
    required this.email,
  });

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  static const Color gold = Color(0xFFFFD54F);
  static const Color darkBg = Color(0xFF0F0F0F);

  late String firstName;
  late String lastName;
  late String mobile;
  late String email;

  @override
  void initState() {
    super.initState();
    firstName = widget.firstName;
    lastName = widget.lastName;
    mobile = widget.mobile;
    email = widget.email;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: darkBg,
      appBar: AppBar(
        backgroundColor: Colors.black,
        foregroundColor: gold,
        title: const Text('Profile'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            // 🔹 PROFILE IMAGE
            const CircleAvatar(
              radius: 60,
              backgroundImage: AssetImage('assets/profile.jpeg'),
            ),

            const SizedBox(height: 24),

            _infoTile('First Name', firstName),
            _infoTile('Last Name', lastName),
            _infoTile('Mobile', mobile),
            _infoTile('Email', email),

            const Spacer(),

            // 🔹 EDIT BUTTON
            SizedBox(
              width: double.infinity,
              height: 45,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: gold,
                ),
                onPressed: () async {
                  final result = await Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => EditProfilePage(
                        firstName: firstName,
                        lastName: lastName,
                        mobile: mobile,
                        email: email,
                      ),
                    ),
                  );

                  if (result != null) {
                    setState(() {
                      firstName = result['firstName'];
                      lastName = result['lastName'];
                      mobile = result['mobile'];
                      email = result['email'];
                    });
                  }
                },
                child: const Text(
                  'Edit Profile',
                  style: TextStyle(color: Colors.black),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _infoTile(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Row(
        children: [
          Text(
            '$label: ',
            style: const TextStyle(
              color: gold,
              fontWeight: FontWeight.bold,
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(color: Colors.white),
            ),
          ),
        ],
      ),
    );
  }
}