import 'package:flutter/material.dart';

import '../../classes/user.dart';
import '../../services/user_service.dart';

class ManageAccountsScreen extends StatefulWidget {
  const ManageAccountsScreen({super.key});

  @override
  State<ManageAccountsScreen> createState() => _ManageAccountsScreenState();
}

class _ManageAccountsScreenState extends State<ManageAccountsScreen> {
  final UserService userService = UserService();
  final TextEditingController searchController = TextEditingController();

  String selectedFilter = 'All Accounts';

  final List<String> filters = ['All Accounts', 'Customers', 'Admins'];

  @override
  void dispose() {
    searchController.dispose();
    super.dispose();
  }

  // Confirms and promotes a customer to admin.
  Future<void> promoteUser(User user) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Promote User'),
          content: Text(
            'Are you sure you want to make ${user.fullName} an admin?',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () => Navigator.pop(context, true),
              child: const Text('Promote'),
            ),
          ],
        );
      },
    );

    if (confirm != true || !mounted) return;

    try {
      await userService.promoteToAdmin(user.userID);

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('${user.fullName} is now an admin.')),
      );
    } catch (error) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Unable to promote this account.')),
      );
    }
  }

  // Confirms and deletes a customer account.
  Future<void> deleteUser(User user) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Delete Customer Account?'),
          content: Text(
            'This action is permanent. Are you sure you want to delete '
            '${user.fullName}\'s customer profile? '
            'This action cannot be undone.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.red,
                foregroundColor: Colors.white,
              ),
              onPressed: () => Navigator.pop(context, true),
              child: const Text('Delete Account'),
            ),
          ],
        );
      },
    );

    if (confirm != true || !mounted) return;

    try {
      await userService.deleteCustomer(user.userID);

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('${user.fullName}\'s customer profile was deleted.'),
        ),
      );
    } catch (error) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Unable to delete this customer account.'),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: const Color(0xFFF5C542),
        foregroundColor: const Color(0xFF242424),
        title: const Text('Manage Users'),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
            child: TextField(
              controller: searchController,
              decoration: InputDecoration(
                labelText: 'Search Accounts',
                hintText: 'Search by name or email',
                prefixIcon: const Icon(Icons.search),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
              onChanged: (value) {
                setState(() {});
              },
            ),
          ),

          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: DropdownButtonFormField<String>(
              value: selectedFilter,
              decoration: InputDecoration(
                labelText: 'Filter Accounts',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
              items: filters.map((filter) {
                return DropdownMenuItem(value: filter, child: Text(filter));
              }).toList(),
              onChanged: (value) {
                if (value != null) {
                  setState(() {
                    selectedFilter = value;
                  });
                }
              },
            ),
          ),

          Expanded(
            child: StreamBuilder<List<User>>(
              stream: userService.getUsers(),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }

                if (snapshot.hasError) {
                  return const Center(
                    child: Text('Unable to load user accounts.'),
                  );
                }

                final allUsers = snapshot.data ?? [];

                final searchText = searchController.text.toLowerCase();

                final filteredUsers = allUsers.where((user) {
                  final matchesSearch =
                      user.fullName.toLowerCase().contains(searchText) ||
                      user.emailAddress.toLowerCase().contains(searchText);

                  final matchesFilter =
                      selectedFilter == 'All Accounts' ||
                      (selectedFilter == 'Customers' &&
                          user.role == 'customer') ||
                      (selectedFilter == 'Admins' && user.role == 'admin');

                  return matchesSearch && matchesFilter;
                }).toList();

                if (filteredUsers.isEmpty) {
                  return const Center(
                    child: Text('No matching accounts found.'),
                  );
                }

                return ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: filteredUsers.length,
                  itemBuilder: (context, index) {
                    final user = filteredUsers[index];
                    final isAdmin = user.role == 'admin';

                    return Card(
                      margin: const EdgeInsets.only(bottom: 12),
                      child: ListTile(
                        contentPadding: const EdgeInsets.all(12),
                        leading: CircleAvatar(
                          backgroundColor: const Color(0xFFF5C542),
                          foregroundColor: const Color(0xFF242424),
                          child: const Icon(Icons.person),
                        ),
                        title: Text(
                          user.fullName,
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                        subtitle: Padding(
                          padding: const EdgeInsets.only(top: 6),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(user.emailAddress),
                              const SizedBox(height: 6),
                              Text(
                                isAdmin ? 'Admin' : 'Customer',
                                style: TextStyle(
                                  color: isAdmin
                                      ? Colors.green
                                      : Colors.grey[700],
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          ),
                        ),
                        trailing: isAdmin
                            ? const Icon(
                                Icons.verified_user,
                                color: Colors.green,
                              )
                            : Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  IconButton(
                                    tooltip: 'Promote to Admin',
                                    icon: const Icon(
                                      Icons.admin_panel_settings,
                                    ),
                                    onPressed: () => promoteUser(user),
                                  ),
                                  IconButton(
                                    tooltip: 'Delete Customer',
                                    icon: const Icon(
                                      Icons.delete,
                                      color: Colors.red,
                                    ),
                                    onPressed: () => deleteUser(user),
                                  ),
                                ],
                              ),
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
