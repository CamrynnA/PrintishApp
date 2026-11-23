import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import '../../classes/printer.dart';
import '../authentication/login_screen.dart';
import 'account_screen.dart';
import 'printer_details_screen.dart';

import '../../services/cart_service.dart';
import 'cart_screen.dart';

class SearchCategoriesScreen extends StatefulWidget {
  const SearchCategoriesScreen({super.key});

  @override
  State<SearchCategoriesScreen> createState() => _SearchCategoriesScreenState();
}

class _SearchCategoriesScreenState extends State<SearchCategoriesScreen> {
  String searchQuery = '';
  final searchController = TextEditingController();

  final printerStream = FirebaseFirestore.instance
      .collection('printers')
      .snapshots();

  String selectedCategory = 'All';
  bool viewingCategories = true;

  final List<String> categories = [
    'Laser',
    'Inkjet',
    'Dot Matrix',
    'Thermal',
    'Dye-Sublimation',
    'Solid Ink',
    'Large Format',
  ];

  @override
  void dispose() {
    searchController.dispose();
    super.dispose();
  }

  Future<void> logout(BuildContext context) async {
    final shouldLogout = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Log Out?'),
        content: const Text('Are you sure you want to log out?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFF5C542),
              foregroundColor: const Color(0xFF242424),
            ),
            child: const Text('Log Out'),
          ),
        ],
      ),
    );

    if (shouldLogout != true) return;

    await FirebaseAuth.instance.signOut();

    if (!context.mounted) return;

    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (context) => const LoginScreen()),
      (route) => false,
    );
  }

  void openPrinterDetails(Printer printer) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => PrinterDetailsScreen(printer: printer),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF7F7F7),
      appBar: AppBar(
        automaticallyImplyLeading: false,
        backgroundColor: const Color(0xFFFFFFFF),
        foregroundColor: const Color(0xFF242424),
        elevation: 0,
        title: const Text(
          'Printish',
          style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.shopping_cart_outlined),
            tooltip: 'Shopping Cart',
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const CartScreen()),
              );
            },
          ),
          IconButton(
            icon: const Icon(Icons.account_circle_outlined),
            tooltip: 'Account',
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const AccountScreen()),
              );
            },
          ),
          IconButton(
            icon: const Icon(Icons.logout),
            tooltip: 'Log Out',
            onPressed: () => logout(context),
          ),
        ],
      ),

      body: ScrollConfiguration(
        behavior: const ScrollBehavior().copyWith(overscroll: false),
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Search bar
              TextField(
                controller: searchController,
                onChanged: (value) => setState(() => searchQuery = value),
                decoration: InputDecoration(
                  hintText: 'Search printers...',
                  prefixIcon: const Icon(Icons.search),
                  filled: true,
                  fillColor: Colors.white,
                  contentPadding: const EdgeInsets.symmetric(vertical: 14),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide.none,
                  ),
                ),
              ),

              const SizedBox(height: 24),

              // Welcome section
              const Text(
                'Find the right printer for you.',
                style: TextStyle(
                  fontSize: 23,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF242424),
                ),
              ),

              const SizedBox(height: 8),

              const Text(
                'Explore our selection of printers, based on your needs.',
                style: TextStyle(fontSize: 14, color: Colors.grey),
              ),

              const SizedBox(height: 30),

              // Featured printers
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    viewingCategories
                        ? 'Browse Categories'
                        : 'Featured Printers',
                    style: const TextStyle(
                      fontSize: 19,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF242424),
                    ),
                  ),
                  TextButton(
                    onPressed: () {
                      setState(() {
                        searchQuery = '';
                        searchController.clear();
                        selectedCategory = 'All';
                      });
                    },
                    child: const Text(
                      'View All',
                      style: TextStyle(color: Color(0xFF242424)),
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 10),

              // Loads printers from Firestore
              StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
                stream: printerStream,
                builder: (context, snapshot) {
                  if (snapshot.hasError) {
                    debugPrint('Printer loading error: ${snapshot.error}');
                    return const Text('Unable to load printers.');
                  }

                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const Center(child: CircularProgressIndicator());
                  }

                  final printers = snapshot.data!.docs
                      .map((doc) => Printer.fromMap(doc.id, doc.data()))
                      .toList();

                  final query = searchQuery.trim().toLowerCase();

                  final matchingPrinters = printers.where((printer) {
                    final matchesCategory =
                        selectedCategory == 'All' ||
                        printer.printerCategories.contains(selectedCategory);

                    final searchableText = [
                      printer.printerName,
                      printer.manufacturerName,
                      printer.printerSpecs,
                      printer.printerColors,
                      printer.printerFeatures,
                      ...printer.printerCategories,
                    ].join(' ').toLowerCase();

                    return matchesCategory && searchableText.contains(query);
                  }).toList();

                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Category filters
                      Wrap(
                        spacing: 8,
                        runSpacing: 6,
                        children: ['All', ...categories].map((category) {
                          return ChoiceChip(
                            label: Text(category),
                            selected: selectedCategory == category,
                            selectedColor: const Color(0xFFF5C542),
                            onSelected: (_) {
                              setState(() {
                                selectedCategory = category;
                              });
                            },
                          );
                        }).toList(),
                      ),

                      const SizedBox(height: 16),

                      if (matchingPrinters.isEmpty)
                        const Padding(
                          padding: EdgeInsets.symmetric(vertical: 24),
                          child: Text('No matching printers found.'),
                        )
                      else
                        ...matchingPrinters.map(
                          (printer) => printerCard(context, printer),
                        ),
                    ],
                  );
                },
              ),
            ],
          ),
        ),
      ),

      // Bottom navigation
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: 1,
        selectedItemColor: const Color(0xFF242424),
        unselectedItemColor: Colors.grey,
        type: BottomNavigationBarType.fixed,
        onTap: (index) {
          if (index == 0) {
            Navigator.pop(context);
          } else if (index == 1) {
            // Already on Categories
          } else if (index == 2) {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (context) => const CartScreen()),
            );
          } else if (index == 3) {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (context) => const AccountScreen()),
            );
          }
        },
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.home_outlined),
            label: 'Home',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.category_outlined),
            label: 'Categories',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.shopping_cart_outlined),
            label: 'Cart',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.person_outline),
            label: 'Account',
          ),
        ],
      ),
    );
  }

  // Printer listing card
  Widget printerCard(BuildContext context, Printer printer) {
    return Card(
      color: Colors.white,
      elevation: 1,
      margin: const EdgeInsets.only(bottom: 12),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => openPrinterDetails(printer),
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(
            children: [
              Container(
                width: 85,
                height: 85,
                decoration: BoxDecoration(
                  color: const Color(0xFFF5F5F5),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Icon(Icons.print, size: 45, color: Colors.grey),
              ),

              const SizedBox(width: 16),

              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      printer.printerName,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF242424),
                      ),
                    ),
                    const SizedBox(height: 5),
                    Text(
                      'Manufacturer: ${printer.manufacturerName}',
                      style: const TextStyle(fontSize: 12, color: Colors.grey),
                    ),
                    const SizedBox(height: 5),
                    Text(
                      printer.printerCategories.join(', '),
                      style: const TextStyle(fontSize: 13, color: Colors.grey),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      '\$${printer.printerPrice.toStringAsFixed(2)}',
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF242424),
                      ),
                    ),
                  ],
                ),
              ),

              // Add to cart button
              IconButton(
                icon: const Icon(Icons.add),
                color: const Color(0xFF242424),
                tooltip: 'Add to Cart',
                onPressed: () {
                  CartService.instance.addPrinter(printer);

                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Printer added to cart'),
                      duration: Duration(seconds: 2),
                    ),
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}
