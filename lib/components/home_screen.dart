import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import 'package:luwas_travel_app/screens/profile_page.dart';
import 'package:luwas_travel_app/components/travel_history_page.dart';
import 'package:luwas_travel_app/components/destination_page.dart';
import 'package:luwas_travel_app/components/destination_detail_page.dart';
import 'package:luwas_travel_app/components/trip_details_page.dart';
import 'package:luwas_travel_app/theme/app_text_style.dart';
import 'package:luwas_travel_app/components/chat_support_page.dart';
import 'package:luwas_travel_app/components/promo_page.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _selectedIndex = 0;

  List<Map<String, dynamic>> discoverSections = [];
  List<Map<String, dynamic>> itineraries = [];

  String userName = "Traveler";
  String userLocation = "Philippines";
  String userPhotoUrl = "";

  final List<Map<String, dynamic>> pastTripsShortList = const [
    {"location": "Siargao", "image": "assets/images/siargao.webp"},
    {"location": "Boracay", "image": "assets/images/boracay.jpg"},
    {"location": "Palawan", "image": "assets/images/palawan.jpg"},
  ];

  final List<Map<String, dynamic>> bottomNavItems = const [
    {"title": "Home", "icon": Icons.home},
    {"title": "Explore", "icon": Icons.search},
    {"title": "Promo", "icon": Icons.local_offer},
    {"title": "Itinerary", "icon": Icons.calendar_month},
    {"title": "Profile", "icon": Icons.person},
  ];

  @override
  void initState() {
    super.initState();
    fetchDiscoverSections();
    fetchItineraries();
  }

  void fetchDiscoverSections() async {
    final snapshot =
        await FirebaseFirestore.instance.collection('destinations').get();
    setState(() {
      discoverSections = snapshot.docs.map((doc) {
        final data = doc.data();
        return {
          "id": doc.id, // ✅ pass Firestore ID
          "title": data['name'] ?? '',
          "image": data['imageUrl'] ?? 'assets/images/fallback.jpg',
        };
      }).toList();
    });
  }

  void fetchItineraries() async {
    final snapshot =
        await FirebaseFirestore.instance.collection('itineraries').get();
    setState(() {
      itineraries = snapshot.docs.map((doc) => doc.data()).toList();
    });
  }

  void _onItemTapped(int index) {
    setState(() => _selectedIndex = index);

    if (index == 2) {
      // Promo → open as pushed page
      Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => const PromoPage()),
      );
      return;
    }
    if (index == 4) {
      // Profile → open as pushed page
      Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => const ProfilePage()),
      );
      return;
    }
  }

  @override
  Widget build(BuildContext context) {
    final Color primaryBlue = Theme.of(context).primaryColor;

    final List<Widget> pages = [
      _buildHomeContent(primaryBlue),
      const DestinationPage(),
      Container(), // Promo handled by push
      const TravelHistoryPage(),
      Container(), // Profile handled by push
    ];

    return Scaffold(
      backgroundColor: const Color(0xFFE0F2F7),
      body: pages[_selectedIndex],

      floatingActionButton: FloatingActionButton(
        backgroundColor: primaryBlue,
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const ChatSupportPage()),
          );
        },
        child: const Icon(Icons.chat, color: Colors.white),
      ),

      bottomNavigationBar: _buildCustomBottomNavBar(primaryBlue),
    );
  }

  Widget _buildHomeContent(Color primaryBlue) {
    return CustomScrollView(
      slivers: [
        SliverAppBar(
          expandedHeight: 0,
          floating: true,
          backgroundColor: Colors.transparent,
          elevation: 0,
          actions: [
            Padding(
              padding: const EdgeInsets.only(right: 16.0),
              child: Row(
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(userName,
                          style: AppTextStyle.semiBold(
                              fontSize: 16, color: Colors.black87)),
                      Text("📍 $userLocation",
                          style: AppTextStyle.regular(
                              fontSize: 12, color: Colors.grey[600])),
                    ],
                  ),
                  const SizedBox(width: 8),
                  CircleAvatar(
                    radius: 24,
                    backgroundColor: Colors.blue.shade700,
                    backgroundImage: userPhotoUrl.isNotEmpty
                        ? NetworkImage(userPhotoUrl)
                        : null,
                    child: userPhotoUrl.isEmpty
                        ? Text(
                            userName[0],
                            style: const TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.bold),
                          )
                        : null,
                  ),
                ],
              ),
            ),
          ],
        ),

        SliverPadding(
          padding: const EdgeInsets.all(16.0),
          sliver: SliverList(
            delegate: SliverChildListDelegate([
              // Featured Itineraries
              Text("Featured Itineraries",
                  style: AppTextStyle.bold(fontSize: 22)),
              const SizedBox(height: 12),
              SizedBox(
                height: 200,
                child: itineraries.isEmpty
                    ? const Center(child: CircularProgressIndicator())
                    : ListView.builder(
                        scrollDirection: Axis.horizontal,
                        itemCount: itineraries.length,
                        itemBuilder: (context, index) {
                          final trip = itineraries[index];
                          return GestureDetector(
                            onTap: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                    builder: (_) =>
                                        TripDetailsPage(trip: trip)),
                              );
                            },
                            child: Container(
                              width: 280,
                              margin: const EdgeInsets.only(right: 16),
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(20),
                                boxShadow: [
                                  BoxShadow(
                                      color: Colors.black26, blurRadius: 8)
                                ],
                              ),
                              child: ClipRRect(
                                borderRadius: BorderRadius.circular(20),
                                child: Stack(
                                  children: [
                                    Image.network(trip['image'],
                                        width: 280,
                                        height: 200,
                                        fit: BoxFit.cover),
                                    Container(
                                      decoration: BoxDecoration(
                                        gradient: LinearGradient(
                                          begin: Alignment.topCenter,
                                          end: Alignment.bottomCenter,
                                          colors: [
                                            Colors.transparent,
                                            Colors.black54
                                          ],
                                        ),
                                      ),
                                    ),
                                    Positioned(
                                      bottom: 16,
                                      left: 16,
                                      child: Text(trip['title'] ?? "Unknown",
                                          style: AppTextStyle.bold(
                                              color: Colors.white,
                                              fontSize: 18)),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          );
                        }),
              ),
              const SizedBox(height: 24),

              // Discover
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text("Discover", style: AppTextStyle.bold(fontSize: 22)),
                  TextButton(
                    onPressed: () => Navigator.push(
                        context,
                        MaterialPageRoute(
                            builder: (_) => const DestinationPage())),
                    child: Text("See more",
                        style: AppTextStyle.semiBold(color: primaryBlue)),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              SizedBox(
                height: 200,
                child: discoverSections.isEmpty
                    ? const Center(child: CircularProgressIndicator())
                    : ListView.builder(
                        scrollDirection: Axis.horizontal,
                        itemCount: discoverSections.length,
                        itemBuilder: (context, index) {
                          final item = discoverSections[index];
                          return Padding(
                            padding: const EdgeInsets.only(right: 16),
                            child: _buildDiscoverCard(context, item),
                          );
                        }),
              ),
              const SizedBox(height: 24),

              // Travel History
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text("Travel History",
                      style: AppTextStyle.bold(fontSize: 22)),
                  TextButton(
                    onPressed: () => Navigator.push(
                        context,
                        MaterialPageRoute(
                            builder: (_) => const TravelHistoryPage())),
                    child: Text("See more",
                        style: AppTextStyle.semiBold(color: primaryBlue)),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              SizedBox(
                height: 200,
                child: ListView.builder(
                  scrollDirection: Axis.horizontal,
                  itemCount: pastTripsShortList.length,
                  itemBuilder: (context, index) {
                    final trip = pastTripsShortList[index];
                    return Padding(
                      padding: const EdgeInsets.only(right: 16),
                      child: _buildPastTripCard(context, trip),
                    );
                  },
                ),
              ),
            ]),
          ),
        )
      ],
    );
  }

  Widget _buildDiscoverCard(
      BuildContext context, Map<String, dynamic> item) {
    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
              builder: (_) =>
                  DestinationDetailPage(destinationId: item['id'])),
        );
      },
      child: Container(
        width: 180,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
                color: Colors.black.withOpacity(0.1),
                blurRadius: 8,
                offset: const Offset(0, 4))
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(20),
          child: Stack(
            children: [
              Image.network(item['image'],
                  width: 180, height: 200, fit: BoxFit.cover),
              Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [Colors.transparent, Colors.black54]),
                ),
              ),
              Positioned(
                bottom: 16,
                left: 16,
                child: Text(item['title'],
                    style: AppTextStyle.semiBold(
                        color: Colors.white, fontSize: 16)),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildPastTripCard(
      BuildContext context, Map<String, dynamic> trip) {
    return GestureDetector(
      onTap: () => Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => const TravelHistoryPage()),
      ),
      child: Container(
        width: 180,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
                color: Colors.black.withOpacity(0.1),
                blurRadius: 8,
                offset: const Offset(0, 4))
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(20),
          child: Stack(
            children: [
              Image.asset(trip['image'],
                  width: 180, height: 200, fit: BoxFit.cover),
              Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [Colors.transparent, Colors.black54]),
                ),
              ),
              Positioned(
                bottom: 16,
                left: 16,
                child: Text(trip['location'],
                    style: AppTextStyle.semiBold(
                        color: Colors.white, fontSize: 16)),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildCustomBottomNavBar(Color primaryBlue) {
    return Container(
      height: 80,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius:
            const BorderRadius.vertical(top: Radius.circular(30)),
        boxShadow: [
          BoxShadow(
              color: Colors.black26,
              blurRadius: 10,
              offset: const Offset(0, -5))
        ],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: List.generate(bottomNavItems.length, (index) {
          final item = bottomNavItems[index];
          final bool isSelected = _selectedIndex == index;
          return Expanded(
            child: InkWell(
              onTap: () => _onItemTapped(index),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(item["icon"] as IconData,
                      color: isSelected ? primaryBlue : Colors.grey[600],
                      size: 28),
                  const SizedBox(height: 4),
                  Text(item["title"] as String,
                      style: isSelected
                          ? AppTextStyle.bold(
                              color: primaryBlue, fontSize: 12)
                          : AppTextStyle.regular(
                              color: Colors.grey[600], fontSize: 12)),
                ],
              ),
            ),
          );
        }),
      ),
    );
  }
}
