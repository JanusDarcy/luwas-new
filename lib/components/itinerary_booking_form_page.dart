// lib/components/itinerary_booking_form_page.dart
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

import 'payment_webview_page.dart';

class ItineraryBookingFormPage extends StatefulWidget {
  final Map<String, dynamic> itinerary;
  const ItineraryBookingFormPage({super.key, required this.itinerary});

  @override
  State<ItineraryBookingFormPage> createState() =>
      _ItineraryBookingFormPageState();
}

class _ItineraryBookingFormPageState extends State<ItineraryBookingFormPage> {
  final _formKey = GlobalKey<FormState>();

  final _nameCtrl = TextEditingController();
  final _emailCtrl = TextEditingController();
  final _phoneCtrl = TextEditingController();
  final _addressCtrl = TextEditingController();
  final _dateCtrl = TextEditingController();
  final _notesCtrl = TextEditingController();
  final _peopleCtrl = TextEditingController(text: "1");

  bool _isSubmitting = false;
  User? currentUser;

  @override
  void initState() {
    super.initState();
    currentUser = FirebaseAuth.instance.currentUser;
    if (currentUser != null) {
      _nameCtrl.text = currentUser!.displayName ?? '';
      _emailCtrl.text = currentUser!.email ?? '';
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

    final price = (widget.itinerary['price'] ?? 0).toDouble();
    final people = int.tryParse(_peopleCtrl.text) ?? 1;
    final totalPrice = price * people;

    try {
      final docRef =
          await FirebaseFirestore.instance.collection('itineraryBookings').add({
        'fullName': _nameCtrl.text,
        'email': _emailCtrl.text,
        'phone': _phoneCtrl.text,
        'address': _addressCtrl.text,
        'date': _dateCtrl.text,
        'notes': _notesCtrl.text,
        'people': people,
        'itinerary': widget.itinerary['title'],
        'itineraryId': widget.itinerary['id'],
        'totalPrice': totalPrice,
        'status': 'upcoming',
        'paid': false,
        'userId': currentUser!.uid,
        'createdAt': Timestamp.now(),
      });

      final response = await http.post(
        Uri.parse('https://luwas-travel-app.vercel.app/api/paymongo/checkout'),
        headers: {'Content-Type': 'application/json'},
        body: json.encode({
          'name': _nameCtrl.text,
          'email': _emailCtrl.text,
          'amount': totalPrice,
          'bookingId': docRef.id,
          'itineraryId': widget.itinerary['id'],
          'successType': 'itinerary',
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
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text('Booking failed: $e')));
      }
    }

    if (mounted) setState(() => _isSubmitting = false);
  }

  @override
  Widget build(BuildContext context) {
    final price = (widget.itinerary['price'] ?? 0).toDouble();
    final people = int.tryParse(_peopleCtrl.text) ?? 1;
    final total = price * people;
    final currency =
        NumberFormat.currency(locale: 'en_PH', symbol: '₱').format(total);

    return Scaffold(
      backgroundColor: Colors.grey[50],
      appBar: AppBar(
        title: Text("Book ${widget.itinerary['title']}",
            style: GoogleFonts.montserrat(
                fontWeight: FontWeight.bold, color: Colors.white)),
        centerTitle: true,
        iconTheme: const IconThemeData(color: Colors.white),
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

      bottomNavigationBar: _buildBottomBar(currency),

      body: Form(
        key: _formKey,
        child: ListView(
          children: [
            Image.network(
              widget.itinerary['imageUrl'] ??
                  'https://picsum.photos/400/200?itinerary',
              height: 200,
              width: double.infinity,
              fit: BoxFit.cover,
            ),
            const SizedBox(height: 16),

            ExpansionTile(
              leading: const Icon(Icons.calendar_today, color: Color(0xFF003165)),
              title: Text("Travel Date & People",
                  style: GoogleFonts.montserrat(fontWeight: FontWeight.bold)),
              children: [
                _buildDateField(_dateCtrl, 'Travel Date'),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _peopleCtrl,
                  decoration: const InputDecoration(
                      labelText: 'Number of People',
                      prefixIcon: Icon(Icons.people)),
                  keyboardType: TextInputType.number,
                ),
              ],
            ),

            ExpansionTile(
              leading: const Icon(Icons.person, color: Color(0xFF003165)),
              title: Text("Traveler Information",
                  style: GoogleFonts.montserrat(fontWeight: FontWeight.bold)),
              children: [
                _buildTextField(_nameCtrl, 'Full Name', Icons.person,
                    required: true),
                _buildTextField(_emailCtrl, 'Email', Icons.email,
                    required: true),
                _buildTextField(_phoneCtrl, 'Phone', Icons.phone),
                _buildTextField(_addressCtrl, 'Address', Icons.home),
                _buildTextField(_notesCtrl, 'Special Requests', Icons.note_alt,
                    maxLines: 2),
              ],
            ),

            ExpansionTile(
              initiallyExpanded: true,
              leading: const Icon(Icons.payment, color: Color(0xFF003165)),
              title: Text("Payment & Confirmation",
                  style: GoogleFonts.montserrat(fontWeight: FontWeight.bold)),
              children: [
                ListTile(
                  title: Text("Total: $currency",
                      style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: Colors.green)),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBottomBar(String currency) => Container(
        padding: const EdgeInsets.all(16),
        decoration: const BoxDecoration(
          color: Colors.white,
          boxShadow: [BoxShadow(color: Colors.black12, blurRadius: 6)],
        ),
        child: SafeArea(
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(currency,
                  style: GoogleFonts.montserrat(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: Colors.green)),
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
                      child: Text("Proceed to Payment",
                          style: GoogleFonts.montserrat(color: Colors.white)),
                    ),
            ],
          ),
        ),
      );

  Widget _buildTextField(TextEditingController c, String label, IconData icon,
          {bool required = false, int maxLines = 1}) =>
      Padding(
        padding: const EdgeInsets.all(8.0),
        child: TextFormField(
          controller: c,
          maxLines: maxLines,
          decoration:
              InputDecoration(labelText: label, prefixIcon: Icon(icon)),
          validator: required
              ? (val) => val == null || val.isEmpty ? 'Required' : null
              : null,
        ),
      );

  Widget _buildDateField(TextEditingController c, String label) => Padding(
        padding: const EdgeInsets.all(8.0),
        child: TextFormField(
          controller: c,
          readOnly: true,
          decoration: InputDecoration(
              labelText: label, prefixIcon: const Icon(Icons.calendar_today)),
          validator: (val) =>
              val == null || val.isEmpty ? 'Select a date' : null,
          onTap: () => _selectDate(c),
        ),
      );
}
