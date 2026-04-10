import 'package:flutter/material.dart';
import 'profile_screen.dart';
import 'order_screen.dart';
import 'settings_screen.dart';
import 'category_page.dart';
import 'bot_page.dart';
import 'map_screen.dart'; // ✅ ADD THIS

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {

  static const Color gold   = Color(0xFFFFD54F);
  static const Color darkBg = Color(0xFF0F0F0F);
  static const Color cardBg = Color(0xFF1A1A1A);

  String currentAddress = "Select delivery address";

  String firstName="Soumith";
  String lastName="Reddy";
  String mobile="9398876353";
  String email="soumith@example.com";

  @override
  Widget build(BuildContext context) {

    return Scaffold(
      backgroundColor: darkBg,
      drawer: _drawer(),

      // ================= APPBAR =================
      appBar: AppBar(
        backgroundColor: Colors.black,
        iconTheme: const IconThemeData(color: gold),
        elevation: 0,

        title: GestureDetector(
          onTap: () async {
            // ✅ OPEN MAP SCREEN
            final result = await Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const MapScreen()),
            );

            // ✅ UPDATE ADDRESS (basic for now)
            if (result != null) {
              setState(() {
                currentAddress = "Location Selected";
              });
            }
          },
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text("Deliver to",
                  style: TextStyle(fontSize:12,color:Colors.white54)),
              Row(
                children: [
                  const Icon(Icons.location_on,size:16,color:gold),
                  const SizedBox(width:4),
                  Expanded(
                    child: Text(
                      currentAddress,
                      style: const TextStyle(
                        fontSize:14,
                        fontWeight:FontWeight.bold,
                        color:gold,
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),

        actions: [
          Padding(
            padding: const EdgeInsets.only(right:12),
            child: GestureDetector(
              onTap: (){
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => ProfilePage(
                      firstName: firstName,
                      lastName: lastName,
                      mobile: mobile,
                      email: email,
                    ),
                  ),
                );
              },
              child: const CircleAvatar(
                radius:18,
                backgroundColor:gold,
                child: Icon(Icons.person,color:Colors.black),
              ),
            ),
          )
        ],
      ),

      // ================= BODY =================
      body: Padding(
        padding: const EdgeInsets.symmetric(horizontal:20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [

            const SizedBox(height:30),

            // 🔥 HERO SECTION
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(25),
              decoration: BoxDecoration(
                color: cardBg,
                borderRadius: BorderRadius.circular(22),
                border: Border.all(color: gold),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [

                  Image.asset(
                    "assets/foodx_logo.jpeg",
                    height: 80,
                  ),

                  const SizedBox(height:15),

                  const Text(
                    "Welcome to Food X",
                    style: TextStyle(
                      color: gold,
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                    ),
                    textAlign: TextAlign.center,
                  ),

                  const SizedBox(height:8),

                  const Text(
                    "Book trusted professionals instantly.",
                    style: TextStyle(
                      color: Colors.white70,
                      fontSize: 14,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            ),

            const SizedBox(height:40),

            const Text(
              "Quick Actions",
              style: TextStyle(
                color: gold,
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height:20),

            _actionCard(
              icon: Icons.build_circle,
              title: "Book a Service",
              subtitle: "Browse service categories",
              onTap: (){
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => const CategoryPage(),
                  ),
                );
              },
            ),

            const SizedBox(height:15),

            _actionCard(
              icon: Icons.receipt_long,
              title: "My Bookings",
              subtitle: "Track and manage your orders",
              onTap: (){
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => const OrderScreen(),
                  ),
                );
              },
            ),

            const SizedBox(height:15),

            _actionCard(
              icon: Icons.support_agent,
              title: "Chat Assistant",
              subtitle: "Ask & book instantly",
              onTap: (){
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => const BotChatScreen(),
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  // ================= ACTION CARD =================

  Widget _actionCard({
    required IconData icon,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          color: cardBg,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: gold),
        ),
        child: Row(
          children: [

            Icon(icon, color: gold, size: 32),

            const SizedBox(width:15),

            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title,
                      style: const TextStyle(
                        color: gold,
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      )),
                  const SizedBox(height:4),
                  Text(subtitle,
                      style: const TextStyle(
                        color: Colors.white70,
                        fontSize: 13,
                      )),
                ],
              ),
            ),

            const Icon(Icons.arrow_forward_ios,
                color: Colors.white54, size: 16),
          ],
        ),
      ),
    );
  }

  // ================= DRAWER =================

  Drawer _drawer(){
    return Drawer(
      backgroundColor:Colors.black,
      child:SafeArea(
        child:Column(
          children:[
            const SizedBox(height:20),
            const Text("Food X Market",
                style:TextStyle(color:gold,fontSize:22)),
            const Divider(color:gold),

            _item(Icons.shopping_bag,"Orders",(){
              Navigator.push(context,
                  MaterialPageRoute(builder:(_)=>const OrderScreen()));
            }),

            _item(Icons.tune,"Settings",(){
              Navigator.push(context,
                  MaterialPageRoute(builder:(_)=>const SettingsScreen()));
            }),

            const Spacer(),

            _item(Icons.logout,"Logout",(){
              Navigator.pop(context);
            }),

            const SizedBox(height:12)
          ],
        ),
      ),
    );
  }

  Widget _item(IconData icon,String title,VoidCallback onTap){
    return ListTile(
      leading:Icon(icon,color:gold),
      title:Text(title,style:const TextStyle(color:Colors.white)),
      onTap:onTap,
    );
  }
}