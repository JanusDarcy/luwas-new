import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'destination_booking_form_page.dart';

class DestinationDetailPage extends StatefulWidget {
  final Map<String, dynamic> destination;

  const DestinationDetailPage({super.key, required this.destination});

  @override
  State<DestinationDetailPage> createState() => _DestinationDetailPageState();
}

class _DestinationDetailPageState extends State<DestinationDetailPage>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  final primaryBlue = const Color(0xFF003165);

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this); // ✅ 3 Tabs now
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final destination = widget.destination;
    final double? price = destination['price']?.toDouble();
    final NumberFormat currencyFormatter =
        NumberFormat.currency(locale: 'en_PH', symbol: '₱');
    final String formattedPrice =
        price != null ? currencyFormatter.format(price) : 'Price N/A';

    final double latitude =
        (destination['latitude'] is num) ? destination['latitude'].toDouble() : 14.5995;
    final double longitude =
        (destination['longitude'] is num) ? destination['longitude'].toDouble() : 120.9842;

    return Scaffold(
      backgroundColor: Colors.grey[50],
      body: Stack(
        children: [
          CustomScrollView(
            slivers: [
              // 🔹 Hero Section
              SliverAppBar(
                expandedHeight: 350,
                pinned: true,
                backgroundColor: Colors.transparent,
                elevation: 0,
                leading: Padding(
                  padding: const EdgeInsets.all(8.0),
                  child: CircleAvatar(
                    backgroundColor: Colors.white.withOpacity(0.8),
                    child: IconButton(
                      icon: const Icon(Icons.arrow_back_ios, color: Colors.black),
                      onPressed: () => Navigator.pop(context),
                    ),
                  ),
                ),
                flexibleSpace: FlexibleSpaceBar(
                  background: Stack(
                    fit: StackFit.expand,
                    children: [
                      Hero(
                        tag: destination['id'] ?? destination['title'],
                        child: Image.network(
                          destination['image'] ?? "",
                          fit: BoxFit.cover,
                          errorBuilder: (_, __, ___) => Image.asset(
                            "assets/images/fallback.jpg",
                            fit: BoxFit.cover,
                          ),
                        ),
                      ),
                      Container(
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            colors: [Colors.black.withOpacity(0.2), Colors.black.withOpacity(0.6)],
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                          ),
                        ),
                      ),
                      Positioned(
                        bottom: 20,
                        left: 20,
                        right: 20,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              destination['title'] ?? "Unknown Destination",
                              style: GoogleFonts.poppins(
                                fontSize: 28,
                                fontWeight: FontWeight.bold,
                                color: Colors.white,
                              ),
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                            ),
                            const SizedBox(height: 8),
                            Row(
                              children: [
                                const Icon(Icons.location_on, color: Colors.white, size: 20),
                                const SizedBox(width: 5),
                                Text(
                                  destination['location'] ?? 'Philippines',
                                  style: GoogleFonts.poppins(
                                    fontSize: 16,
                                    color: Colors.white70,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              // 🔹 Tabs + Content
              SliverList(
                delegate: SliverChildListDelegate([
                  Padding(
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Tabs
                        TabBar(
                          controller: _tabController,
                          labelColor: primaryBlue,
                          unselectedLabelColor: Colors.grey,
                          indicatorColor: primaryBlue,
                          labelStyle: GoogleFonts.poppins(
                              fontWeight: FontWeight.w600, fontSize: 16),
                          tabs: const [
                            Tab(text: 'Overview'),
                            Tab(text: 'Gallery'),
                            Tab(text: 'Reviews'),
                          ],
                        ),
                        const SizedBox(height: 20),

                        // Tab Views
                        SizedBox(
                          height: MediaQuery.of(context).size.height * 0.7,
                          child: TabBarView(
                            controller: _tabController,
                            children: [
                              _buildOverviewTab(destination, latitude, longitude),
                              _buildGalleryTab(destination),
                              _buildReviewsTab(destination),
                            ],
                          ),
                        ),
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
            child: _buildBottomBookingBar(context, formattedPrice),
          ),
        ],
      ),
    );
  }

  /// 🔹 Overview Tab
  Widget _buildOverviewTab(Map<String, dynamic> destination, double lat, double lng) {
    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(destination['description'] ?? "No description available.",
              style: GoogleFonts.poppins(fontSize: 15, height: 1.5)),
          const SizedBox(height: 16),

          // Tags
          if (destination['tags'] != null && (destination['tags'] as List).isNotEmpty)
            Wrap(
              spacing: 8,
              children: (destination['tags'] as List).map((tag) {
                return Chip(
                  label: Text(tag, style: GoogleFonts.poppins(color: primaryBlue)),
                  backgroundColor: primaryBlue.withOpacity(0.1),
                );
              }).toList(),
            ),
          const SizedBox(height: 20),

          // Weather Insights
          Card(
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            elevation: 2,
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text("Weather Insights",
                      style: GoogleFonts.poppins(
                          fontSize: 18, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 8),
                  Text("Best time to visit ${destination['title'] ?? ''} is during the dry season (Nov–May).",
                      style: GoogleFonts.poppins(fontSize: 14)),
                  const SizedBox(height: 8),
                  Row(
                    children: const [
                      Icon(Icons.wb_sunny, color: Colors.orange, size: 20),
                      SizedBox(width: 5),
                      Text("28°C · Mostly Sunny"),
                    ],
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 20),

          // Map
          Text("Location", style: GoogleFonts.poppins(fontSize: 18, fontWeight: FontWeight.bold)),
          const SizedBox(height: 10),
          SizedBox(
            height: 200,
            child: FlutterMap(
              options: MapOptions(center: LatLng(lat, lng), zoom: 12),
              children: [
                TileLayer(
                  urlTemplate: "https://{s}.tile.openstreetmap.org/{z}/{x}/{y}.png",
                  subdomains: const ['a', 'b', 'c'],
                ),
                MarkerLayer(markers: [
                  Marker(
                    point: LatLng(lat, lng),
                    width: 40,
                    height: 40,
                    child: const Icon(Icons.location_pin, color: Colors.red, size: 40),
                  ),
                ])
              ],
            ),
          ),
        ],
      ),
    );
  }

  /// 🔹 Gallery Tab
  Widget _buildGalleryTab(Map<String, dynamic> destination) {
    final List images = destination['gallery'] ?? [];
    if (images.isEmpty) {
      return Center(child: Text("No gallery available",
          style: GoogleFonts.poppins(color: Colors.grey)));
    }
    return ListView(
      scrollDirection: Axis.horizontal,
      children: images.map((img) {
        return Container(
          margin: const EdgeInsets.only(right: 10),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(16),
            child: Image.network(
              img,
              width: 250,
              fit: BoxFit.cover,
              errorBuilder: (_, __, ___) => Image.asset("assets/images/fallback.jpg"),
            ),
          ),
        );
      }).toList(),
    );
  }

  /// 🔹 Reviews Tab
  Widget _buildReviewsTab(Map<String, dynamic> destination) {
    final List reviews = destination['reviews'] ?? [];
    if (reviews.isEmpty) {
      return Center(
        child: Text("No reviews yet", style: GoogleFonts.poppins(color: Colors.grey)),
      );
    }
    return ListView.builder(
      itemCount: reviews.length,
      itemBuilder: (context, index) {
        final review = reviews[index];
        return ListTile(
          leading: CircleAvatar(
            backgroundColor: primaryBlue.withOpacity(0.1),
            child: const Icon(Icons.person, color: Colors.blue),
          ),
          title: Text(review['user'] ?? "Anonymous",
              style: GoogleFonts.poppins(fontWeight: FontWeight.bold)),
          subtitle: Text(review['comment'] ?? "",
              style: GoogleFonts.poppins(fontSize: 14)),
          trailing: Row(
            mainAxisSize: MainAxisSize.min,
            children: List.generate(
              review['rating'] ?? 0,
              (i) => const Icon(Icons.star, color: Colors.amber, size: 16),
            ),
          ),
        );
      },
    );
  }

  /// 🔹 Bottom Booking Bar
  Widget _buildBottomBookingBar(BuildContext context, String formattedPrice) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 15),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 10,
            offset: const Offset(0, -5),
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
              const Text("Total Cost:",
                  style: TextStyle(fontSize: 14, color: Colors.grey)),
              Text(formattedPrice,
                  style: GoogleFonts.poppins(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                      color: primaryBlue)),
            ],
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => DestinationBookingFormPage(
                    destinationId: widget.destination['id'],
                  ),
                ),
              );
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: primaryBlue,
              padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 15),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            ),
            child: const Text("Book Now",
                style: TextStyle(fontSize: 16, color: Colors.white)),
          ),
        ],
      ),
    );
  }
}
