import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import 'package:luwas_travel_app/screens/profile_page.dart';
import 'package:luwas_travel_app/components/travel_history_page.dart';
import 'package:luwas_travel_app/components/destination_page.dart';
import 'package:luwas_travel_app/components/trip_details_page.dart';
import 'package:luwas_travel_app/theme/app_text_style.dart';
import 'package:luwas_travel_app/components/chat_support_page.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _selectedIndex = 0;

  List<Map<String, dynamic>> discoverSections = [];
  List<Map<String, dynamic>> itineraries = [];

  // 🔹 User Info (can later be pulled from Firestore)
  String userName = "Traveler";
  String userLocation = "Philippines";
  String userPhotoUrl = ""; // leave empty to use initials fallback

  final List<Map<String, dynamic>> pastTripsShortList = const [
    {
      "location": "Siargao",
      "image": "assets/images/siargao.webp",
      "route": "/travel-history",
    },
    {
      "location": "Boracay",
      "image": "assets/images/boracay.jpg",
      "route": "/travel-history",
    },
    {
      "location": "Palawan",
      "image": "assets/images/palawan.jpg",
      "route": "/travel-history",
    },
  ];

  final List<Map<String, dynamic>> bottomNavItems = const [
    {"title": "Home", "icon": Icons.home, "route": "/home"},
    {"title": "Explore", "icon": Icons.search, "route": "/destinations"},
    {"title": "Chat", "icon": Icons.chat_bubble_outline, "route": "/chat_support"},
    {"title": "Itinerary", "icon": Icons.calendar_month, "route": "/itineraries"},
    {"title": "Profile", "icon": Icons.person, "route": "/profile"},
  ];

  @override
  void initState() {
    super.initState();
    fetchDiscoverSections();
    fetchItineraries();
  }

  void fetchDiscoverSections() async {
    final snapshot = await FirebaseFirestore.instance.collection('destinations').get();
    setState(() {
      discoverSections = snapshot.docs.map((doc) {
        final data = doc.data();
        return {
          "title": data['name'] ?? '',
          "image": data['imageUrl'] ?? 'assets/images/fallback.jpg',
          "route": "/destinations",
        };
      }).toList();
    });
  }

  void fetchItineraries() async {
    final snapshot = await FirebaseFirestore.instance.collection('itineraries').get();
    setState(() {
      itineraries = snapshot.docs.map((doc) => doc.data()).toList();
    });
  }

  void _onItemTapped(int index) {
    setState(() {
      _selectedIndex = index;
    });
    final String targetRoute = bottomNavItems[index]["route"] as String;
    if (ModalRoute.of(context)?.settings.name != targetRoute) {
      Navigator.pushNamed(context, targetRoute);
    }
  }

  @override
  Widget build(BuildContext context) {
    final Color primaryBlue = Theme.of(context).primaryColor;

    return Scaffold(
      backgroundColor: const Color(0xFFE0F2F7),
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            expandedHeight: 0,
            floating: true,
            pinned: false,
            backgroundColor: Colors.transparent,
            elevation: 0,
            leading: Padding(
              padding: const EdgeInsets.only(left: 16.0),
              child: Container(
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: IconButton(
                  icon: Icon(Icons.apps, color: primaryBlue),
                  onPressed: () {},
                ),
              ),
            ),
            actions: [
              Padding(
                padding: const EdgeInsets.only(right: 16.0),
                child: Row(
                  children: [
                    Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Text(
                          userName,
                          style: AppTextStyle.semiBold(fontSize: 16, color: Colors.black87),
                        ),
                        Text(
                          '📍 $userLocation',
                          style: AppTextStyle.regular(fontSize: 12, color: Colors.grey[600]),
                        ),
                      ],
                    ),
                    const SizedBox(width: 8),
                    CircleAvatar(
                      radius: 24,
                      backgroundColor: Colors.blue.shade700,
                      backgroundImage: userPhotoUrl.isNotEmpty ? NetworkImage(userPhotoUrl) : null,
                      child: userPhotoUrl.isEmpty
                          ? Text(
                              userName.isNotEmpty ? userName[0].toUpperCase() : '?',
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                              ),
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
              delegate: SliverChildListDelegate(
                [
                  const SizedBox(height: 16),
                  Text('Featured Itineraries', style: AppTextStyle.bold(fontSize: 22, color: Colors.black87)),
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
                                      builder: (_) => TripDetailsPage(trip: trip),
                                    ),
                                  );
                                },
                                child: Container(
                                  width: 280,
                                  margin: const EdgeInsets.only(right: 16),
                                  decoration: BoxDecoration(
                                    borderRadius: BorderRadius.circular(20),
                                    boxShadow: [
                                      BoxShadow(
                                        color: Colors.black.withOpacity(0.1),
                                        blurRadius: 8,
                                        offset: const Offset(0, 4),
                                      ),
                                    ],
                                  ),
                                  child: ClipRRect(
                                    borderRadius: BorderRadius.circular(20),
                                    child: Stack(
                                      children: [
                                        Image.network(
                                          trip['image'],
                                          height: 200,
                                          width: 280,
                                          fit: BoxFit.cover,
                                        ),
                                        Container(
                                          height: 200,
                                          decoration: BoxDecoration(
                                            gradient: LinearGradient(
                                              begin: Alignment.topCenter,
                                              end: Alignment.bottomCenter,
                                              colors: [Colors.transparent, Colors.black.withOpacity(0.6)],
                                            ),
                                          ),
                                        ),
                                        Positioned(
                                          left: 16,
                                          bottom: 16,
                                          child: Column(
                                            crossAxisAlignment: CrossAxisAlignment.start,
                                            children: [
                                              Text(
                                                trip['title'] ?? 'Unknown',
                                                style: AppTextStyle.bold(color: Colors.white, fontSize: 18),
                                              ),
                                              const SizedBox(height: 4),
                                              Text(
                                                "${trip['duration'] ?? 'Flexible'} • ₱${trip['price']?.toString() ?? '0'}",
                                                style: AppTextStyle.regular(color: Colors.white70, fontSize: 14),
                                              ),
                                            ],
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              );
                            },
                          ),
                  ),
                  const SizedBox(height: 24),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text('Discover', style: AppTextStyle.bold(fontSize: 22, color: Colors.black87)),
                      TextButton(
                        onPressed: () => Navigator.pushNamed(context, "/destinations"),
                        child: Text('See more', style: AppTextStyle.semiBold(color: primaryBlue, fontSize: 14)),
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
                                padding: const EdgeInsets.only(right: 16.0),
                                child: _buildDiscoverCard(context, item),
                              );
                            },
                          ),
                  ),
                  const SizedBox(height: 24),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text('Travel History', style: AppTextStyle.bold(fontSize: 22, color: Colors.black87)),
                      TextButton(
                        onPressed: () => Navigator.pushNamed(context, "/travel-history"),
                        child: Text('See more', style: AppTextStyle.semiBold(color: primaryBlue, fontSize: 14)),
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
                        final item = pastTripsShortList[index];
                        return Padding(
                          padding: const EdgeInsets.only(right: 16.0),
                          child: _buildPastTripHighlightCard(context, item),
                        );
                      },
                    ),
                  ),
                  const SizedBox(height: 80),
                ],
              ),
            ),
          ),
        ],
      ),
      bottomNavigationBar: _buildCustomBottomNavBar(primaryBlue),
    );
  }

  Widget _buildDiscoverCard(BuildContext context, Map<String, dynamic> item) {
    final Color primaryBlue = Theme.of(context).primaryColor;
    return GestureDetector(
      onTap: () => Navigator.pushNamed(context, item['route']),
      child: Container(
        width: 180,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(24),
          boxShadow: [
            BoxShadow(color: Colors.black.withOpacity(0.1), blurRadius: 8, offset: const Offset(0, 4)),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(24),
          child: Stack(
            children: [
              Image.network(item['image'], height: 200, width: 180, fit: BoxFit.cover),
              Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [Colors.transparent, Colors.black.withOpacity(0.6)],
                  ),
                ),
              ),
              Positioned(
                bottom: 16,
                left: 16,
                child: Text(
                  item['title'],
                  style: AppTextStyle.semiBold(color: Colors.white, fontSize: 18),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildPastTripHighlightCard(BuildContext context, Map<String, dynamic> item) {
    return GestureDetector(
      onTap: () => Navigator.pushNamed(context, item['route']),
      child: Container(
        width: 180,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(24),
          boxShadow: [
            BoxShadow(color: Colors.black.withOpacity(0.1), blurRadius: 8, offset: const Offset(0, 4)),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(24),
          child: Stack(
            children: [
              Image.asset(item['image'], height: 200, width: 180, fit: BoxFit.cover),
              Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [Colors.transparent, Colors.black.withOpacity(0.6)],
                  ),
                ),
              ),
              Positioned(
                bottom: 16,
                left: 16,
                child: Text(
                  item['location'],
                  style: AppTextStyle.semiBold(color: Colors.white, fontSize: 18),
                ),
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
        borderRadius: const BorderRadius.vertical(top: Radius.circular(30)),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.1), blurRadius: 10, offset: const Offset(0, -5))],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: List.generate(bottomNavItems.length, (index) {
          final item = bottomNavItems[index];
          final bool isSelected = ModalRoute.of(context)?.settings.name == item["route"];
          return Expanded(
            child: InkWell(
              onTap: () {
                if (!isSelected) _onItemTapped(index);
              },
              customBorder: const CircleBorder(),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(item["icon"] as IconData, color: isSelected ? primaryBlue : Colors.grey[600], size: 28),
                  const SizedBox(height: 4),
                  Text(
                    item["title"] as String,
                    style: isSelected
                        ? AppTextStyle.bold(color: primaryBlue, fontSize: 12)
                        : AppTextStyle.regular(color: Colors.grey[600], fontSize: 12),
                  ),
                ],
              ),
            ),
          );
        }),
      ),
    );
  }
}
