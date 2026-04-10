// lib/cart_screen.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'cart_provider.dart';
import 'payment_screen.dart';
import 'service_prices.dart';

class CartScreen extends StatelessWidget {
  const CartScreen({super.key});

  static const Color gold   = Color(0xFFFFD54F);
  static const Color darkBg = Color(0xFF0F0F0F);
  static const Color cardBg = Color(0xFF1A1A1A);
  static const Color green  = Color(0xFF48BB78);

  @override
  Widget build(BuildContext context) {
    final cart = Provider.of<CartProvider>(context);

    return Scaffold(
      backgroundColor: darkBg,
      appBar: AppBar(
        backgroundColor: Colors.black,
        iconTheme: const IconThemeData(color: gold),
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('My Bookings',
                style: TextStyle(
                    color: gold, fontWeight: FontWeight.bold, fontSize: 18)),
            Text(
              '${cart.totalQuantity} service${cart.totalQuantity != 1 ? 's' : ''} selected',
              style: const TextStyle(color: Colors.white54, fontSize: 12),
            ),
          ],
        ),
      ),
      body: cart.items.isEmpty ? _emptyCart(context) : _cartBody(context, cart),
    );
  }

  Widget _emptyCart(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.home_repair_service_outlined,
              size: 72, color: Colors.white24),
          const SizedBox(height: 16),
          const Text('No services selected',
              style: TextStyle(
                  color: Colors.white,
                  fontSize: 18,
                  fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          const Text('Go back and add services',
              style: TextStyle(color: Colors.white54)),
          const SizedBox(height: 24),
          ElevatedButton(
            onPressed: () => Navigator.pop(context),
            style: ElevatedButton.styleFrom(
              backgroundColor: gold,
              foregroundColor: Colors.black,
              padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 14),
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12)),
            ),
            child: const Text('Browse Services',
                style: TextStyle(fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }

  Widget _cartBody(BuildContext context, CartProvider cart) {
    final Map<String, List<CartItem>> grouped = {};
    for (final item in cart.items) {
      grouped.putIfAbsent(item.category, () => []).add(item);
    }

    return Column(
      children: [
        Expanded(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
            children: [
              // Summary banner
              Container(
                padding: const EdgeInsets.symmetric(
                    horizontal: 16, vertical: 12),
                decoration: BoxDecoration(
                  color: const Color(0xFF1A2E1A),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: green.withValues(alpha: 0.3)),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.check_circle, color: green, size: 20),
                    const SizedBox(width: 10),
                    Text(
                      '${cart.totalQuantity} service${cart.totalQuantity != 1 ? 's' : ''} · ₹${cart.grandTotal.toStringAsFixed(0)} total',
                      style: const TextStyle(
                          color: Colors.white70, fontSize: 13),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),

              // Items grouped by category
              ...grouped.entries.map((entry) => Container(
                    margin: const EdgeInsets.only(bottom: 14),
                    decoration: BoxDecoration(
                      color: cardBg,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: Colors.white10),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Padding(
                          padding:
                              const EdgeInsets.fromLTRB(14, 12, 14, 6),
                          child: Text(entry.key,
                              style: const TextStyle(
                                  color: gold,
                                  fontSize: 11,
                                  fontWeight: FontWeight.bold,
                                  letterSpacing: 0.8)),
                        ),
                        const Divider(height: 1, color: Colors.white10),
                        ...entry.value
                            .map((item) => _BookingItemRow(item: item)),
                      ],
                    ),
                  )),

              // Bill summary
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: cardBg,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: Colors.white10),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('BILL DETAILS',
                        style: TextStyle(
                            color: Colors.white38,
                            fontSize: 11,
                            letterSpacing: 2)),
                    const SizedBox(height: 12),
                    _billRow('Subtotal',  '₹${cart.subtotal.toStringAsFixed(0)}'),
                    _billRow('GST (5%)', '₹${cart.tax.toStringAsFixed(0)}'),
                    const Divider(color: Colors.white10, height: 20),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text('TOTAL',
                            style: TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.bold,
                                fontSize: 15)),
                        Text('₹${cart.grandTotal.toStringAsFixed(0)}',
                            style: const TextStyle(
                                color: gold,
                                fontWeight: FontWeight.bold,
                                fontSize: 18)),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),

        // ── Proceed to Payment button ───────────────────────────────────
        Container(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 28),
          color: Colors.black,
          child: SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: () => Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => PaymentScreen(cart: cart),
                ),
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: gold,
                foregroundColor: Colors.black,
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14)),
                elevation: 0,
              ),
              child: Text(
                'Proceed to Payment · ₹${cart.grandTotal.toStringAsFixed(0)}',
                style: const TextStyle(
                    fontSize: 16, fontWeight: FontWeight.bold),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _billRow(String label, String value) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 4),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(label,
                style: const TextStyle(
                    color: Colors.white54, fontSize: 13)),
            Text(value,
                style: const TextStyle(
                    color: Colors.white54, fontSize: 13)),
          ],
        ),
      );
}

// ── Booking item row with − qty + ──────────────────────────────────────────
class _BookingItemRow extends StatelessWidget {
  final CartItem item;

  const _BookingItemRow({required this.item});

  @override
  Widget build(BuildContext context) {
    final cart = Provider.of<CartProvider>(context, listen: false);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: const BoxDecoration(
          border: Border(bottom: BorderSide(color: Colors.white10))),
      child: Row(
        children: [
          const Icon(Icons.home_repair_service,
              color: Colors.white38, size: 18),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(item.service,
                    style: const TextStyle(
                        color: Colors.white, fontSize: 14)),
                Text(
                  '₹${item.price.toStringAsFixed(0)}/month',
                  style: const TextStyle(
                      color: Color(0xFFFFD54F), fontSize: 11),
                ),
              ],
            ),
          ),
          // − qty +
          Container(
            decoration: BoxDecoration(
                color: const Color(0xFFFFD54F),
                borderRadius: BorderRadius.circular(8)),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                InkWell(
                  onTap: () => cart.decrement(item.id),
                  borderRadius: const BorderRadius.horizontal(
                      left: Radius.circular(8)),
                  child: const Padding(
                    padding: EdgeInsets.symmetric(
                        horizontal: 10, vertical: 8),
                    child: Icon(Icons.remove,
                        color: Colors.black, size: 16),
                  ),
                ),
                Text('${item.quantity}',
                    style: const TextStyle(
                        color: Colors.black,
                        fontWeight: FontWeight.bold,
                        fontSize: 15)),
                InkWell(
                  onTap: () => cart.increment(item.id),
                  borderRadius: const BorderRadius.horizontal(
                      right: Radius.circular(8)),
                  child: const Padding(
                    padding: EdgeInsets.symmetric(
                        horizontal: 10, vertical: 8),
                    child: Icon(Icons.add,
                        color: Colors.black, size: 16),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}