
import 'package:flutter/material.dart';

import '../../services/user_service.dart';

class EditProfileScreen extends StatefulWidget {

  final String initialName;
  final String email;

  const EditProfileScreen({
    super.key,
    required this.initialName,
    required this.email,
  });

  @override
  State<EditProfileScreen> createState() =>
      _EditProfileScreenState();
}

class _EditProfileScreenState extends State<EditProfileScreen> {

  final _formKey = GlobalKey<FormState>();

  final _nameController = TextEditingController();

  bool _saving = false;

  @override
  void initState() {
    super.initState();

    _nameController.text = widget.initialName;
  }

  @override
  void dispose() {

    _nameController.dispose();

    super.dispose();
  }

  Future<void> _saveProfile() async {

    if (!_formKey.currentState!.validate()) return;

    if (_saving) return;

    setState(() => _saving = true);

    try {

      await UserService().updateMyFullName(
        _nameController.text,
      );

      if (!mounted) return;

      Navigator.pop(context, true);

    } catch (error) {

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Could not update profile: $error'),
        ),
      );

    } finally {

      if (mounted) {
        setState(() => _saving = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(

      backgroundColor: const Color(0xFFF7F7F7),

      appBar: AppBar(
        title: const Text('Edit Profile'),
        backgroundColor: Colors.white,
        foregroundColor: const Color(0xFF242424),
      ),

      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),

        child: Form(
          key: _formKey,

          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,

            children: [

              const CircleAvatar(
                radius: 42,
                backgroundColor: Color(0xFFF5C542),
                child: Icon(
                  Icons.person,
                  size: 48,
                  color: Color(0xFF242424),
                ),
              ),

              const SizedBox(height: 24),

              TextFormField(
                controller: _nameController,
                maxLength: 80,

                decoration: const InputDecoration(
                  labelText: 'Full Name',
                  border: OutlineInputBorder(),
                ),

                validator: (value) {
                  final name = value?.trim() ?? '';

                  if (name.isEmpty) {
                    return 'Please enter your name';
                  }

                  if (name.length < 2) {
                    return 'Name must be at least 2 characters';
                  }

                  return null;
                },
              ),

              const SizedBox(height: 12),

              TextFormField(
                initialValue: widget.email,
                enabled: false, // Disables editing

                decoration: const InputDecoration(
                  labelText: 'Email Address',
                  filled: true,
                  fillColor: Color(0xFFE8E8E8),
                  border: OutlineInputBorder(),
                ),
              ),

              const SizedBox(height: 24),

              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFFF5C542),
                  foregroundColor: const Color(0xFF242424),

                  padding: const EdgeInsets.symmetric(
                    vertical: 16,
                  ),
                ),

                onPressed: _saving ? null : _saveProfile,

                child: Text(
                  _saving ? 'Saving...' : 'Save Changes',
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
