import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:provider/provider.dart';

import 'cart_provider.dart';
import 'cart_screen.dart';
import 'service_prices.dart';

class WorkersListPage extends StatefulWidget {
  final String category;
  final String service;

  const WorkersListPage({
    super.key,
    required this.category,
    required this.service,
  });

  @override
  State<WorkersListPage> createState() => _WorkersListPageState();
}

class _WorkersListPageState extends State<WorkersListPage> {

  static const Color gold   = Color(0xFFFFD54F);
  static const Color darkBg = Color(0xFF0F0F0F);
  static const Color cardBg = Color(0xFF1A1A1A);

  @override
  Widget build(BuildContext context) {

    final cart  = Provider.of<CartProvider>(context);
    final price = ServicePrices.getPrice(widget.service);

    return Scaffold(
      backgroundColor: darkBg,

      appBar: AppBar(
        backgroundColor: Colors.black,
        foregroundColor: gold,
        title: Text(widget.service),
      ),

      body: Stack(
        children: [

          /// 🔴 FIREBASE WORKERS STREAM
          StreamBuilder<QuerySnapshot>(
            stream: FirebaseFirestore.instance
                .collection('workers')
                .where('approved', isEqualTo: true)
                .where('category', isEqualTo: widget.category)
                .where('service', isEqualTo: widget.service)
                .snapshots(),

            builder: (context, snapshot){

              if(snapshot.connectionState == ConnectionState.waiting){
                return const Center(
                    child: CircularProgressIndicator());
              }

              if(!snapshot.hasData || snapshot.data!.docs.isEmpty){
                return const Center(
                  child: Text("No workers available",
                      style: TextStyle(color: Colors.white)),
                );
              }

              final workers = snapshot.data!.docs;

              return ListView.builder(
                padding: EdgeInsets.fromLTRB(
                    16,16,16, cart.totalQuantity>0?90:16),

                itemCount: workers.length,

                itemBuilder:(context,index){

                  final worker =
                      workers[index].data() as Map<String,dynamic>;

                  final itemId =
                      '${widget.category}||${widget.service}||${worker['phone']}';

                  final qty = cart.quantityOf(itemId);

                  return Card(
                    color: cardBg,
                    margin: const EdgeInsets.only(bottom:12),

                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                      side: const BorderSide(color: gold),
                    ),

                    child: Padding(
                      padding: const EdgeInsets.all(16),

                      child: Row(
                        children: [

                          /// WORKER INFO
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [

                                Text(worker['name'] ?? '',
                                    style: const TextStyle(
                                        color: Colors.white,
                                        fontWeight: FontWeight.bold,
                                        fontSize: 16)),

                                const SizedBox(height:4),

                                Text(worker['city'] ?? '',
                                    style: const TextStyle(
                                        color: Colors.white70)),

                                const SizedBox(height:4),

                                Text(worker['phone'] ?? '',
                                    style: const TextStyle(
                                        color: Colors.white70)),
                              ],
                            ),
                          ),

                          /// ADD BUTTON
                          qty==0
                              ? OutlinedButton(
                            onPressed:(){

                              cart.addItem(CartItem(
                                id:itemId,
                                service:worker['name'],
                                category:widget.category,
                                price:price,
                              ));

                            },
                            style:OutlinedButton.styleFrom(
                              foregroundColor: gold,
                              side: const BorderSide(color: gold),
                            ),
                            child:const Text("ADD"),
                          )

                              : Container(
                            decoration: BoxDecoration(
                                color: gold,
                                borderRadius: BorderRadius.circular(8)),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [

                                IconButton(
                                  icon: const Icon(Icons.remove,color:Colors.black),
                                  onPressed:()=>cart.decrement(itemId),
                                ),

                                Text('$qty',
                                    style: const TextStyle(
                                        color: Colors.black,
                                        fontWeight: FontWeight.bold)),

                                IconButton(
                                  icon: const Icon(Icons.add,color:Colors.black),
                                  onPressed:()=>cart.increment(itemId),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              );
            },
          ),

          /// CART FLOATING BAR
          if(cart.totalQuantity>0)
            Positioned(
              bottom:16,left:16,right:16,
              child:GestureDetector(
                onTap:()=>Navigator.push(context,
                    MaterialPageRoute(builder:(_)=>const CartScreen())),

                child:Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: const Color(0xFF48BB78),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child:Row(
                    children:[
                      Text('${cart.totalQuantity} items',
                          style:const TextStyle(color:Colors.white)),
                      const Spacer(),
                      Text('₹${cart.grandTotal}',
                          style:const TextStyle(color:Colors.white)),
                    ],
                  ),
                ),
              ),
            )
        ],
      ),
    );
  }
}