import 'package:flutter/material.dart';
import 'package:luwas_travel_app/theme/app_text_style.dart';

class DayPlannerPage extends StatelessWidget {
  final String day;
  final String date;

  const DayPlannerPage({super.key, required this.day, required this.date});

  @override
  Widget build(BuildContext context) {
    final List<Map<String, String>> activities = [
      {
        "time": "08:00 AM",
        "activity": "Breakfast at hotel"
      },
      {
        "time": "10:00 AM",
        "activity": "Island hopping tour"
      },
      {
        "time": "01:00 PM",
        "activity": "Lunch at beach resort"
      },
      {
        "time": "03:00 PM",
        "activity": "Relaxation and swimming"
      },
      {
        "time": "07:00 PM",
        "activity": "Dinner at local restaurant"
      },
    ];

    return Scaffold(
      appBar: AppBar(
        backgroundColor: Theme.of(context).scaffoldBackgroundColor,
        elevation: 0,
        leading: IconButton(
          icon: Icon(Icons.arrow_back_ios, color: Theme.of(context).primaryColor),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: Text(
          '$day - $date',
          style: AppTextStyle.bold(
            fontSize: 20,
            color: Theme.of(context).primaryColor,
          ),
        ),
        centerTitle: true,
      ),
      body: ListView.builder(
        padding: const EdgeInsets.all(16.0),
        itemCount: activities.length,
        itemBuilder: (context, index) {
          final item = activities[index];
          return Card(
            margin: const EdgeInsets.symmetric(vertical: 8.0),
            elevation: 2,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            child: ListTile(
              leading: CircleAvatar(
                backgroundColor: Theme.of(context).primaryColor,
                child: Text(
                  '${index + 1}',
                  style: const TextStyle(color: Colors.white),
                ),
              ),
              title: Text(
                item['activity']!,
                style: AppTextStyle.semiBold(fontSize: 16),
              ),
              subtitle: Text(
                item['time']!,
                style: AppTextStyle.regular(fontSize: 14, color: Colors.grey[700]),
              ),
            ),
          );
        },
      ),
    );
  }
}
