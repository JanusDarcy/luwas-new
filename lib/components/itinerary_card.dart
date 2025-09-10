import 'package:flutter/material.dart';
import 'package:luwas_travel_app/theme/app_text_style.dart';

class ItineraryCard extends StatelessWidget {
  final Map<String, dynamic> itinerary;
  final VoidCallback onTap;

  const ItineraryCard({
    super.key,
    required this.itinerary,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 10,
              offset: const Offset(0, 4),
            )
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ClipRRect(
              borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
              child: Image.network(
                itinerary['image'] ?? '',
                height: 180,
                width: double.infinity,
                fit: BoxFit.cover,
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(12.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    itinerary['title'] ?? 'Unknown Itinerary',
                    style: AppTextStyle.bold(fontSize: 18, color: Theme.of(context).primaryColor),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    itinerary['location'] ?? 'Unknown Location',
                    style: AppTextStyle.regular(fontSize: 14, color: Colors.grey[600]),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Icon(Icons.access_time, size: 16, color: Colors.grey[600]),
                      const SizedBox(width: 4),
                      Text(
                        '${itinerary['duration'] ?? "0"} days',
                        style: AppTextStyle.medium(fontSize: 13, color: Colors.grey[700]),
                      ),
                      const SizedBox(width: 16),
                      Icon(Icons.attach_money, size: 16, color: Colors.grey[600]),
                      const SizedBox(width: 4),
                      Text(
                        '₱${itinerary['price']?.toStringAsFixed(0) ?? "0"}',
                        style: AppTextStyle.medium(fontSize: 13, color: Colors.grey[700]),
                      ),
                    ],
                  )
                ],
              ),
            )
          ],
        ),
      ),
    );
  }
}