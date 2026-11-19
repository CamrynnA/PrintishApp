import 'package:flutter/material.dart';

import '../../classes/printer.dart';

class PrinterDetailsScreen extends StatelessWidget {
  final Printer printer;

  const PrinterDetailsScreen({super.key, required this.printer});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF7F7F7),
      appBar: AppBar(
        backgroundColor: const Color(0xFFF5C542),
        foregroundColor: const Color(0xFF242424),
        title: const Text(
          'Printer Details',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
      ),

      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Printer image placeholder
            Container(
              width: double.infinity,
              height: 200,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Icon(Icons.print, size: 100, color: Colors.grey),
            ),

            const SizedBox(height: 20),

            // Printer name
            Text(
              printer.printerName,
              style: const TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: Color(0xFF242424),
              ),
            ),

            const SizedBox(height: 6),

            // Manufacturer
            Text(
              'Manufacturer: ${printer.manufacturerName}',
              style: const TextStyle(fontSize: 15, color: Colors.grey),
            ),

            const SizedBox(height: 12),

            // Price
            Text(
              '\$${printer.printerPrice.toStringAsFixed(2)}',
              style: const TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
                color: Color(0xFF242424),
              ),
            ),

            const SizedBox(height: 24),

            // Categories
            detailSection(
              title: 'Printer Categories',
              content: printer.printerCategories.isEmpty
                  ? 'Not specified'
                  : printer.printerCategories.join(', '),
            ),

            // Specifications
            detailSection(
              title: 'Specifications',
              content: printer.printerSpecs,
            ),

            // Colors
            detailSection(
              title: 'Available Colors',
              content: printer.printerColors,
            ),

            // Features
            detailSection(title: 'Features', content: printer.printerFeatures),
          ],
        ),
      ),
    );
  }

  Widget detailSection({required String title, required String content}) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
              fontSize: 17,
              fontWeight: FontWeight.bold,
              color: Color(0xFF242424),
            ),
          ),

          const SizedBox(height: 8),

          Text(
            content.trim().isEmpty ? 'Not specified' : content,
            style: const TextStyle(
              fontSize: 15,
              color: Colors.black87,
              height: 1.5,
            ),
          ),
        ],
      ),
    );
  }
}
