// ✅ Updated chat_support_page.dart integrated with Firebase Firestore

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:luwas_travel_app/theme/app_text_style.dart'; // NEW: Import AppTextStyle for consistent fonts

class ChatMessage {
  final String text;
  final bool isUser;
  final List<String>? options; // For admin-provided quick reply options
  final bool isDateSeparator; // Not directly used in UI, handled via logic
  final bool isStatusMessage; // Not directly used in UI, handled via logic

  ChatMessage({
    this.text = '',
    required this.isUser,
    this.options,
    this.isDateSeparator = false,
    this.isStatusMessage = false,
  });
}

class ChatSupportPage extends StatefulWidget {
  const ChatSupportPage({super.key});

  @override
  State<ChatSupportPage> createState() => _ChatSupportPageState();
}

class _ChatSupportPageState extends State<ChatSupportPage> {
  final TextEditingController _messageController = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  late final String userId;

  @override
  void initState() {
    super.initState();
    final user = FirebaseAuth.instance.currentUser;
    userId = user?.uid ?? 'guest';
  }

  void _sendMessage() async {
    if (_messageController.text.trim().isEmpty) return;
    final message = _messageController.text.trim();
    await FirebaseFirestore.instance
        .collection('chats')
        .doc(userId)
        .collection('messages')
        .add({
      'text': message,
      'sender': 'user',
      'timestamp': FieldValue.serverTimestamp(),
    });
    _messageController.clear();
    _scrollToBottom();
  }

  void _handleOptionTap(String option) async {
    // Send the selected option as a user message
    await FirebaseFirestore.instance
        .collection('chats')
        .doc(userId)
        .collection('messages')
        .add({
      'text': option,
      'sender': 'user',
      'timestamp': FieldValue.serverTimestamp(),
    });

    // Simulate admin reply
    await FirebaseFirestore.instance
        .collection('chats')
        .doc(userId)
        .collection('messages')
        .add({
      'text': "We're reviewing your '$option' request and will get back to you shortly.",
      'sender': 'admin',
      'timestamp': FieldValue.serverTimestamp(),
    });
    _scrollToBottom();
  }

  void _scrollToBottom() {
    // Add a slight delay to ensure the ListView has rendered the new item
    Future.delayed(const Duration(milliseconds: 100), () {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    });
  }

  // Helper to format date for date separators
  String _formatDateSeparator(DateTime date) {
    if (DateUtils.isSameDay(date, DateTime.now())) {
      return "Today";
    } else if (DateUtils.isSameDay(date, DateTime.now().subtract(const Duration(days: 1)))) {
      return "Yesterday";
    } else {
      return "${date.month}/${date.day}/${date.year}";
    }
  }

