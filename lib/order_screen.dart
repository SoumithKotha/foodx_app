import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class OrderScreen extends StatelessWidget {
  const OrderScreen({super.key});

  static const gold = Color(0xFFFFD54F);
  static const darkBg = Color(0xFF0F0F0F);
  static const cardBg = Color(0xFF1A1A1A);

  bool isDelayed(Timestamp createdAt) {
    final orderTime = createdAt.toDate();
    final now = DateTime.now();
    final minutes = now.difference(orderTime).inMinutes;
    return minutes >= 10;
  }

  /// GET FREE WORKERS
  Future<List<Map<String, dynamic>>> getFreeWorkers(String category) async {

    final snapshot = await FirebaseFirestore.instance
        .collection('workers')
        .where('approved', isEqualTo: true)
        .where('category', isEqualTo: category)
        .get();

    return snapshot.docs.map((doc) => doc.data()).toList();
  }

  String getWorkerName(Map<String, dynamic> worker) {
    if (worker['name'] != null && worker['name'].toString().isNotEmpty) {
      return worker['name'];
    }
    if (worker['Owner Name'] != null) {
      return worker['Owner Name'];
    }
    return "Worker";
  }

  String getWorkerPhone(Map<String, dynamic> worker) {
    if (worker['phone'] != null && worker['phone'].toString().isNotEmpty) {
      return worker['phone'];
    }
    if (worker['Mobile Number'] != null) {
      return worker['Mobile Number'];
    }
    return "No phone";
  }

  @override
  Widget build(BuildContext context) {

    final uid = FirebaseAuth.instance.currentUser?.uid;

    return Scaffold(
      backgroundColor: darkBg,
      appBar: AppBar(
        backgroundColor: Colors.black,
        foregroundColor: gold,
        title: const Text("My Orders"),
      ),

      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance
            .collection('orders')
            .where('userId', isEqualTo: uid)
            .orderBy('createdAt', descending: true)
            .snapshots(),

        builder: (c, s) {

          if (!s.hasData) {
            return const Center(
              child: CircularProgressIndicator(color: gold),
            );
          }

          final docs = s.data!.docs;

          if (docs.isEmpty) {
            return const Center(
              child: Text("No orders yet",
                  style: TextStyle(color: Colors.white)),
            );
          }

          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: docs.length,
            itemBuilder: (c, i) {

              final d = docs[i].data() as Map<String, dynamic>;
              final id = docs[i].id;

              final items = (d['items'] as List?)
                      ?.map((e) => Map<String, dynamic>.from(e))
                      .toList() ??
                  [];

              final slot = d['timeSlot'] ?? "Not selected";
              final workerName = d['workerName'] ?? "Worker";
              final workerPhone = d['workerPhone'] ?? "Not assigned";

              String status = d['status'] ?? "Pending";

              final createdAt = d['createdAt'];

              if (status == "Pending" && createdAt != null) {
                if (isDelayed(createdAt)) {
                  status = "Delayed";
                }
              }

              Color statusColor;

              if (status == "Completed") {
                statusColor = Colors.green;
              } else if (status == "Confirmed") {
                statusColor = Colors.blue;
              } else if (status == "Cancelled") {
                statusColor = Colors.red;
              } else if (status == "Delayed") {
                statusColor = Colors.orange;
              } else {
                statusColor = Colors.grey;
              }

              return Container(
                margin: const EdgeInsets.only(bottom: 16),
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: cardBg,
                  borderRadius: BorderRadius.circular(18),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [

                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            "Order #${id.substring(0, 6)}",
                            style: const TextStyle(color: Colors.white54),
                          ),
                        ),
                        Text(
                          status,
                          style: TextStyle(
                            color: statusColor,
                            fontWeight: FontWeight.bold,
                          ),
                        )
                      ],
                    ),

                    const SizedBox(height: 8),

                    Text(
                      "Service Slot: $slot",
                      style: const TextStyle(
                          color: Colors.white70,
                          fontSize: 13),
                    ),

                    const SizedBox(height: 10),

                    ...items.map((e) => Padding(
                          padding: const EdgeInsets.symmetric(vertical: 2),
                          child: Text(
                            "${e['service']}  x${e['quantity']}",
                            style: const TextStyle(color: Colors.white),
                          ),
                        )),

                    const SizedBox(height: 10),

                    Text(
                      "₹${d['grandTotal'] ?? 0}",
                      style: const TextStyle(
                          color: gold,
                          fontSize: 18,
                          fontWeight: FontWeight.bold),
                    ),

                    const SizedBox(height: 10),

                    /// WORKER INFO
                    Text(
                      "Worker: $workerName",
                      style: const TextStyle(color: Colors.white),
                    ),

                    Text(
                      "Phone: $workerPhone",
                      style: const TextStyle(color: Colors.green),
                    ),

                    /// CANCEL MESSAGE
                    if (status == "Cancelled")
                      Container(
                        margin: const EdgeInsets.only(top: 10),
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: Colors.red.withOpacity(0.15),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: Colors.red),
                        ),
                        child: const Row(
                          children: [
                            Icon(Icons.cancel, color: Colors.red),
                            SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                "Your order has been cancelled. You can place a new booking anytime.",
                                style: TextStyle(color: Colors.red),
                              ),
                            )
                          ],
                        ),
                      ),

                    /// DELAYED ORDER
                    if (status == "Delayed")
                      FutureBuilder<List<Map<String, dynamic>>>(
                        future: getFreeWorkers(items.first['category']),
                        builder: (context, freeSnap) {

                          if (!freeSnap.hasData) {
                            return const Padding(
                              padding: EdgeInsets.only(top: 8),
                              child: Text(
                                "Searching free workers...",
                                style: TextStyle(color: Colors.orange),
                              ),
                            );
                          }

                          final workers = freeSnap.data!;

                          if (workers.isEmpty) {
                            return const Padding(
                              padding: EdgeInsets.only(top: 8),
                              child: Text(
                                "No workers available currently.",
                                style: TextStyle(color: Colors.orange),
                              ),
                            );
                          }

                          return Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [

                              const SizedBox(height: 10),

                              const Text(
                                "Available Workers",
                                style: TextStyle(
                                    color: gold,
                                    fontWeight: FontWeight.bold),
                              ),

                              const SizedBox(height: 8),

                              ...workers.map((w) {

                                final wName = getWorkerName(w);
                                final wPhone = getWorkerPhone(w);

                                return Container(
                                  margin: const EdgeInsets.only(bottom: 6),
                                  padding: const EdgeInsets.all(10),
                                  decoration: BoxDecoration(
                                    borderRadius:
                                        BorderRadius.circular(10),
                                    border: Border.all(color: Colors.green),
                                  ),
                                  child: Row(
                                    children: [

                                      const Icon(Icons.person,
                                          color: Colors.green),

                                      const SizedBox(width: 8),

                                      Expanded(
                                        child: Text(
                                          "$wName • $wPhone",
                                          style: const TextStyle(
                                              color: Colors.white),
                                        ),
                                      ),

                                      ElevatedButton(
                                        style: ElevatedButton.styleFrom(
                                          backgroundColor: Colors.green,
                                        ),
                                        onPressed: () {},
                                        child: const Text("Call"),
                                      )
                                    ],
                                  ),
                                );

                              }).toList()
                            ],
                          );
                        },
                      ),
                  ],
                ),
              );
            },
          );
        },
      ),
    );
  }
}