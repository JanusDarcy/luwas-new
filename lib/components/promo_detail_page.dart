import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'promo_booking_form_page.dart';
import 'map_tab.dart'; // ✅ import your MapTab widget

class PromoDetailPage extends StatelessWidget {
  final Map<String, dynamic> promo;
  const PromoDetailPage({super.key, required this.promo});

  @override
  Widget build(BuildContext context) {
    final double price = (promo['price'] ?? 0).toDouble();
    final double discount = (promo['discountPercentage'] ?? 0).toDouble();
    final double finalPrice =
        (promo['finalPrice'] ?? price - (price * discount / 100)).toDouble();

    final List<String> highlights =
        List<String>.from(promo['highlights'] ?? []);
    final String? endDate = promo['endDate'];

    final double latitude = (promo['latitude'] ?? 0).toDouble();
    final double longitude = (promo['longitude'] ?? 0).toDouble();

    return Scaffold(
      backgroundColor: Colors.grey[50],
      body: Stack(
        children: [
          CustomScrollView(
            slivers: [
              // 🔥 Hero Image
              SliverAppBar(
                expandedHeight: 280,
                pinned: true,
                flexibleSpace: FlexibleSpaceBar(
                  title: Text(
                    promo['title'] ?? "Promo Details",
                    style: GoogleFonts.poppins(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: Colors.white,
                    ),
                  ),
                  background: Stack(
                    fit: StackFit.expand,
                    children: [
                      Image.network(
                        promo['imageUrl'] ??
                            "https://via.placeholder.com/400x200",
                        fit: BoxFit.cover,
                        errorBuilder: (_, __, ___) => Container(
                          color: Colors.grey[300],
                          child: const Center(
                            child: Icon(Icons.image_not_supported,
                                size: 50, color: Colors.grey),
                          ),
                        ),
                      ),
                      Container(
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            colors: [
                              Colors.black.withOpacity(0.6),
                              Colors.transparent,
                            ],
                            begin: Alignment.bottomCenter,
                            end: Alignment.topCenter,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              // 📝 Promo Content
              SliverList(
                delegate: SliverChildListDelegate([
                  Padding(
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // 🎉 Title
                        Text(
                          promo['title'] ?? "Promo",
                          style: GoogleFonts.poppins(
                            fontSize: 24,
                            fontWeight: FontWeight.bold,
                            color: Colors.black87,
                          ),
                        ),
                        const SizedBox(height: 10),

                        // 📝 Description
                        Text(
                          promo['description'] ??
                              "No description available for this promotion.",
                          style: GoogleFonts.poppins(
                            fontSize: 15,
                            color: Colors.grey[700],
                            height: 1.5,
                          ),
                        ),
                        const SizedBox(height: 20),

                        // 💰 Pricing
                        Row(
                          children: [
                            if (price > finalPrice)
                              Text(
                                "₱${price.toStringAsFixed(2)}",
                                style: GoogleFonts.poppins(
                                  fontSize: 14,
                                  color: Colors.grey,
                                  decoration: TextDecoration.lineThrough,
                                ),
                              ),
                            const SizedBox(width: 12),
                            Text(
                              "₱${finalPrice.toStringAsFixed(2)}",
                              style: GoogleFonts.poppins(
                                fontSize: 22,
                                fontWeight: FontWeight.bold,
                                color: Colors.green[700],
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),

                        // 🔖 Discount Badge
                        if (discount > 0)
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 12, vertical: 6),
                            decoration: BoxDecoration(
                              color: Colors.redAccent,
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: Text(
                              "-${discount.toInt()}% OFF",
                              style: GoogleFonts.poppins(
                                color: Colors.white,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),

                        // 📅 Validity Dates
                        if (endDate != null)
                          Padding(
                            padding: const EdgeInsets.only(top: 12),
                            child: Text(
                              "Valid until ${DateTime.tryParse(endDate)?.toLocal().toString().split(' ')[0] ?? endDate}",
                              style: GoogleFonts.poppins(
                                  fontSize: 13, color: Colors.grey[600]),
                            ),
                          ),
                        const SizedBox(height: 30),

                        // 🌟 Highlights / Itinerary
                        if (highlights.isNotEmpty) ...[
                          Text(
                            "Promo Highlights / Itinerary",
                            style: GoogleFonts.poppins(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              color: Colors.black87,
                            ),
                          ),
                          const SizedBox(height: 12),
                          Column(
                            children: highlights.asMap().entries.map((entry) {
                              final idx = entry.key;
                              final text = entry.value;
                              return Container(
                                margin: const EdgeInsets.only(bottom: 12),
                                child: Row(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    CircleAvatar(
                                      radius: 14,
                                      backgroundColor: Colors.blue[50],
                                      child: Text(
                                        "${idx + 1}",
                                        style: GoogleFonts.poppins(
                                          color: Colors.blue[700],
                                          fontWeight: FontWeight.bold,
                                          fontSize: 13,
                                        ),
                                      ),
                                    ),
                                    const SizedBox(width: 12),
                                    Expanded(
                                      child: Text(
                                        text,
                                        style: GoogleFonts.poppins(
                                          fontSize: 14,
                                          color: Colors.black87,
                                          height: 1.4,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              );
                            }).toList(),
                          ),
                          const SizedBox(height: 30),
                        ],

                        // ✅ Why Book Section
                        Text(
                          "Why Book This Promo?",
                          style: GoogleFonts.poppins(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: Colors.black87,
                          ),
                        ),
                        const SizedBox(height: 12),
                        Column(
                          children: [
                            _buildHighlight(Icons.local_offer,
                                "Exclusive discounted package"),
                            _buildHighlight(Icons.calendar_today,
                                "Limited-time availability"),
                            _buildHighlight(Icons.star,
                                "Highly rated by travelers"),
                            _buildHighlight(Icons.check_circle,
                                "Instant booking confirmation"),
                          ],
                        ),
                        const SizedBox(height: 30),

                        // 🗺️ Map Section BELOW "Why Book"
                        if (latitude != 0 && longitude != 0) ...[
                          Text(
                            "Location",
                            style: GoogleFonts.poppins(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              color: Colors.black87,
                            ),
                          ),
                          const SizedBox(height: 12),
                          SizedBox(
                            height: 220,
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(12),
                              child: MapTab(
                                latitude: latitude,
                                longitude: longitude,
                              ),
                            ),
                          ),
                          const SizedBox(height: 30),
                        ],
                        const SizedBox(height: 100),
                      ],
                    ),
                  ),
                ]),
              ),
            ],
          ),

          // 📌 Sticky Booking Bar
          Positioned(
            bottom: 0,
            left: 0,
            right: 0,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius:
                    const BorderRadius.vertical(top: Radius.circular(20)),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.08),
                    blurRadius: 10,
                    offset: const Offset(0, -4),
                  ),
                ],
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text("Final Price",
                          style: GoogleFonts.poppins(
                              fontSize: 14, color: Colors.grey[600])),
                      Text(
                        "₱${finalPrice.toStringAsFixed(2)}",
                        style: GoogleFonts.poppins(
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                          color: Colors.green[700],
                        ),
                      ),
                    ],
                  ),
                  ElevatedButton(
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => PromoBookingFormPage(promo: promo),
                        ),
                      );
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF003165),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      padding: const EdgeInsets.symmetric(
                          horizontal: 40, vertical: 14),
                    ),
                    child: Text(
                      "Book Now",
                      style: GoogleFonts.poppins(
                        fontSize: 16,
                        color: Colors.white,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  )
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHighlight(IconData icon, String text) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          Icon(icon, size: 20, color: Colors.blueAccent),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              text,
              style: GoogleFonts.poppins(fontSize: 14, color: Colors.black87),
            ),
          ),
        ],
      ),
    );
  }
}
