import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:http/http.dart' as http;
import 'package:luwas_travel_app/components/payment_webview_page.dart';
import 'dart:convert';

class BookingFormPage extends StatefulWidget {
  final Map<String, dynamic> destination;
  const BookingFormPage({super.key, required this.destination});

  @override
  State<BookingFormPage> createState() => _BookingFormPageState();
}

class _BookingFormPageState extends State<BookingFormPage> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _phoneController = TextEditingController();
  final _addressController = TextEditingController();
  final _departureController = TextEditingController();
  final _returnController = TextEditingController();
  final _specialRequestsController = TextEditingController();

  int _travelers = 1;
  bool _isSubmitting = false;
  User? currentUser;

  @override
  void initState() {
    super.initState();
    currentUser = FirebaseAuth.instance.currentUser;

    FirebaseAuth.instance.authStateChanges().listen((user) {
      if (mounted) {
        setState(() => currentUser = user);
        if (user != null) {
          _nameController.text = user.displayName ?? '';
          _emailController.text = user.email ?? '';
        }
      }
    });
  }

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    _addressController.dispose();
    _departureController.dispose();
    _returnController.dispose();
    _specialRequestsController.dispose();
    super.dispose();
  }

  Future<void> _selectDate(TextEditingController controller) async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: now,
      firstDate: now,
      lastDate: DateTime(now.year + 2),
    );
    if (picked != null) {
      controller.text = DateFormat('yyyy-MM-dd').format(picked);
    }
  }

  Future<void> _submitForm() async {
    if (!_formKey.currentState!.validate() || currentUser == null) return;

    setState(() => _isSubmitting = true);

    final totalPrice = _travelers * (widget.destination['price'] ?? 0);

    try {
      final docRef = await FirebaseFirestore.instance.collection('bookings').add({
        'fullName': _nameController.text,
        'email': _emailController.text,
        'phone': _phoneController.text,
        'localAddress': _addressController.text,
        'departureDate': _departureController.text,
        'returnDate': _returnController.text,
        'specialRequests': _specialRequestsController.text,
        'travelers': _travelers,
        'destination': widget.destination['title'],
        'destinationId': widget.destination['id'],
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
          'name': _nameController.text,
          'email': _emailController.text,
          'amount': totalPrice,
          'bookingId': docRef.id,
          'destinationId': widget.destination['id'],
          'successType': 'destination',
        }),
      );

      debugPrint('PayMongo response status: ${response.statusCode}');
      debugPrint('PayMongo response body: ${response.body}');

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        if (data['url'] != null && mounted) {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) =>
                  PaymentWebViewPage(checkoutUrl: data['url']),
            ),
          );
        } else {
          throw Exception('No payment URL returned.');
        }
      } else {
        throw Exception('Failed to create checkout session');
      }
    } catch (e) {
      print('❌ Booking error: $e');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Booking failed: $e')),
        );
      }
    }

    if (mounted) {
      setState(() => _isSubmitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final currency = NumberFormat.currency(locale: 'en_PH', symbol: '₱', decimalDigits: 0);
    final pricePerHead = widget.destination['price'] ?? 0;
    final total = _travelers * pricePerHead;

    return Scaffold(
      appBar: AppBar(
        title: Text('Book ${widget.destination['title']}'),
        backgroundColor: const Color(0xFF093581),
        foregroundColor: Colors.white,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: ListView(
            children: [
              TextFormField(
                controller: _nameController,
                decoration: const InputDecoration(labelText: 'Full Name'),
                validator: (val) => val!.isEmpty ? 'Required' : null,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _emailController,
                decoration: const InputDecoration(labelText: 'Email'),
                keyboardType: TextInputType.emailAddress,
                validator: (val) => val!.contains('@') ? null : 'Enter a valid email',
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _phoneController,
                decoration: const InputDecoration(labelText: 'Phone Number'),
                keyboardType: TextInputType.phone,
                validator: (val) => val!.isEmpty ? 'Required' : null,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _addressController,
                decoration: const InputDecoration(labelText: 'Local Address'),
                validator: (val) => val!.isEmpty ? 'Required' : null,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _departureController,
                readOnly: true,
                decoration: InputDecoration(
                  labelText: 'Departure Date',
                  suffixIcon: IconButton(
                    icon: const Icon(Icons.calendar_today),
                    onPressed: () => _selectDate(_departureController),
                  ),
                ),
                validator: (val) => val!.isEmpty ? 'Select a date' : null,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _returnController,
                readOnly: true,
                decoration: InputDecoration(
                  labelText: 'Return Date',
                  suffixIcon: IconButton(
                    icon: const Icon(Icons.calendar_today),
                    onPressed: () => _selectDate(_returnController),
                  ),
                ),
              ),
              const SizedBox(height: 12),
              TextFormField(
                initialValue: '1',
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(labelText: 'Number of Travelers'),
                onChanged: (val) => setState(() => _travelers = int.tryParse(val) ?? 1),
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _specialRequestsController,
                decoration: const InputDecoration(labelText: 'Special Requests'),
                maxLines: 3,
              ),
              const SizedBox(height: 20),
              Text('Total Price: ${currency.format(total)}'),
              const SizedBox(height: 16),
              ElevatedButton(
                onPressed: _isSubmitting ? null : _submitForm,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.orange,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
                child: Text(
                  _isSubmitting ? 'Processing...' : 'Book & Pay Now',
                  style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.white),
                ),
              )
            ],
          ),
        ),
      ),
    );
  }
}
