import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'cart_provider.dart';

class PaymentScreen extends StatefulWidget {
  final CartProvider cart;

  const PaymentScreen({super.key, required this.cart});

  @override
  State<PaymentScreen> createState() => _PaymentScreenState();
}

class _PaymentScreenState extends State<PaymentScreen> {

  static const gold = Color(0xFFFFD54F);
  static const darkBg = Color(0xFF0F0F0F);
  static const cardBg = Color(0xFF1A1A1A);

  String payment = "UPI";
  bool processing = false;

  bool monthly = false;
  int months = 1;

  bool emergency = false;

  String slot = "Morning (8–11 AM)";

  final slots = [
    "Morning (8–11 AM)",
    "Afternoon (12–3 PM)",
    "Evening (4–7 PM)",
    "Tomorrow"
  ];

  @override
  Widget build(BuildContext context){

    final cart = widget.cart;

    double total = cart.grandTotal;

    if(monthly) total *= months;
    if(emergency) total += 50;

    return Scaffold(
      backgroundColor: darkBg,

      appBar: AppBar(
        backgroundColor: Colors.black,
        foregroundColor: gold,
        title: const Text("Payment"),
      ),

      body: Column(
        children: [

          Expanded(
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [

                _title("SERVICE TIME"),

                _box(
                  DropdownButton<String>(
                    dropdownColor: cardBg,
                    value: slot,
                    underline: const SizedBox(),
                    isExpanded: true,
                    items: slots.map((s)=>DropdownMenuItem(
                      value: s,
                      child: Text(s,
                        style: const TextStyle(color: Colors.white)),
                    )).toList(),
                    onChanged: (v)=>setState(()=>slot = v!),
                  )
                ),

                const SizedBox(height:14),

                SwitchListTile(
                  value: emergency,
                  activeColor: gold,
                  title: const Text("Emergency (+₹50)",
                    style: TextStyle(color: Colors.white)),
                  onChanged: (v)=>setState(()=>emergency = v),
                ),

                SwitchListTile(
                  value: monthly,
                  activeColor: gold,
                  title: const Text("Monthly booking",
                    style: TextStyle(color: Colors.white)),
                  onChanged: (v)=>setState(()=>monthly = v),
                ),

                if(monthly)
                  DropdownButton<int>(
                    dropdownColor: cardBg,
                    value: months,
                    items: List.generate(12,(i)=>DropdownMenuItem(
                      value: i+1,
                      child: Text("${i+1} months",
                        style: const TextStyle(color: Colors.white)),
                    )),
                    onChanged: (v)=>setState(()=>months = v!),
                  ),

                const SizedBox(height:20),

                _title("ORDER SUMMARY"),

                _box(
                  Column(
                    children: [

                      ...cart.items.map((e)=>ListTile(
                        title: Text(e.service,
                          style: const TextStyle(color: Colors.white)),
                        subtitle: Text(
                          "₹${e.price} × ${e.quantity}",
                          style: const TextStyle(color: Colors.white54),
                        ),
                        trailing: Text(
                          "₹${e.totalPrice}",
                          style: const TextStyle(color: gold),
                        ),
                      )),

                      const Divider(color: Colors.white12),

                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text("TOTAL",
                            style: TextStyle(color: Colors.white)),
                          Text(
                            "₹${total.toStringAsFixed(0)}",
                            style: const TextStyle(
                              color: gold,
                              fontSize: 18,
                            ),
                          ),
                        ],
                      )
                    ],
                  )
                ),

                const SizedBox(height:20),

                _title("PAYMENT"),

                ...["UPI","Cash","Card"].map((p)=>RadioListTile(
                  value: p,
                  groupValue: payment,
                  activeColor: gold,
                  title: Text(p,
                    style: const TextStyle(color: Colors.white)),
                  onChanged: (v)=>setState(()=>payment = v.toString()),
                ))

              ],
            )
          ),

          Container(
            padding: const EdgeInsets.fromLTRB(16,12,16,28),
            color: Colors.black,
            child: SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: processing ? null : ()=>save(total),
                style: ElevatedButton.styleFrom(
                  backgroundColor: gold,
                  foregroundColor: Colors.black,
                  padding: const EdgeInsets.symmetric(vertical:16),
                ),
                child: processing
                    ? const CircularProgressIndicator(color: Colors.black)
                    : Text("Pay ₹${total.toStringAsFixed(0)}"),
              ),
            ),
          )

        ],
      ),
    );
  }

  Future<void> save(double total) async{

    setState(()=>processing = true);

    final uid = FirebaseAuth.instance.currentUser?.uid;

    if(uid == null) return;

    await FirebaseFirestore.instance.collection('orders').add({

      'userId': uid,

      'items': widget.cart.items.map((e)=>{

        'service': e.service,
        'category': e.category,
        'quantity': e.quantity,
        'price': e.price,

      }).toList(),

      'timeSlot': slot,
      'monthly': monthly,
      'months': months,
      'emergency': emergency,

      'paymentMethod': payment,
      'grandTotal': total,

      // ⭐ ORDER MANAGEMENT
      'status': 'Pending',

      // ⭐ NO WORKER ASSIGNED YET
      'workerId': null,

      // ⭐ USED FOR DELAY DETECTION
      'delayLimitMinutes': 10,

      // ⭐ ORDER CREATION TIME
      'createdAt': FieldValue.serverTimestamp(),

    });

    widget.cart.clearCart();

    if(!mounted) return;

    Navigator.popUntil(context,(r)=>r.isFirst);

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text("Booking confirmed"))
    );
  }

  Widget _title(String t)=>Padding(
    padding: const EdgeInsets.only(bottom:8),
    child: Text(t,
      style: const TextStyle(color: Colors.white38,fontSize:12)),
  );

  Widget _box(Widget c)=>Container(
    padding: const EdgeInsets.all(12),
    decoration: BoxDecoration(
      color: cardBg,
      borderRadius: BorderRadius.circular(14),
    ),
    child: c,
  );
}