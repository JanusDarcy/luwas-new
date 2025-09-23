// lib/components/destination_booking_form_page.dart
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

import 'payment_webview_page.dart';

class DestinationBookingFormPage extends StatefulWidget {
  final String destinationId;
  const DestinationBookingFormPage({super.key, required this.destinationId});

  @override
  State<DestinationBookingFormPage> createState() =>
      _DestinationBookingFormPageState();
}

class _DestinationBookingFormPageState
    extends State<DestinationBookingFormPage> {
  bool _isSubmitting = false;
  User? currentUser;
  Map<String, dynamic>? destination;

  // Controllers
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _phoneController = TextEditingController();
  final _addressController = TextEditingController();
  final _departureController = TextEditingController();
  final _returnController = TextEditingController();
  final _specialRequestsController = TextEditingController();
  final _travelersController = TextEditingController(text: "1");

  final _formKey = GlobalKey<FormState>();

  @override
  void initState() {
    super.initState();
    currentUser = FirebaseAuth.instance.currentUser;
    if (currentUser != null) {
      _nameController.text = currentUser!.displayName ?? '';
      _emailController.text = currentUser!.email ?? '';
    }
    _fetchDestination();
  }

  Future<void> _fetchDestination() async {
    try {
      final doc = await FirebaseFirestore.instance
          .collection('destinations')
          .doc(widget.destinationId)
          .get();
      if (doc.exists) {
        setState(() => destination = doc.data());
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Destination not found")),
        );
      }
    } catch (e) {
      debugPrint("Error fetching destination: $e");
    }
  }

  Future<void> _selectDate(TextEditingController controller) async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: now.add(const Duration(days: 1)),
      firstDate: now,
      lastDate: DateTime(now.year + 2),
    );
    if (picked != null) {
      controller.text = DateFormat('yyyy-MM-dd').format(picked);
    }
  }

  Future<void> _submitBooking() async {
    if (!_formKey.currentState!.validate() || currentUser == null) return;

    setState(() => _isSubmitting = true);

    try {
      final travelers = int.tryParse(_travelersController.text) ?? 1;
      final price = (destination?['price'] ?? 0).toDouble();
      final totalPrice = price * travelers;

      final docRef =
          await FirebaseFirestore.instance.collection('bookings').add({
        'fullName': _nameController.text,
        'email': _emailController.text,
        'phone': _phoneController.text,
        'address': _addressController.text,
        'departureDate': _departureController.text,
        'returnDate': _returnController.text,
        'specialRequests': _specialRequestsController.text,
        'travelers': travelers,
        'destinationId': widget.destinationId,
        'destination': destination?['title'],
        'totalPrice': totalPrice,
        'status': 'upcoming',
        'paid': false,
        'userId': currentUser!.uid,
        'createdAt': Timestamp.now(),
      });

      // Call PayMongo checkout
      final response = await http.post(
        Uri.parse('https://luwas-travel-app.vercel.app/api/paymongo/checkout'),
        headers: {'Content-Type': 'application/json'},
        body: json.encode({
          'name': _nameController.text,
          'email': _emailController.text,
          'amount': totalPrice,
          'bookingId': docRef.id,
          'destinationId': widget.destinationId,
          'successType': 'destination',
        }),
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        if (data['url'] != null && mounted) {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => PaymentWebViewPage(checkoutUrl: data['url']),
            ),
          );
        } else {
          throw Exception('No payment URL returned.');
        }
      } else {
        throw Exception('Failed to create checkout session');
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Booking failed: $e')),
        );
      }
    }

    if (mounted) setState(() => _isSubmitting = false);
  }

  @override
  Widget build(BuildContext context) {
    if (destination == null) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    final price = (destination?['price'] ?? 0).toDouble();
    final travelers = int.tryParse(_travelersController.text) ?? 1;
    final total = price * travelers;
    final currency =
        NumberFormat.currency(locale: 'en_PH', symbol: '₱').format(total);

    return Scaffold(
      backgroundColor: Colors.grey[50],
      appBar: AppBar(
        title: Text(
          "Book ${destination?['title'] ?? 'Destination'}",
          style: GoogleFonts.montserrat(
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
        centerTitle: true,
        iconTheme: const IconThemeData(color: Colors.white),
        elevation: 0,
        flexibleSpace: Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              colors: [Color(0xFF003165), Color(0xFF0055A4)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),
        ),
      ),

      // Sticky bottom bar
      bottomNavigationBar: Container(
        padding: const EdgeInsets.all(16),
        decoration: const BoxDecoration(
          color: Colors.white,
          boxShadow: [BoxShadow(color: Colors.black12, blurRadius: 6)],
        ),
        child: SafeArea(
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text("Total",
                      style: GoogleFonts.montserrat(
                          fontSize: 14, color: Colors.grey)),
                  Text(
                    currency,
                    style: GoogleFonts.montserrat(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: Colors.green),
                  ),
                ],
              ),
              _isSubmitting
                  ? const CircularProgressIndicator()
                  : ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF003165),
                        padding: const EdgeInsets.symmetric(
                            horizontal: 32, vertical: 14),
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(30)),
                      ),
                      onPressed: _submitBooking,
                      child: Text(
                        "Proceed to Payment",
                        style: GoogleFonts.montserrat(
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                    ),
            ],
          ),
        ),
      ),

      body: Form(
        key: _formKey,
        child: ListView(
          children: [
            // Destination Banner
            Image.network(
              destination?['imageUrl'] ??
                  'https://picsum.photos/400/200?travel', // fallback image
              height: 200,
              width: double.infinity,
              fit: BoxFit.cover,
            ),

            const SizedBox(height: 16),

            // Date & Travelers
            ExpansionTile(
              leading:
                  const Icon(Icons.calendar_today, color: Color(0xFF003165)),
              title: Text("Date & Travelers",
                  style: GoogleFonts.montserrat(
                      fontSize: 16, fontWeight: FontWeight.bold)),
              children: [
                Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    children: [
                      _buildDateField(_departureController, 'Departure Date'),
                      const SizedBox(height: 12),
                      _buildDateField(_returnController, 'Return Date'),
                      const SizedBox(height: 12),
                      TextFormField(
                        controller: _travelersController,
                        decoration: const InputDecoration(
                          labelText: 'Number of Travelers',
                          prefixIcon: Icon(Icons.people),
                        ),
                        keyboardType: TextInputType.number,
                      ),
                    ],
                  ),
                ),
              ],
            ),

            // Traveler Info
            ExpansionTile(
              leading: const Icon(Icons.person, color: Color(0xFF003165)),
              title: Text("Traveler Information",
                  style: GoogleFonts.montserrat(
                      fontSize: 16, fontWeight: FontWeight.bold)),
              children: [
                Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    children: [
                      _buildTextField(_nameController, 'Full Name', Icons.person,
                          required: true),
                      const SizedBox(height: 12),
                      _buildTextField(_emailController, 'Email', Icons.email,
                          required: true),
                      const SizedBox(height: 12),
                      _buildTextField(_phoneController, 'Phone', Icons.phone),
                      const SizedBox(height: 12),
                      _buildTextField(
                          _addressController, 'Local Address', Icons.home),
                      const SizedBox(height: 12),
                      _buildTextField(_specialRequestsController,
                          'Special Requests', Icons.note_alt,
                          maxLines: 2),
                    ],
                  ),
                ),
              ],
            ),

            // Payment Summary
            ExpansionTile(
              initiallyExpanded: true,
              leading: const Icon(Icons.payment, color: Color(0xFF003165)),
              title: Text("Payment & Confirmation",
                  style: GoogleFonts.montserrat(
                      fontSize: 16, fontWeight: FontWeight.bold)),
              children: [
                Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text("Destination: ${destination?['title'] ?? ''}"),
                      Text("Travelers: $travelers"),
                      const SizedBox(height: 8),
                      Text("Total: $currency",
                          style: const TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              color: Colors.green)),
                    ],
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTextField(TextEditingController controller, String label,
      IconData icon,
      {bool required = false, int maxLines = 1}) {
    return TextFormField(
      controller: controller,
      maxLines: maxLines,
      decoration: InputDecoration(
        labelText: label,
        prefixIcon: Icon(icon),
      ),
      validator: required
          ? (val) => val == null || val.isEmpty ? 'Required' : null
          : null,
    );
  }

  Widget _buildDateField(TextEditingController controller, String label) {
    return TextFormField(
      controller: controller,
      readOnly: true,
      decoration: InputDecoration(
        labelText: label,
        prefixIcon: const Icon(Icons.calendar_today),
      ),
      validator: (val) =>
          label == 'Departure Date' && (val == null || val.isEmpty)
              ? 'Select a departure date'
              : null,
      onTap: () => _selectDate(controller),
    );
  }
}
