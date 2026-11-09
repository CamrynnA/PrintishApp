import 'package:flutter/material.dart';

import '../../classes/printer.dart';
import '../../services/printer_service.dart';

class ManagePrintersScreen extends StatelessWidget {
  const ManagePrintersScreen({super.key});

  static const Color yellow = Color(0xFFF5C542);
  static const Color dark = Color(0xFF242424);

  // Opens the form for adding a printer.
  Future<void> addPrinter(BuildContext context) async {
    final printerService = PrinterService();
    final formKey = GlobalKey<FormState>();

    final manufacturerController = TextEditingController();
    final typeController = TextEditingController();
    final specsController = TextEditingController();
    final colorsController = TextEditingController();
    final featuresController = TextEditingController();
    final priceController = TextEditingController();

    final added = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Add Printer'),
          content: Form(
            key: formKey,
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  buildTextField(manufacturerController, 'Manufacturer'),
                  buildTextField(typeController, 'Printer Type'),
                  buildTextField(specsController, 'Specifications'),
                  buildTextField(colorsController, 'Colors'),
                  buildTextField(featuresController, 'Features'),
                  buildTextField(priceController, 'Price', isPrice: true),
                ],
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: yellow,
                foregroundColor: dark,
              ),
              onPressed: () async {
                if (!formKey.currentState!.validate()) return;

                final printer = Printer(
                  printerID: '',
                  manufacturerName: manufacturerController.text.trim(),
                  printerType: typeController.text.trim(),
                  printerSpecs: specsController.text.trim(),
                  printerColors: colorsController.text.trim(),
                  printerFeatures: featuresController.text.trim(),
                  printerPrice: double.parse(priceController.text.trim()),
                );

                try {
                  await printerService.addPrinter(printer);

                  if (dialogContext.mounted) {
                    Navigator.pop(dialogContext, true);
                  }
                } catch (error) {
                  if (dialogContext.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Could not add printer.')),
                    );
                  }
                }
              },
              child: const Text('Save Printer'),
            ),
          ],
        );
      },
    );

    // Disposes controllers after the dialog closes.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      manufacturerController.dispose();
      typeController.dispose();
      specsController.dispose();
      colorsController.dispose();
      featuresController.dispose();
      priceController.dispose();
    });

    if (added == true && context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Printer added successfully.')),
      );
    }
  }

  // Opens the form for editing an existing printer.
  Future<void> editPrinter(BuildContext context, Printer printer) async {
    final printerService = PrinterService();
    final formKey = GlobalKey<FormState>();

    final manufacturerController = TextEditingController(
      text: printer.manufacturerName,
    );
    final typeController = TextEditingController(text: printer.printerType);
    final specsController = TextEditingController(text: printer.printerSpecs);
    final colorsController = TextEditingController(text: printer.printerColors);
    final featuresController = TextEditingController(
      text: printer.printerFeatures,
    );
    final priceController = TextEditingController(
      text: printer.printerPrice.toString(),
    );

    final updated = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Edit Printer'),
          content: Form(
            key: formKey,
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  buildTextField(manufacturerController, 'Manufacturer'),
                  buildTextField(typeController, 'Printer Type'),
                  buildTextField(specsController, 'Specifications'),
                  buildTextField(colorsController, 'Colors'),
                  buildTextField(featuresController, 'Features'),
                  buildTextField(priceController, 'Price', isPrice: true),
                ],
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: yellow,
                foregroundColor: dark,
              ),
              onPressed: () async {
                if (!formKey.currentState!.validate()) return;

                final updatedPrinter = Printer(
                  printerID: printer.printerID,
                  manufacturerName: manufacturerController.text.trim(),
                  printerType: typeController.text.trim(),
                  printerSpecs: specsController.text.trim(),
                  printerColors: colorsController.text.trim(),
                  printerFeatures: featuresController.text.trim(),
                  printerPrice: double.parse(priceController.text.trim()),
                );

                try {
                  await printerService.updatePrinter(updatedPrinter);

                  if (dialogContext.mounted) {
                    Navigator.pop(dialogContext, true);
                  }
                } catch (error) {
                  if (dialogContext.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Could not update printer.'),
                      ),
                    );
                  }
                }
              },
              child: const Text('Save Changes'),
            ),
          ],
        );
      },
    );

    // Disposes controllers after the dialog closes.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      manufacturerController.dispose();
      typeController.dispose();
      specsController.dispose();
      colorsController.dispose();
      featuresController.dispose();
      priceController.dispose();
    });

    if (updated == true && context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Printer updated successfully.')),
      );
    }
  }

  // Confirms and deletes a printer listing.
  Future<void> deletePrinter(BuildContext context, Printer printer) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Delete Printer'),
          content: Text(
            'Are you sure you want to delete '
            '${printer.manufacturerName}? This cannot be undone.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.red,
                foregroundColor: Colors.white,
              ),
              onPressed: () => Navigator.pop(dialogContext, true),
              child: const Text('Delete'),
            ),
          ],
        );
      },
    );

    if (confirmed != true || !context.mounted) return;

    try {
      await PrinterService().deletePrinter(printer.printerID);

      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Printer deleted successfully.')),
        );
      }
    } catch (error) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Could not delete printer.')),
        );
      }
    }
  }

  // Builds a text field for the printer forms.
  Widget buildTextField(
    TextEditingController controller,
    String label, {
    bool isPrice = false,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: TextFormField(
        controller: controller,
        keyboardType: isPrice
            ? const TextInputType.numberWithOptions(decimal: true)
            : TextInputType.text,
        decoration: InputDecoration(
          labelText: label,
          border: const OutlineInputBorder(),
        ),
        validator: (value) {
          if (value == null || value.trim().isEmpty) {
            return 'Please enter $label';
          }

          if (isPrice) {
            final price = double.tryParse(value.trim());

            if (price == null || price < 0) {
              return 'Enter a valid price';
            }
          }

          return null;
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final printerService = PrinterService();

    return Scaffold(
      backgroundColor: const Color(0xFFF7F7F7),
      appBar: AppBar(
        backgroundColor: yellow,
        foregroundColor: dark,
        title: const Text(
          'Manage Printers',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: yellow,
        foregroundColor: dark,
        onPressed: () => addPrinter(context),
        icon: const Icon(Icons.add),
        label: const Text('Add Printer'),
      ),
      body: StreamBuilder<List<Printer>>(
        stream: printerService.getPrinters(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (snapshot.hasError) {
            return const Center(child: Text('Could not load printers.'));
          }

          final printers = snapshot.data ?? [];

          if (printers.isEmpty) {
            return const Center(child: Text('No printers found.'));
          }

          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: printers.length,
            itemBuilder: (context, index) {
              final printer = printers[index];

              return Card(
                color: Colors.white,
                margin: const EdgeInsets.only(bottom: 12),
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          const Icon(Icons.print, size: 30, color: dark),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Text(
                              printer.manufacturerName,
                              style: const TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                          Text(
                            '\$${printer.printerPrice.toStringAsFixed(2)}',
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                          ),

                          // Three-dot menu for printer actions.
                          PopupMenuButton<String>(
                            tooltip: 'Printer options',
                            onSelected: (value) {
                              if (value == 'edit') {
                                editPrinter(context, printer);
                              } else if (value == 'delete') {
                                deletePrinter(context, printer);
                              }
                            },
                            itemBuilder: (context) => [
                              const PopupMenuItem<String>(
                                value: 'edit',
                                child: Row(
                                  children: [
                                    Icon(Icons.edit, size: 20),
                                    SizedBox(width: 10),
                                    Text('Edit Listing'),
                                  ],
                                ),
                              ),
                              const PopupMenuItem<String>(
                                value: 'delete',
                                child: Row(
                                  children: [
                                    Icon(
                                      Icons.delete,
                                      color: Colors.red,
                                      size: 20,
                                    ),
                                    SizedBox(width: 10),
                                    Text(
                                      'Delete Listing',
                                      style: TextStyle(color: Colors.red),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Text('Type: ${printer.printerType}'),
                      Text('Specifications: ${printer.printerSpecs}'),
                      Text('Colors: ${printer.printerColors}'),
                      Text('Features: ${printer.printerFeatures}'),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
