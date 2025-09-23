// lib/components/promo_booking_form_page.dart
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';

class PromoBookingFormPage extends StatefulWidget {
  final Map<String, dynamic> promo;
  const PromoBookingFormPage({super.key, required this.promo});

  @override
  State<PromoBookingFormPage> createState() => _PromoBookingFormPageState();
}

class _PromoBookingFormPageState extends State<PromoBookingFormPage> {
  final _formKey = GlobalKey<FormState>();
  final _nameCtrl = TextEditingController();
  final _emailCtrl = TextEditingController();
  final _dateCtrl = TextEditingController();
  final _travelersCtrl = TextEditingController(text: "1");

  bool _isSubmitting = false;

  Future<void> _selectDate() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: now.add(const Duration(days: 1)),
      firstDate: now,
      lastDate: DateTime(now.year + 2),
    );
    if (picked != null) {
      _dateCtrl.text = DateFormat('yyyy-MM-dd').format(picked);
    }
  }

  @override
  Widget build(BuildContext context) {
    final promo = widget.promo;
    final price = (promo['price'] ?? 0).toDouble();
    final discount = (promo['discountPercentage'] ?? 0).toDouble();
    final finalPrice = price - (price * discount / 100);
    final travelers = int.tryParse(_travelersCtrl.text) ?? 1;
    final total = finalPrice * travelers;
    final currency =
        NumberFormat.currency(locale: 'en_PH', symbol: '₱').format(total);

    return Scaffold(
      backgroundColor: Colors.grey[50],
      appBar: AppBar(
        title: Text("Book Promo",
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
              promo['imageUrl'] ?? 'https://picsum.photos/400/200?promo',
              height: 200,
              width: double.infinity,
              fit: BoxFit.cover,
            ),
            const SizedBox(height: 16),

            ExpansionTile(
              leading: const Icon(Icons.person, color: Color(0xFF003165)),
              title: Text("Traveler Information",
                  style: GoogleFonts.montserrat(fontWeight: FontWeight.bold)),
              children: [
                _buildTextField(_nameCtrl, 'Full Name', Icons.person,
                    required: true),
                _buildTextField(_emailCtrl, 'Email', Icons.email,
                    required: true),
              ],
            ),

            ExpansionTile(
              leading:
                  const Icon(Icons.calendar_today, color: Color(0xFF003165)),
              title: Text("Travel Date & Travelers",
                  style: GoogleFonts.montserrat(fontWeight: FontWeight.bold)),
              children: [
                _buildDateField(),
                _buildTextField(_travelersCtrl, 'Travelers', Icons.people),
              ],
            ),

            ExpansionTile(
              initiallyExpanded: true,
              leading: const Icon(Icons.local_offer, color: Color(0xFF003165)),
              title: Text("Promo Details",
                  style: GoogleFonts.montserrat(fontWeight: FontWeight.bold)),
              children: [
                ListTile(
                  title: Text("Original Price: ₱${price.toStringAsFixed(2)}"),
                ),
                ListTile(
                  title: Text("Discount: $discount%"),
                ),
                ListTile(
                  title: Text("Final Price per Person: ₱${finalPrice.toStringAsFixed(2)}"),
                ),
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
                      onPressed: () {
                        if (_formKey.currentState!.validate()) {
                          ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                              content: Text(
                                  "Promo booking confirmed for ${_nameCtrl.text}!")));
                        }
                      },
                      child: Text("Confirm Booking",
                          style: GoogleFonts.montserrat(color: Colors.white)),
                    ),
            ],
          ),
        ),
      );

  Widget _buildTextField(TextEditingController c, String label, IconData icon,
          {bool required = false}) =>
      Padding(
        padding: const EdgeInsets.all(8.0),
        child: TextFormField(
          controller: c,
          decoration:
              InputDecoration(labelText: label, prefixIcon: Icon(icon)),
          validator: required
              ? (val) => val == null || val.isEmpty ? 'Required' : null
              : null,
        ),
      );

  Widget _buildDateField() => Padding(
        padding: const EdgeInsets.all(8.0),
        child: TextFormField(
          controller: _dateCtrl,
          readOnly: true,
          decoration: const InputDecoration(
              labelText: 'Departure Date',
              prefixIcon: Icon(Icons.calendar_today)),
          validator: (val) => val == null || val.isEmpty ? 'Pick a date' : null,
          onTap: _selectDate,
        ),
      );
}
