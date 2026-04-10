// lib/service_prices.dart
// ── Central price list for all services (per month) ──────────────────────
// Change any price here and it reflects everywhere in the app

class ServicePrices {
  static const Map<String, double> prices = {
    // EDUCATION & SKILL SUPPORT
    'School Tuition (1–10)':   500,
    'Inter / Degree Tuition':  800,
    'Competitive Coaching':    1200,
    'Home Tuition':            600,
    'Computer Basics':         400,
    'Spoken English':          500,
    'Tailoring':               300,
    'Electrician Training':    700,

    // HOME & DAILY SERVICES
    'Plumber':                 299,
    'Electrician':             349,
    'Carpenter':               399,
    'General Repair':          249,

    // FOOD & EVENTS
    'Server / Catering Staff': 800,
    'Chef / Cook':             1500,
    'Tent House':              5000,
    'Chairs & Tables':         2000,
    'Sound System':            3000,

    // AGRICULTURE & RURAL SUPPORT
    'Farm Labour':             400,
    'Tractor Booking':         1200,
    'Sprayer':                 600,
    'Thresher':                900,
    'Veterinary Services':     500,
    'Cow / Buffalo Caretaker': 800,

    // TRANSPORT & DELIVERY
    'Goods Transport':         999,
    'Local Delivery Boy':      299,
    'Village Auto / Tractor Transport': 500,
  };

  // Get price for a service, default 0 if not found
  static double getPrice(String service) => prices[service] ?? 0.0;

  // Price label shown on UI
  static String getLabel(String service) {
    final p = getPrice(service);
    if (p == 0) return 'Price on request';
    return '₹${p.toStringAsFixed(0)}/month';
  }
}