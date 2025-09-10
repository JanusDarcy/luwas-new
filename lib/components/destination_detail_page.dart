// ✅ Updated DestinationDetailPage to pass complete destination data to BookingFormPage
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'booking_form_page.dart';

class DestinationDetailPage extends StatefulWidget {
  final String destinationId;
  const DestinationDetailPage({super.key, required this.destinationId});

  @override
  State<DestinationDetailPage> createState() => _DestinationDetailPageState();
}

class _DestinationDetailPageState extends State<DestinationDetailPage> {
  DocumentSnapshot? destinationData;
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    fetchDestinationDetails();
  }

  Future<void> fetchDestinationDetails() async {
    try {
      final doc = await FirebaseFirestore.instance
          .collection('destinations')
          .doc(widget.destinationId)
          .get();
      if (doc.exists) {
        setState(() {
          destinationData = doc;
          isLoading = false;
        });
      } else {
        throw Exception("Destination not found.");
      }
    } catch (e) {
      print('❌ Error loading destination detail: $e');
      setState(() {
        isLoading = false;
        destinationData = null;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    if (isLoading) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    if (destinationData == null) {
      return Scaffold(
        appBar: AppBar(
          title: Text("Destination", style: GoogleFonts.poppins()),
        ),
        body: const Center(
          child: Text('Destination not found.'),
        ),
      );
    }

    final data = destinationData!.data() as Map<String, dynamic>;
    final String imageUrl = data['imageUrl'] ?? '';
    final String title = data['title'] ?? 'Destination';
    final String description = data['description'] ?? '';
    final double rating = (data['rating'] ?? 0.0).toDouble();
    final int price = (data['price'] ?? 0);

    final bool hasValidImage = imageUrl.isNotEmpty && imageUrl.startsWith('http');

    return Scaffold(
      appBar: AppBar(
        title: Text(title, style: GoogleFonts.poppins()),
        backgroundColor: Colors.blueAccent,
        foregroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            hasValidImage
                ? Image.network(
                    imageUrl,
                    width: double.infinity,
                    height: 250,
                    fit: BoxFit.cover,
                    errorBuilder: (context, error, stackTrace) =>
                        const Center(child: Icon(Icons.broken_image, size: 48, color: Colors.grey)),
                  )
                : const Center(
                    child: Padding(
                      padding: EdgeInsets.symmetric(vertical: 40),
                      child: Icon(Icons.image_not_supported, size: 48, color: Colors.grey),
                    ),
                  ),
            Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: GoogleFonts.poppins(
                      fontSize: 28,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Icon(Icons.star_rounded, color: Colors.amber[400], size: 20),
                      const SizedBox(width: 4),
                      Text(
                        rating.toStringAsFixed(1),
                        style: GoogleFonts.poppins(fontSize: 16),
                      ),
                      const SizedBox(width: 16),
                      Text(
                        '₱${NumberFormat('#,###').format(price)} per person',
                        style: GoogleFonts.poppins(
                          fontSize: 16,
                          color: Colors.green[700],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Text(
                    description,
                    style: GoogleFonts.poppins(fontSize: 16, color: Colors.grey[800]),
                  ),
                  const SizedBox(height: 24),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        backgroundColor: Colors.blueAccent,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      ),
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => BookingFormPage(
                              destination: {
                                'id': widget.destinationId,
                                'title': title,
                                'price': price,
                              },
                            ),
                          ),
                        );
                      },
                      child: Text('Book Now', style: GoogleFonts.poppins(fontSize: 16, color: Colors.white)),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
