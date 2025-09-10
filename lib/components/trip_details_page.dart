import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:luwas_travel_app/theme/app_text_style.dart';
import 'package:luwas_travel_app/components/booking_form_page.dart';

class TripDetailsPage extends StatefulWidget {
  final Map<String, dynamic> trip;
  const TripDetailsPage({super.key, required this.trip});

  @override
  State<TripDetailsPage> createState() => _TripDetailsPageState();
}

class _TripDetailsPageState extends State<TripDetailsPage> with SingleTickerProviderStateMixin {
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

  // ✅ Helper to get multiplier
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
    final basePrice = (trip['price'] is num)
        ? (trip['price'] as num).toDouble()
        : double.tryParse(trip['price'].toString()) ?? 0.0;

    // ✅ Dynamic total price
    final totalPrice = basePrice * _getGroupMultiplier(selectedGroupSize);
    final formattedPrice = NumberFormat.currency(locale: 'en_PH', symbol: '₱').format(totalPrice);

    final List<Map<String, String>> days = List.generate(
      int.tryParse(trip['duration'].toString().split(' ')[0]) ?? 1,
      (i) => {"label": "Day ${i + 1}", "date": "Day ${i + 1} Date Placeholder"},
    );

    return Scaffold(
      backgroundColor: Colors.white,
      body: Stack(
        children: [
          CustomScrollView(
            slivers: [
              SliverAppBar(
                expandedHeight: 250,
                pinned: true,
                backgroundColor: Colors.white,
                elevation: 0,
                leading: IconButton(
                  icon: Icon(Icons.arrow_back_ios, color: primaryBlue),
                  onPressed: () => Navigator.of(context).pop(),
                ),
                flexibleSpace: FlexibleSpaceBar(
                  background: ClipRRect(
                    borderRadius: const BorderRadius.vertical(bottom: Radius.circular(24)),
                    child: Image.network(
                      trip['image'],
                      fit: BoxFit.cover,
                      width: double.infinity,
                    ),
                  ),
                ),
              ),
              SliverList(
                delegate: SliverChildListDelegate([
                  Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(trip['title'], style: AppTextStyle.bold(fontSize: 24)),
                        const SizedBox(height: 6),
                        Text("Departing from ${trip['departure'] ?? 'TBA'}",
                            style: AppTextStyle.regular(fontSize: 14, color: Colors.grey[600])),
                        const SizedBox(height: 10),
                        Row(
                          children: [
                            const Icon(Icons.star, size: 18, color: Colors.amber),
                            const SizedBox(width: 4),
                            Text(
                              "${trip['rating'] ?? '4.8'} (${trip['reviews'] ?? '0'} reviews)",
                              style: AppTextStyle.semiBold(fontSize: 14),
                            ),
                          ],
                        ),
                        const SizedBox(height: 10),
                        Wrap(
                          spacing: 6,
                          runSpacing: 4,
                          children: (trip['tags'] as List<dynamic>? ?? []).map((tag) {
                            return Chip(
                              label: Text(tag,
                                  style: AppTextStyle.regular(fontSize: 12, color: primaryBlue)),
                              backgroundColor: primaryBlue.withOpacity(0.1),
                              side: BorderSide(color: primaryBlue.withOpacity(0.2)),
                            );
                          }).toList(),
                        ),
                        const SizedBox(height: 16),

                        // ✅ Group Size Selector
                        Text('Select Group Size', style: AppTextStyle.semiBold(fontSize: 16)),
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
                              label: Text(group,
                                  style: AppTextStyle.regular(
                                      fontSize: 14,
                                      color: isSelected ? Colors.white : primaryBlue)),
                              selected: isSelected,
                              selectedColor: primaryBlue,
                              backgroundColor: primaryBlue.withOpacity(0.1),
                              onSelected: (_) {
                                setState(() {
                                  selectedGroupSize = group; // ✅ updates price
                                });
                              },
                              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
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
                          height: 500,
                          child: TabBarView(
                            controller: _tabController,
                            children: [
                              _buildOverviewTab(trip),
                              _buildItineraryTab(days),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 100),
                ]),
              ),
            ],
          ),

          // ✅ Book Now Bottom Bar with dynamic price
          Positioned(
            bottom: 0,
            left: 0,
            right: 0,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
              decoration: BoxDecoration(
                color: Colors.white,
                boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.1), blurRadius: 8)],
                borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(formattedPrice,
                      style: AppTextStyle.bold(fontSize: 22, color: primaryBlue)),
                  ElevatedButton(
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => BookingFormPage(
                            destination: trip,
                            groupSize: selectedGroupSize, // ✅ pass group size
                          ),
                        ),
                      );
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: primaryBlue,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      padding: const EdgeInsets.symmetric(horizontal: 30, vertical: 14),
                    ),
                    child: Text("Book Now", style: AppTextStyle.bold(color: Colors.white)),
                  )
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildOverviewTab(Map<String, dynamic> trip) {
    return Padding(
      padding: const EdgeInsets.only(top: 16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text("Duration: ${trip['duration']} days",
              style: AppTextStyle.semiBold(fontSize: 16)),
          const SizedBox(height: 8),
          Text(trip['description'] ?? 'No description provided.',
              style: AppTextStyle.regular(fontSize: 14)),
          const SizedBox(height: 16),
          _buildDetailRow(Icons.delivery_dining, 'Departure Type: Pick-up'),
          _buildDetailRow(Icons.cancel, 'Free cancellation (24 hours notice)'),
          _buildDetailRow(Icons.check_circle, '24-hour confirmation'),
          _buildDetailRow(Icons.group, 'Group size: 1 to 100'),
        ],
      ),
    );
  }

  Widget _buildItineraryTab(List<Map<String, String>> days) {
    return ListView.builder(
      itemCount: days.length,
      padding: const EdgeInsets.only(top: 16),
      itemBuilder: (context, index) {
        final day = days[index];
        return ListTile(
          title: Text(day['label']!, style: AppTextStyle.semiBold(fontSize: 16)),
          subtitle: Text(day['date']!, style: AppTextStyle.regular(fontSize: 13, color: Colors.grey[600])),
        );
      },
    );
  }

  Widget _buildDetailRow(IconData icon, String text) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4.0),
      child: Row(
        children: [
          Icon(icon, size: 20, color: primaryBlue),
          const SizedBox(width: 10),
          Expanded(child: Text(text, style: AppTextStyle.regular(fontSize: 14))),
        ],
      ),
    );
  }
}
