import 'dart:io';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import 'package:luwas_travel_app/main.dart'; // for firebaseApp
import 'package:luwas_travel_app/components/chat_support_page.dart'; // ✅ Import ChatSupportPage

class ProfilePage extends StatefulWidget {
  const ProfilePage({super.key});

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  // Use the same named Firebase app everywhere
  late final FirebaseAuth _auth = FirebaseAuth.instanceFor(app: firebaseApp);
  late final FirebaseFirestore _db = FirebaseFirestore.instanceFor(app: firebaseApp);
  late final FirebaseStorage _storage = FirebaseStorage.instanceFor(app: firebaseApp);

  final _nameC = TextEditingController();
  final _emailC = TextEditingController();
  final _phoneC = TextEditingController();
  final _bioC = TextEditingController();

  bool _editing = false;
  bool _saving = false;
  bool _picking = false;

  String? _photoUrl; // current photo from Firestore
  XFile? _picked;    // local selection

  @override
  void dispose() {
    _nameC.dispose();
    _emailC.dispose();
    _phoneC.dispose();
    _bioC.dispose();
    super.dispose();
  }

  Future<void> _pickImage() async {
    if (!_editing || _picking) return;
    _picking = true;
    try {
      final file = await ImagePicker().pickImage(
        source: ImageSource.gallery,
        imageQuality: 85,
      );
      if (!mounted) return;
      if (file == null) return;
      setState(() => _picked = file);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Could not open photo picker: $e')),
      );
    } finally {
      _picking = false;
    }
  }

  Future<String> _uploadAvatar(String uid, XFile file) async {
    final ref = _storage.ref('users/$uid/profile.jpg');
    await ref.putFile(File(file.path), SettableMetadata(contentType: 'image/jpeg'));
    return await ref.getDownloadURL();
  }

  Future<void> _save(String uid) async {
    if (_saving) return;
    setState(() => _saving = true);

    try {
      String? newPhotoUrl = _photoUrl;
      if (_picked != null) {
        newPhotoUrl = await _uploadAvatar(uid, _picked!);
      }

      final docRef = _db.collection('users').doc(uid);
      await docRef.set({
        'name': _nameC.text.trim(),
        'email': _emailC.text.trim(),
        'phone': _phoneC.text.trim(),
        'bio': _bioC.text.trim(),
        if (newPhotoUrl != null) 'photoUrl': newPhotoUrl,
        'updatedAt': FieldValue.serverTimestamp(),
      }, SetOptions(merge: true));

      await _auth.currentUser?.updateDisplayName(_nameC.text.trim());
      if (newPhotoUrl != null) {
        await _auth.currentUser?.updatePhotoURL(newPhotoUrl);
      }

      setState(() {
        _editing = false;
        _picked = null;
        _photoUrl = newPhotoUrl;
      });

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Profile updated')),
        );
      }
    } on FirebaseException catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Save failed: ${e.message ?? e.code}')),
      );
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  Future<void> _confirmAndSignOut() async {
    if (_saving || _picking) return;
    final ok = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Sign out'),
        content: const Text('Are you sure you want to sign out?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Cancel')),
          FilledButton(onPressed: () => Navigator.pop(context, true), child: const Text('Sign out')),
        ],
      ),
    );
    if (ok != true) return;

    try {
      await _auth.signOut();
      if (!mounted) return;
      Navigator.of(context).pushNamedAndRemoveUntil('/login', (route) => false);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed to sign out: $e')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final user = _auth.currentUser;
    if (user == null) {
      Future.microtask(() {
        if (mounted) {
          Navigator.of(context).pushNamedAndRemoveUntil('/login', (route) => false);
        }
      });
      return const Scaffold(body: SizedBox.shrink());
    }

    final uid = user.uid;
    final docRef = _db.collection('users').doc(uid);

    return Scaffold(
      appBar: AppBar(
        leading: Navigator.canPop(context)
            ? IconButton(
                icon: const Icon(Icons.arrow_back),
                onPressed: () => Navigator.pop(context),
              )
            : null,
        title: const Text('My Profile'),
        actions: [
          if (!_editing)
            IconButton(
              icon: const Icon(Icons.edit),
              tooltip: 'Edit',
              onPressed: () => setState(() => _editing = true),
            ),
          if (_editing)
            IconButton(
              tooltip: 'Save',
              icon: _saving
                  ? const SizedBox.square(
                      dimension: 18,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(Icons.check),
              onPressed: _saving ? null : () => _save(uid),
            ),
          PopupMenuButton<String>(
            onSelected: (v) {
              if (v == 'signout') _confirmAndSignOut();
            },
            itemBuilder: (context) => const [
              PopupMenuItem<String>(
                value: 'signout',
                child: Text('Sign out'),
              ),
            ],
          ),
        ],
      ),
      body: StreamBuilder<DocumentSnapshot<Map<String, dynamic>>>(
        stream: docRef.snapshots(),
        builder: (context, snap) {
          if (snap.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snap.hasError) {
            return Center(child: Text('Error: ${snap.error}'));
          }

          final data = snap.data?.data() ?? {};
          _photoUrl ??= data['photoUrl'] as String?;
          if (!_editing) {
            _nameC.text = (data['name'] ?? user.displayName ?? '') as String;
            _emailC.text = (data['email'] ?? user.email ?? '') as String;
            _phoneC.text = (data['phone'] ?? '') as String;
            _bioC.text = (data['bio'] ?? '') as String;
          }

          final avatarWidget = _picked != null
              ? Image.file(File(_picked!.path), fit: BoxFit.cover)
              : (_photoUrl != null && _photoUrl!.isNotEmpty)
                  ? Image.network(_photoUrl!, fit: BoxFit.cover)
                  : const Icon(Icons.person, size: 64);

          return SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                GestureDetector(
                  onTap: _editing ? _pickImage : null,
                  child: CircleAvatar(
                    radius: 48,
                    backgroundColor: const Color(0xFFE6EEF6),
                    child: ClipOval(
                      child: SizedBox(
                        width: 96,
                        height: 96,
                        child: Center(child: avatarWidget),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 10),
                TextButton(
                  onPressed: _editing ? _pickImage : null,
                  child: const Text('Change Photo'),
                ),
                const SizedBox(height: 16),

                TextField(
                  controller: _nameC,
                  enabled: _editing,
                  decoration: const InputDecoration(labelText: 'Full name'),
                  textInputAction: TextInputAction.next,
                ),
                const SizedBox(height: 12),

                TextField(
                  controller: _emailC,
                  enabled: false,
                  decoration: const InputDecoration(labelText: 'Email'),
                ),
                const SizedBox(height: 12),

                TextField(
                  controller: _phoneC,
                  enabled: _editing,
                  keyboardType: TextInputType.phone,
                  decoration: const InputDecoration(labelText: 'Phone'),
                  textInputAction: TextInputAction.next,
                ),
                const SizedBox(height: 12),

                TextField(
                  controller: _bioC,
                  enabled: _editing,
                  minLines: 2,
                  maxLines: 4,
                  decoration: const InputDecoration(labelText: 'Bio'),
                ),
                const SizedBox(height: 24),

                // ✅ Help & Support button
                ListTile(
                  leading: const Icon(Icons.support_agent, color: Colors.green),
                  title: const Text("Help & Support"),
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => const ChatSupportPage()),
                    );
                  },
                ),
                const Divider(),

                if (_editing)
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton(
                      onPressed: _saving ? null : () => _save(uid),
                      child: _saving
                          ? const SizedBox.square(
                              dimension: 18,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : const Text('Save changes'),
                    ),
                  ),
              ],
            ),
          );
        },
      ),
    );
  }
}
