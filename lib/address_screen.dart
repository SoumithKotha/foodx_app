import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class AddressScreen extends StatefulWidget {
  const AddressScreen({super.key});

  @override
  State<AddressScreen> createState() => _AddressScreenState();
}

class _AddressScreenState extends State<AddressScreen> {

  static const gold = Color(0xFFFFD54F);
  static const darkBg = Color(0xFF0F0F0F);
  static const cardBg = Color(0xFF1A1A1A);

  String? uid = FirebaseAuth.instance.currentUser?.uid;

  @override
  Widget build(BuildContext context) {

    return Scaffold(
      backgroundColor: darkBg,

      appBar: AppBar(
        backgroundColor: Colors.black,
        foregroundColor: gold,
        title: const Text("My Addresses"),
      ),

      floatingActionButton: FloatingActionButton(
        backgroundColor: gold,
        onPressed: _addAddressDialog,
        child: const Icon(Icons.add, color: Colors.black),
      ),

      body: uid == null
          ? const Center(child: Text("Login first"))
          : StreamBuilder<QuerySnapshot>(
              stream: FirebaseFirestore.instance
                  .collection('users')
                  .doc(uid)
                  .collection('addresses')
                  .snapshots(),

              builder: (context, snap) {

                if (!snap.hasData) {
                  return const Center(
                      child: CircularProgressIndicator());
                }

                final docs = snap.data!.docs;

                if (docs.isEmpty) {
                  return const Center(
                    child: Text(
                      "No address added",
                      style: TextStyle(color: Colors.white),
                    ),
                  );
                }

                return ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: docs.length,
                  itemBuilder: (_, i) {

                    final d = docs[i].data() as Map<String, dynamic>;
                    final id = docs[i].id;

                    return Container(
                      margin: const EdgeInsets.only(bottom: 12),
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: cardBg,
                        borderRadius: BorderRadius.circular(14),
                      ),

                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [

                          Text(
                            d['name'] ?? "",
                            style: const TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                            ),
                          ),

                          const SizedBox(height: 4),

                          Text(
                            "${d['phone']}\n${d['house']}, ${d['area']}\n${d['city']}",
                            style: const TextStyle(color: Colors.white70),
                          ),

                          const SizedBox(height: 8),

                          Row(
                            children: [

                              ElevatedButton(
                                onPressed: (){
                                  FirebaseFirestore.instance
                                      .collection('users')
                                      .doc(uid)
                                      .collection('addresses')
                                      .doc(id)
                                      .delete();
                                },
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: Colors.red,
                                ),
                                child: const Text("Delete"),
                              ),

                              const SizedBox(width: 10),

                              ElevatedButton(
                                onPressed: (){
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    const SnackBar(content: Text("Selected"))
                                  );
                                },
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: gold,
                                  foregroundColor: Colors.black,
                                ),
                                child: const Text("Use Address"),
                              ),
                            ],
                          )
                        ],
                      ),
                    );
                  },
                );
              },
            ),
    );
  }

  /// ADD ADDRESS POPUP

  void _addAddressDialog(){

    final name=TextEditingController();
    final phone=TextEditingController();
    final house=TextEditingController();
    final area=TextEditingController();
    final city=TextEditingController();

    showDialog(
      context: context,
      builder: (_) => AlertDialog(

        backgroundColor: cardBg,
        title: const Text("Add Address",
            style: TextStyle(color: Colors.white)),

        content: SingleChildScrollView(
          child: Column(
            children: [

              _field(name,"Name"),
              _field(phone,"Phone"),
              _field(house,"House / Flat"),
              _field(area,"Area"),
              _field(city,"City"),
            ],
          ),
        ),

        actions: [

          TextButton(
            onPressed: ()=>Navigator.pop(context),
            child: const Text("Cancel"),
          ),

          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: gold,
              foregroundColor: Colors.black,
            ),
            onPressed: () async {

              if(uid==null) return;

              await FirebaseFirestore.instance
                  .collection('users')
                  .doc(uid)
                  .collection('addresses')
                  .add({

                'name':name.text,
                'phone':phone.text,
                'house':house.text,
                'area':area.text,
                'city':city.text,

              });

              Navigator.pop(context);
            },
            child: const Text("Save"),
          ),
        ],
      ),
    );
  }

  Widget _field(TextEditingController c,String h){
    return Padding(
      padding: const EdgeInsets.only(bottom:10),
      child: TextField(
        controller: c,
        style: const TextStyle(color: Colors.white),
        decoration: InputDecoration(
          hintText: h,
          hintStyle: const TextStyle(color: Colors.white38),
          filled: true,
          fillColor: const Color(0xFF242424),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(10),
            borderSide: BorderSide.none,
          ),
        ),
      ),
    );
  }
}