  @override
  void dispose() {
    _messageController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // Access the primary blue color from your theme, consistent with HomeScreen
    final Color primaryBlue = Theme.of(context).primaryColor; // Assumed to be Color(0xFF003165)
    final Color lightBackgroundColor = const Color(0xFFE0F2F7); // From HomeScreen background

    return Scaffold(
      backgroundColor: lightBackgroundColor, // Consistent background with Home Screen
      appBar: AppBar(
        title: Text(
          "Chat with Us",
          style: AppTextStyle.semiBold( // Using AppTextStyle for the title
            fontSize: 20,
            color: Colors.white, // AppBar title text color
          ),
        ),
        backgroundColor: primaryBlue, // Use primary blue for AppBar background
        elevation: 0, // Flat app bar like on home screen
        iconTheme: const IconThemeData(color: Colors.white), // Back button color
      ),
      body: Column(
        children: [
          Expanded(
            child: StreamBuilder<QuerySnapshot>(
              stream: FirebaseFirestore.instance
                  .collection('chats')
                  .doc(userId)
                  .collection('messages')
                  .orderBy('timestamp')
                  .snapshots(),
              builder: (context, snapshot) {
                if (!snapshot.hasData || snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator(color: Colors.blue)); // Use primary blue for loading
                }

                if (snapshot.data!.docs.isEmpty) {
                  return Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.chat_bubble_outline, size: 80, color: primaryBlue.withOpacity(0.5)),
                        const SizedBox(height: 16),
                        Text(
                          "Start a conversation!",
                          style: AppTextStyle.regular(
                            fontSize: 18,
                            color: Colors.grey[600],
                          ),
                        ),
                        Text(
                          "We're here to help.",
                          style: AppTextStyle.regular(
                            fontSize: 14,
                            color: Colors.grey[500],
                          ),
                        ),
                      ],
                    ),
                  );
                }

                // Process messages to include date separators and pass timestamps
                List<Widget> messageWidgets = [];
                DateTime? lastDate;

                for (int i = 0; i < snapshot.data!.docs.length; i++) {
                  final doc = snapshot.data!.docs[i];
                  final data = doc.data() as Map<String, dynamic>;
                  final Timestamp? timestamp = data['timestamp'] as Timestamp?;
                  final DateTime? messageDate = timestamp?.toDate();

                  // Add date separator if the date changes
                  if (messageDate != null && (lastDate == null || !DateUtils.isSameDay(lastDate, messageDate))) {
                    messageWidgets.add(
                      Center(
                        child: Padding(
                          padding: const EdgeInsets.symmetric(vertical: 8.0),
                          child: Chip(
                            label: Text(
                              _formatDateSeparator(messageDate),
                              style: AppTextStyle.regular(fontSize: 12, color: Colors.black54),
                            ),
                            backgroundColor: Colors.grey[200],
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                          ),
                        ),
                      ),
                    );
                    lastDate = messageDate;
                  }

                  messageWidgets.add(
                    _buildMessageBubble(
                      context,
                      data['text'] ?? '',
                      data['sender'] == 'user',
                      timestamp?.toDate(), // Pass the actual timestamp
                      (data['options'] as List?)?.cast<String>(), // Pass options
                      primaryBlue,
                    ),
                  );
                }

                // Ensure scrolling to bottom after initial load or new messages
                WidgetsBinding.instance.addPostFrameCallback((_) => _scrollToBottom());

                return ListView(
                  controller: _scrollController,
                  children: messageWidgets,
                );
              },
            ),
          ),
          // Extracted message input field into a separate helper widget
          _buildMessageInput(primaryBlue),
        ],
      ),
    );
  }

  // --- Helper Widgets for Message Bubbles and Input Field ---

  Widget _buildMessageBubble(
      BuildContext context,
      String text,
      bool isUser,
      DateTime? timestamp, // Now accepts DateTime for timestamp display
      List<String>? options, // Now accepts options for quick replies
      Color primaryBlue,
      ) {
    return Align(
      alignment: isUser ? Alignment.centerRight : Alignment.centerLeft,
      child: Column(
        crossAxisAlignment: isUser ? CrossAxisAlignment.end : CrossAxisAlignment.start,
        children: [
          Container(
            margin: const EdgeInsets.symmetric(vertical: 4, horizontal: 12),
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            decoration: BoxDecoration(
              color: isUser ? primaryBlue : Colors.white, // User messages in primary blue, admin in white
              borderRadius: isUser
                  ? const BorderRadius.only(
                topLeft: Radius.circular(18),
                bottomLeft: Radius.circular(18),
                topRight: Radius.circular(18),
              )
                  : const BorderRadius.only(
                topRight: Radius.circular(18),
                bottomRight: Radius.circular(18),
                topLeft: Radius.circular(18),
              ),
              boxShadow: [ // Subtle shadow for a card-like effect, consistent with home
                BoxShadow(
                  color: Colors.black.withOpacity(0.08),
                  blurRadius: 5,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: Text(
              text,
              style: AppTextStyle.regular( // Using AppTextStyle for message content
                color: isUser ? Colors.white : Colors.black87,
                fontSize: 16,
              ),
            ),
          ),
          // Display timestamp below the message bubble
          if (timestamp != null)
            Padding(
              padding: EdgeInsets.only(
                left: isUser ? 0 : 16, // Adjust padding based on sender
                right: isUser ? 16 : 0,
                bottom: 4,
                top: 2,
              ),
              child: Text(
                '${timestamp.hour % 12 == 0 ? 12 : timestamp.hour % 12}:${timestamp.minute.toString().padLeft(2, '0')} ${timestamp.hour < 12 ? 'AM' : 'PM'}',
                style: AppTextStyle.regular( // Using AppTextStyle for timestamp
                  fontSize: 10,
                  color: Colors.grey[600],
                ),
              ),
            ),
          // Display quick reply options below admin messages
          if (!isUser && options != null && options.isNotEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12.0, vertical: 4.0),
              child: Wrap( // Use Wrap for flowing options
                spacing: 8.0, // Space between buttons
                runSpacing: 4.0, // Space between lines of buttons
                children: options.map((option) => OutlinedButton(
                  onPressed: () => _handleOptionTap(option),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: primaryBlue, // Text color of button
                    side: BorderSide(color: primaryBlue), // Border color
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)), // Rounded corners for buttons
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  ),
                  child: Text(
                    option,
                    style: AppTextStyle.semiBold(fontSize: 14), // Using AppTextStyle for button text
                  ),
                )).toList(),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildMessageInput(Color primaryBlue) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12.0, vertical: 8.0),
      color: Colors.white, // White background for the input area
      child: Row(
        children: [
          Expanded(
            child: Container(
              decoration: BoxDecoration(
                color: const Color(0xFFF0F0F0), // Light grey background for the input field
                borderRadius: BorderRadius.circular(25), // Highly rounded corners
                boxShadow: [ // Subtle shadow to lift the input field
                  BoxShadow(
                    color: Colors.black.withOpacity(0.05),
                    blurRadius: 5,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: TextField(
                controller: _messageController,
                decoration: InputDecoration(
                  hintText: 'Type a message...',
                  hintStyle: AppTextStyle.regular(color: Colors.grey[600]), // Using AppTextStyle for hint
                  border: InputBorder.none, // Remove default TextField border
                  contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                ),
                style: AppTextStyle.regular(fontSize: 16), // Using AppTextStyle for input text
                onSubmitted: (_) => _sendMessage(), // Allows sending by pressing enter key
              ),
            ),
          ),
          const SizedBox(width: 8),
          Container(
            decoration: BoxDecoration(
              color: primaryBlue, // Send button background in primary blue
              shape: BoxShape.circle, // Circular send button
            ),
            child: IconButton(
              icon: const Icon(Icons.send, color: Colors.white), // White icon
              onPressed: _sendMessage,
            ),
          ),
        ],
      ),
    );
  }
}