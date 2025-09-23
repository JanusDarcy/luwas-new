import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:luwas_travel_app/theme/app_text_style.dart';
import 'package:luwas_travel_app/components/itinerary_booking_form_page.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';

class TripDetailsPage extends StatefulWidget {
  final Map<String, dynamic> trip;
  const TripDetailsPage({super.key, required this.trip});

  @override
  State<TripDetailsPage> createState() => _TripDetailsPageState();
}

class _TripDetailsPageState extends State<TripDetailsPage>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  String selectedGroupSize = 'Group of 6';
  final primaryBlue = const Color(0xFF003165);

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  int _getGroupMultiplier(String groupSize) {
    switch (groupSize) {
      case 'Group of 2-3':
        return 3;
      case 'Group of 4-5':
        return 5;
      case 'Group of 6':
        return 6;
      default:
        return 1;
    }
  }

  @override
  Widget build(BuildContext context) {
    final trip = widget.trip;

    // ✅ Pricing logic
    final basePrice = (trip['price'] is num)
        ? (trip['price'] as num).toDouble()
        : double.tryParse(trip['price'].toString()) ?? 0.0;

    final totalPrice = basePrice * _getGroupMultiplier(selectedGroupSize);
    final formattedPrice =
        NumberFormat.currency(locale: 'en_PH', symbol: '₱').format(totalPrice);

    // ✅ Coordinates
    final double latitude =
        (trip['latitude'] is num) ? trip['latitude'].toDouble() : 14.5995;
    final double longitude =
        (trip['longitude'] is num) ? trip['longitude'].toDouble() : 120.9842;

    return Scaffold(
      backgroundColor: Colors.white,
      body: Stack(
        children: [
          CustomScrollView(
            slivers: [
              // 🔹 Hero Image
              SliverAppBar(
                expandedHeight: 280,
                pinned: true,
                backgroundColor: Colors.transparent,
                elevation: 0,
                leading: IconButton(
                  icon: const Icon(Icons.arrow_back_ios, color: Colors.white),
                  onPressed: () => Navigator.of(context).pop(),
                ),
                flexibleSpace: FlexibleSpaceBar(
                  background: Stack(
                    fit: StackFit.expand,
                    children: [
                      Image.network(
                        trip['image'] ??
                            "https://via.placeholder.com/400x200.png?text=Itinerary",
                        fit: BoxFit.cover,
                        errorBuilder: (_, __, ___) =>
                            const Icon(Icons.image, size: 50, color: Colors.grey),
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

              // 🔹 Content
              SliverList(
                delegate: SliverChildListDelegate([
                  Padding(
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Title
                        Text(
                          trip['title'] ?? "Itinerary",
                          style: GoogleFonts.poppins(
                            fontSize: 24,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 6),

                        // Departure
                        Text(
                          "Departing from ${trip['departure'] ?? 'TBA'}",
                          style: GoogleFonts.poppins(
                            fontSize: 14,
                            color: Colors.grey[600],
                          ),
                        ),
                        const SizedBox(height: 10),

                        // Rating
                        Row(
                          children: [
                            const Icon(Icons.star,
                                size: 18, color: Colors.amber),
                            const SizedBox(width: 4),
                            Text(
                              "${trip['rating'] ?? '4.8'} (${trip['reviews'] ?? '0'} reviews)",
                              style: GoogleFonts.poppins(
                                fontSize: 14,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 10),

                        // Tags
                        Wrap(
                          spacing: 6,
                          runSpacing: 4,
                          children:
                              (trip['tags'] as List<dynamic>? ?? []).map((tag) {
                            return Chip(
                              label: Text(tag,
                                  style: GoogleFonts.poppins(
                                    fontSize: 12,
                                    color: primaryBlue,
                                  )),
                              backgroundColor: primaryBlue.withOpacity(0.1),
                              side: BorderSide(
                                  color: primaryBlue.withOpacity(0.2)),
                            );
                          }).toList(),
                        ),
                        const SizedBox(height: 20),

                        // Group size
                        Text("Select Group Size",
                            style: GoogleFonts.poppins(
                                fontSize: 16, fontWeight: FontWeight.w600)),
                        const SizedBox(height: 10),
                        Wrap(
                          spacing: 10,
                          children: [
                            'Group of 2-3',
                            'Group of 4-5',
                            'Group of 6'
                          ].map((group) {
                            final isSelected = selectedGroupSize == group;
                            return ChoiceChip(
                              label: Text(
                                group,
                                style: GoogleFonts.poppins(
                                  fontSize: 14,
                                  color:
                                      isSelected ? Colors.white : primaryBlue,
                                ),
                              ),
                              selected: isSelected,
                              selectedColor: primaryBlue,
                              backgroundColor: primaryBlue.withOpacity(0.1),
                              onSelected: (_) {
                                setState(() {
                                  selectedGroupSize = group;
                                });
                              },
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 12, vertical: 8),
                            );
                          }).toList(),
                        ),
                        const SizedBox(height: 24),

                        // Tabs
                        TabBar(
                          controller: _tabController,
                          labelColor: primaryBlue,
                          unselectedLabelColor: Colors.grey,
                          indicatorColor: primaryBlue,
                          tabs: const [
                            Tab(text: "Overview"),
                            Tab(text: "Itinerary Details"),
                          ],
                        ),
                        SizedBox(
                          height: 400,
                          child: TabBarView(
                            controller: _tabController,
                            children: [
                              _buildOverviewTab(trip),
                              _buildItineraryTab(trip),
                            ],
                          ),
                        ),
                        const SizedBox(height: 20),

                        // Map
                        if (latitude != 0 && longitude != 0)
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text("Location",
                                  style: GoogleFonts.poppins(
                                      fontSize: 18,
                                      fontWeight: FontWeight.bold)),
                              const SizedBox(height: 10),
                              SizedBox(
                                height: 200,
                                child: FlutterMap(
                                  options: MapOptions(
                                    center: LatLng(latitude, longitude),
                                    zoom: 12.5,
                                  ),
                                  children: [
                                    TileLayer(
                                      urlTemplate:
                                          "https://{s}.tile.openstreetmap.org/{z}/{x}/{y}.png",
                                      subdomains: const ['a', 'b', 'c'],
                                    ),
                                    MarkerLayer(markers: [
                                      Marker(
                                        point: LatLng(latitude, longitude),
                                        width: 40,
                                        height: 40,
                                        child: const Icon(Icons.location_pin,
                                            color: Colors.red, size: 40),
                                      ),
                                    ])
                                  ],
                                ),
                              ),
                            ],
                          ),
                        const SizedBox(height: 100),
                      ],
                    ),
                  ),
                ]),
              ),
            ],
          ),

          // 🔹 Bottom Booking Bar
          Positioned(
            bottom: 0,
            left: 0,
            right: 0,
            child: Container(
              padding:
                  const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius:
                    const BorderRadius.vertical(top: Radius.circular(20)),
                boxShadow: [
                  BoxShadow(
                      color: Colors.black.withOpacity(0.08), blurRadius: 10),
                ],
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(formattedPrice,
                      style: GoogleFonts.poppins(
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                          color: primaryBlue)),
                  ElevatedButton(
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => ItineraryBookingFormPage(
                            itinerary: {
                              ...trip,
                              'groupSize': selectedGroupSize,
                            },
                          ),
                        ),
                      );
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: primaryBlue,
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12)),
                      padding: const EdgeInsets.symmetric(
                          horizontal: 30, vertical: 14),
                    ),
                    child: Text("Book Now",
                        style: GoogleFonts.poppins(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                            color: Colors.white)),
                  )
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  // 🔹 Overview Tab
  Widget _buildOverviewTab(Map<String, dynamic> trip) {
    return Padding(
      padding: const EdgeInsets.only(top: 16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text("Duration: ${trip['duration'] ?? 'N/A'}",
              style: GoogleFonts.poppins(
                  fontSize: 16, fontWeight: FontWeight.w600)),
          const SizedBox(height: 8),
          Text(trip['description'] ?? 'No description provided.',
              style: GoogleFonts.poppins(fontSize: 14, height: 1.5)),
          const SizedBox(height: 16),
          _buildDetailRow(Icons.delivery_dining, 'Departure Type: Pick-up'),
          _buildDetailRow(Icons.cancel, 'Free cancellation (24 hours notice)'),
          _buildDetailRow(Icons.check_circle, '24-hour confirmation'),
          _buildDetailRow(Icons.group, 'Group size: 1 to 100'),
        ],
      ),
    );
  }

  // 🔹 Itinerary Tab (from Firestore `highlights`)
  Widget _buildItineraryTab(Map<String, dynamic> trip) {
    final List<dynamic> highlights = trip['highlights'] ?? [];

    if (highlights.isEmpty) {
      return Center(
        child: Text("No itinerary details available",
            style: GoogleFonts.poppins(fontSize: 14, color: Colors.grey)),
      );
    }

    return ListView.builder(
      itemCount: highlights.length,
      padding: const EdgeInsets.only(top: 16),
      itemBuilder: (context, index) {
        final detail = highlights[index].toString();
        return ListTile(
          leading: CircleAvatar(
            backgroundColor: primaryBlue.withOpacity(0.1),
            child: Text(
              "${index + 1}",
              style:
                  GoogleFonts.poppins(fontSize: 14, fontWeight: FontWeight.bold, color: primaryBlue),
            ),
          ),
          title: Text("Day ${index + 1}",
              style: GoogleFonts.poppins(
                  fontSize: 16, fontWeight: FontWeight.w600)),
          subtitle: Text(detail,
              style: GoogleFonts.poppins(
                  fontSize: 13, color: Colors.grey[700])),
        );
      },
    );
  }

  // 🔹 Row Helper
  Widget _buildDetailRow(IconData icon, String text) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4.0),
      child: Row(
        children: [
          Icon(icon, size: 20, color: primaryBlue),
          const SizedBox(width: 10),
          Expanded(
              child: Text(text,
                  style: GoogleFonts.poppins(fontSize: 14, height: 1.3))),
        ],
      ),
    );
  }
}
