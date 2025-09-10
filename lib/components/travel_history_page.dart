import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class TravelHistoryPage extends StatefulWidget {
  const TravelHistoryPage({Key? key}) : super(key: key);

  @override
  State<TravelHistoryPage> createState() => _TravelHistoryPageState();
}

class _TravelHistoryPageState extends State<TravelHistoryPage> {
  List<Map<String, dynamic>> userTrips = [];
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    fetchTrips();
  }

  Future<void> fetchTrips() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;

    try {
      final snapshot = await FirebaseFirestore.instance
          .collection('bookings')
          .where('userId', isEqualTo: user.uid)
          .orderBy('createdAt', descending: true)
          .get();

      final trips = snapshot.docs.map((doc) {
        final data = doc.data();
        data['id'] = doc.id;
        return data;
      }).toList();

      setState(() {
        userTrips = trips;
        isLoading = false;
      });
    } catch (e) {
      print('❌ Error fetching trips: $e');
      setState(() => isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF3F4F6),
      appBar: AppBar(
        backgroundColor: Colors.white,
        title: Text(
          'My Trips',
          style: GoogleFonts.poppins(
            color: Colors.black87,
            fontWeight: FontWeight.w600,
            fontSize: 18,
          ),
        ),
        centerTitle: true,
        elevation: 0.5,
      ),
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : userTrips.isEmpty
              ? Center(
                  child: Text(
                    'You haven’t booked any trips yet.',
                    style: GoogleFonts.poppins(fontSize: 16, color: Colors.grey[600]),
                  ),
                )
              : ListView.separated(
                  itemCount: userTrips.length,
                  padding: const EdgeInsets.all(16),
                  separatorBuilder: (_, __) => const SizedBox(height: 12),
                  itemBuilder: (context, index) {
                    final trip = userTrips[index];
                    final destination = trip['destination'] ?? trip['title'] ?? 'Unknown';
                    final date = trip['departureDate'] ?? 'N/A';
                    final status = trip['status'] ?? 'unknown';
                    final imageUrl = trip['imageUrl'];

                    return Container(
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(16),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black12,
                            blurRadius: 6,
                            offset: const Offset(0, 2),
                          ),
                        ],
                      ),
                      child: ListTile(
                        contentPadding: const EdgeInsets.all(12),
                        leading: ClipRRect(
                          borderRadius: BorderRadius.circular(10),
                          child: imageUrl != null && imageUrl.startsWith('http')
                              ? Image.network(imageUrl, height: 50, width: 50, fit: BoxFit.cover)
                              : Image.asset('assets/images/default.jpg', height: 50, width: 50, fit: BoxFit.cover),
                        ),
                        title: Text(destination, style: GoogleFonts.poppins(fontWeight: FontWeight.w500)),
                        subtitle: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(date, style: GoogleFonts.poppins(fontSize: 12)),
                            Text('Status: $status', style: GoogleFonts.poppins(fontSize: 12)),
                          ],
                        ),
                        trailing: const Icon(Icons.arrow_forward_ios_rounded, size: 16),
                        onTap: () {
                          // Optionally navigate to trip details
                        },
                      ),
                    );
                  },
                ),
    );
  }
}
