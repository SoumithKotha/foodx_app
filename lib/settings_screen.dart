import 'package:flutter/material.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  static const gold = Color(0xFFFFD54F);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,

      appBar: AppBar(
        backgroundColor: Colors.black,
        foregroundColor: gold,
        title: const Text("Settings"),
      ),

      body: ListView(
        children: [

          _tile(Icons.notifications,"Notifications"),
          _tile(Icons.lock,"Privacy"),
          _tile(Icons.language,"Language"),
          _tile(Icons.help,"Help & Support"),
          _tile(Icons.info,"About App"),

        ],
      ),
    );
  }

  Widget _tile(IconData icon,String title){
    return ListTile(
      leading: Icon(icon,color: gold),
      title: Text(title,style: const TextStyle(color: Colors.white)),
      trailing: const Icon(Icons.arrow_forward_ios,
          color: Colors.white38,size: 16),
    );
  }
}