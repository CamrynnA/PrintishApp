//temporary screen
import 'package:flutter/material.dart';

class ManageAccountsScreen extends StatelessWidget {
  const ManageAccountsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: const Color(0xFFF5C542),
        foregroundColor: const Color(0xFF242424),
        title: const Text('Manage Users'),
      ),
      body: const Center(child: Text('User Management')),
    );
  }
}
