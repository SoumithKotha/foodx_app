import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'workers_list_page.dart';
import 'service_category_helper.dart';

class BotChatScreen extends StatefulWidget {
  const BotChatScreen({super.key});

  @override
  State<BotChatScreen> createState() => _BotChatScreenState();
}

class _BotChatScreenState extends State<BotChatScreen> {

  static const Color gold = Color(0xFFFFD54F);
  static const Color darkBg = Color(0xFF0F0F0F);

  final TextEditingController _controller = TextEditingController();
  final List<Map<String,String>> messages = [];

  /// 🔥 USE YOUR PC IP HERE
final String backendURL =("http://10.0.2.2:3000/chat");

  Future<void> sendMessage(String text) async {

    if(text.trim().isEmpty) return;

    setState(() {
      messages.add({"role":"user","text":text});
    });

    _controller.clear();

    try {

      final response = await http.post(
        Uri.parse(backendURL),
        headers: {"Content-Type":"application/json"},
        body: jsonEncode({"message": text}),
      );

      if(response.statusCode != 200){
        throw Exception("Server error");
      }

      final data = jsonDecode(response.body);

      final reply = data["reply"] ?? "No reply";
      final service = data["service"] ?? "";

      setState(() {
        messages.add({"role":"bot","text":reply});
      });

      /// ⭐ If service detected → open workers page
      if(service.isNotEmpty){

        Future.delayed(const Duration(milliseconds: 400), (){
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => WorkersListPage(
                category: ServiceCategoryHelper.getCategory(service),
                service: service,
              ),
            ),
          );
        });
      }

    } catch(e){

      setState(() {
        messages.add({
          "role":"bot",
          "text":"⚠️ Cannot connect to FoodX server"
        });
      });
    }
  }

  @override
  Widget build(BuildContext context) {

    return Scaffold(
      backgroundColor: darkBg,

      appBar: AppBar(
        backgroundColor: Colors.black,
        title: const Text(
          "Food X Assistant",
          style: TextStyle(color: gold),
        ),
      ),

      body: Column(
        children: [

          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.all(12),
              itemCount: messages.length,
              itemBuilder: (context,index){

                final msg = messages[index];
                final isUser = msg["role"] == "user";

                return Align(
                  alignment: isUser
                      ? Alignment.centerRight
                      : Alignment.centerLeft,
                  child: Container(
                    margin: const EdgeInsets.symmetric(vertical:6),
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: isUser ? gold : Colors.black,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: gold),
                    ),
                    child: Text(
                      msg["text"]!,
                      style: TextStyle(
                        color: isUser ? Colors.black : gold,
                      ),
                    ),
                  ),
                );
              },
            ),
          ),

          Container(
            padding: const EdgeInsets.all(10),
            color: Colors.black,
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _controller,
                    style: const TextStyle(color: Colors.white),
                    decoration: const InputDecoration(
                      hintText: "Ask Food X...",
                      hintStyle: TextStyle(color: Colors.white54),
                      border: InputBorder.none,
                    ),
                    onSubmitted: sendMessage,
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.send, color: gold),
                  onPressed: (){
                    sendMessage(_controller.text);
                  },
                )
              ],
            ),
          ),
        ],
      ),
    );
  }
}