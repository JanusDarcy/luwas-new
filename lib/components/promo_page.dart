import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:luwas_travel_app/components/booking_form_page.dart';

class PromoPage extends StatelessWidget {
  const PromoPage({super.key});

  @override
  Widget build(BuildContext context) {
    final Color primaryBlue = const Color(0xFF003165);

    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: true, // ✅ show back arrow
        title: Text(
          "Promotions",
          style: GoogleFonts.poppins(fontWeight: FontWeight.bold),
        ),
        backgroundColor: primaryBlue,
        foregroundColor: Colors.white,
        elevation: 0,
        centerTitle: true,
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance.collection('promotions').snapshots(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
            return const Center(child: Text("No promotions available"));
          }

          final promos = snapshot.data!.docs;

          return ListView(
            padding: const EdgeInsets.all(16.0),
            children: [
              // 🔹 Hero Banner
              Container(
                height: 180,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(20),
                  image: DecorationImage(
                    image: NetworkImage(promos.first['bannerUrl'] ?? ""),
                    fit: BoxFit.cover,
                  ),
                ),
                child: Container(
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(20),
                    gradient: LinearGradient(
                      colors: [
                        Colors.black.withOpacity(0.4),
                        Colors.black.withOpacity(0.1)
                      ],
                      begin: Alignment.bottomCenter,
                      end: Alignment.topCenter,
                    ),
                  ),
                  child: Align(
                    alignment: Alignment.bottomLeft,
                    child: Padding(
                      padding: const EdgeInsets.all(16.0),
                      child: Text(
                        promos.first['title'] ?? "Promotions",
                        style: GoogleFonts.poppins(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 24),

              Text(
                "Featured Promotions",
                style: GoogleFonts.poppins(
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                ),
              ),

              const SizedBox(height: 12),

              // 🔹 Promo Cards
              ...promos.map((promo) {
                final data = promo.data() as Map<String, dynamic>;
                return _buildPromoCard(
                  context,
                  title: data['title'] ?? 'Untitled Promo',
                  description: data['description'] ?? '',
                  destinationId: data['destinationId'],
                  promoPrice: data['promoPrice'],
                );
              }),
            ],
          );
        },
      ),
    );
  }

  Widget _buildPromoCard(
    BuildContext context, {
    required String title,
    required String description,
    required String destinationId,
    int? promoPrice,
  }) {
    return Card(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      margin: const EdgeInsets.only(bottom: 16),
      child: ListTile(
        contentPadding: const EdgeInsets.all(16),
        leading: const Icon(Icons.local_offer, color: Colors.orange, size: 36),
        title: Text(title, style: GoogleFonts.poppins(fontWeight: FontWeight.bold)),
        subtitle: Text(description, style: GoogleFonts.poppins(fontSize: 14)),
        trailing: ElevatedButton(
          onPressed: () async {
            // 🔹 Fetch destination details from Firestore
            final destDoc = await FirebaseFirestore.instance
                .collection('destinations')
                .doc(destinationId)
                .get();

            if (!destDoc.exists) {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text("Destination not found")),
              );
              return;
            }

            final destination = destDoc.data()!;
            // Apply promo price if available
            if (promoPrice != null) {
              destination['price'] = promoPrice;
            }

            // Navigate to booking form
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => BookingFormPage(destination: destination),
              ),
            );
          },
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.blueAccent,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
          child: const Text(
            "Book Now",
            style: TextStyle(color: Colors.white),
          ),
        ),
      ),
    );
  }
}
