import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:luwas_travel_app/theme/app_text_style.dart';
import 'package:shimmer/shimmer.dart';
import 'package:flutter_staggered_animations/flutter_staggered_animations.dart';

// ✅ Import detail pages
import 'package:luwas_travel_app/components/destination_detail_page.dart';
import 'package:luwas_travel_app/components/trip_details_page.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> with TickerProviderStateMixin {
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
    {"title": "Home", "icon": Icons.home, "route": "/home"},
    {"title": "Explore", "icon": Icons.search, "route": "/destinations"},
    {"title": "Promo", "icon": Icons.local_offer, "route": "/promo"},
    {"title": "Itinerary", "icon": Icons.calendar_month, "route": "/itineraries"},
    {"title": "Profile", "icon": Icons.person, "route": "/profile"},
  ];

  @override
  void initState() {
    super.initState();
    fetchDiscoverSections();
    fetchItineraries();
    fetchUserProfile();
  }

  Future<void> fetchUserProfile() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user != null) {
      final doc =
          await FirebaseFirestore.instance.collection('users').doc(user.uid).get();
      if (doc.exists) {
        final data = doc.data()!;
        setState(() {
          userName = data['name'] ?? user.displayName ?? "Traveler";
          userPhotoUrl = data['photoUrl'] ?? "";
          userLocation = data['location'] ?? "Philippines";
        });
      }
    }
  }

  void fetchDiscoverSections() async {
    final snapshot =
        await FirebaseFirestore.instance.collection('destinations').get();
    setState(() {
      discoverSections = snapshot.docs.map((doc) {
        final data = doc.data();
        return {
          "id": doc.id,
          "title": data['name'] ?? '',
          "image": data['imageUrl'] ?? 'assets/images/fallback.jpg',
          "location": data['location'] ?? "Philippines",
          "description": data['description'] ?? "No description available.",
          "price": (data['price'] ?? 0).toDouble(),
          "rating": (data['rating'] ?? 4.5).toDouble(),
          "latitude": (data['latitude'] ?? 0).toDouble(),
          "longitude": (data['longitude'] ?? 0).toDouble(),
        };
      }).toList();
    });
  }

  void fetchItineraries() async {
    final snapshot =
        await FirebaseFirestore.instance.collection('itineraries').get();
    setState(() {
      itineraries = snapshot.docs.map((doc) {
        final data = doc.data();
        return {
          "id": doc.id,
          "title": data['title'] ?? 'Untitled Itinerary',
          "image": data['image'] ?? 'assets/images/fallback.jpg',
          "description": data['description'] ?? "No description available.",
          "duration": data['duration'] ?? "1 Day",
          "price": (data['price'] ?? 0).toDouble(),
          "departure": data['departure'] ?? "TBA",
          "rating": (data['rating'] ?? 4.8).toDouble(),
          "reviews": (data['reviews'] ?? 0).toString(),
          "tags": data['tags'] ?? [],
        };
      }).toList();
    });
  }

  String getGreeting() {
    final hour = DateTime.now().hour;
    if (hour < 12) return "Good Morning 👋";
    if (hour < 18) return "Good Afternoon ☀️";
    return "Good Evening 🌙";
  }

  void _onItemTapped(int index) {
    if (index == 0) return; // Stay on home
    final route = bottomNavItems[index]["route"] as String;
    Navigator.pushNamed(context, route);
  }

  @override
  Widget build(BuildContext context) {
    final Color primaryBlue = Theme.of(context).primaryColor;

    return Scaffold(
      backgroundColor: const Color(0xFFF4F9FC),
      body: SafeArea(
        child: CustomScrollView(
          slivers: [
            // Greeting AppBar
            SliverAppBar(
              expandedHeight: 100,
              floating: false,
              pinned: false,
              backgroundColor: Colors.transparent,
              flexibleSpace: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(getGreeting(),
                              style: AppTextStyle.regular(
                                  fontSize: 14, color: Colors.grey[700])),
                          const SizedBox(height: 4),
                          Text(userName, style: AppTextStyle.bold(fontSize: 20)),
                        ],
                      ),
                    ),
                    CircleAvatar(
                      radius: 26,
                      backgroundColor: Colors.blue.shade700,
                      backgroundImage: userPhotoUrl.isNotEmpty
                          ? NetworkImage(userPhotoUrl)
                          : null,
                      child: userPhotoUrl.isEmpty
                          ? Text(userName[0],
                              style: const TextStyle(color: Colors.white))
                          : null,
                    ),
                  ],
                ),
              ),
            ),

            // Main content
            SliverPadding(
              padding: const EdgeInsets.all(16.0),
              sliver: SliverList(
                delegate: SliverChildListDelegate([
                  _buildSectionHeader("Featured Itineraries",
                      subtitle: "Explore curated journeys designed for you"),
                  _buildAnimatedList(itineraries, isItinerary: true),
                  const SizedBox(height: 24),

                  _buildSectionHeader("Discover",
                      subtitle: "Find top destinations loved by travelers",
                      action: "See more",
                      onTap: () =>
                          Navigator.pushNamed(context, "/destinations")),
                  _buildAnimatedList(discoverSections),
                  const SizedBox(height: 24),

                  _buildSectionHeader("Travel History",
                      subtitle: "Relive your past adventures",
                      action: "See more",
                      onTap: () =>
                          Navigator.pushNamed(context, "/travel-history")),
                  _buildAnimatedList(pastTripsShortList, isLocal: true),
                  const SizedBox(height: 80),
                ]),
              ),
            ),
          ],
        ),
      ),

      // ✅ Add Bottom Nav Bar
      bottomNavigationBar: _buildCustomBottomNavBar(primaryBlue),
    );
  }

  Widget _buildSectionHeader(String title,
      {String? subtitle, String? action, VoidCallback? onTap}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(title, style: AppTextStyle.bold(fontSize: 22)),
            if (action != null)
              TextButton(
                onPressed: onTap,
                child: Text(action,
                    style: AppTextStyle.semiBold(
                        color: Theme.of(context).primaryColor)),
              ),
          ],
        ),
        if (subtitle != null)
          Padding(
            padding: const EdgeInsets.only(top: 4, bottom: 12),
            child: Text(subtitle,
                style: AppTextStyle.regular(
                    fontSize: 14, color: Colors.grey[600])),
          ),
      ],
    );
  }

  Widget _buildAnimatedList(List items,
      {bool isItinerary = false, bool isLocal = false}) {
    if (items.isEmpty) {
      return SizedBox(
        height: 200,
        child: Shimmer.fromColors(
          baseColor: Colors.grey.shade300,
          highlightColor: Colors.grey.shade100,
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            itemCount: 3,
            itemBuilder: (_, __) => Container(
              width: 180,
              margin: const EdgeInsets.only(right: 16),
              decoration: BoxDecoration(
                  color: Colors.white, borderRadius: BorderRadius.circular(20)),
            ),
          ),
        ),
      );
    }

    return SizedBox(
      height: 220,
      child: AnimationLimiter(
        child: ListView.builder(
          scrollDirection: Axis.horizontal,
          itemCount: items.length,
          itemBuilder: (context, index) {
            final item = items[index];
            final String title = isItinerary
                ? item['title'] ?? 'Unknown Itinerary'
                : item['title'] ?? item['location'];
            final String image = isLocal
                ? item['image']
                : item['image'] ?? item['imageUrl'];

            return AnimationConfiguration.staggeredList(
              position: index,
              duration: const Duration(milliseconds: 500),
              child: SlideAnimation(
                horizontalOffset: 50.0,
                child: FadeInAnimation(
                  child: GestureDetector(
                    onTap: () {
                      if (isLocal) return;

                      if (isItinerary) {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => TripDetailsPage(trip: item),
                          ),
                        );
                      } else {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => DestinationDetailPage(
                              destination: {
                                "id": item["id"],
                                "title": title,
                                "image": image,
                                "location": item["location"],
                                "description": item["description"],
                                "price": item["price"],
                                "rating": item["rating"],
                                "latitude": item["latitude"],
                                "longitude": item["longitude"],
                              },
                            ),
                          ),
                        );
                      }
                    },
                    child: Container(
                      width: 180,
                      margin: const EdgeInsets.only(right: 16),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(20),
                        boxShadow: [
                          BoxShadow(color: Colors.black26, blurRadius: 8)
                        ],
                      ),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(20),
                        child: Stack(
                          children: [
                            Image.network(
                              image,
                              fit: BoxFit.cover,
                              width: 180,
                              height: double.infinity,
                              errorBuilder: (_, __, ___) => Image.asset(
                                "assets/images/fallback.jpg",
                                fit: BoxFit.cover,
                              ),
                            ),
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
                              child: Text(
                                title,
                                style: AppTextStyle.bold(
                                    color: Colors.white, fontSize: 16),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            );
          },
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
        boxShadow: [
          BoxShadow(
              color: Colors.black26, blurRadius: 10, offset: const Offset(0, -5))
        ],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: List.generate(bottomNavItems.length, (index) {
          final item = bottomNavItems[index];
          final bool isSelected = index == 0; // highlight Home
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
                          ? AppTextStyle.bold(color: primaryBlue, fontSize: 12)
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
