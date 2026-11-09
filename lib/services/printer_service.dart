import 'package:cloud_firestore/cloud_firestore.dart';

import '../classes/printer.dart';

class PrinterService {
  final CollectionReference<Map<String, dynamic>> printerCollection =
      FirebaseFirestore.instance.collection('printers');

  // Retrieves all printers from Firestore.
  Stream<List<Printer>> getPrinters() {
    return printerCollection.snapshots().map((snapshot) {
      return snapshot.docs.map((document) {
        return Printer.fromMap(document.id, document.data());
      }).toList();
    });
  }

  // Adds a new printer to Firestore.
  Future<void> addPrinter(Printer printer) async {
    await printerCollection.add(printer.toMap());
  }

  // Updates an existing printer in Firestore.
  Future<void> updatePrinter(Printer printer) async {
    await printerCollection.doc(printer.printerID).update(printer.toMap());
  }

  // Deletes a printer from Firestore.
  Future<void> deletePrinter(String printerID) async {
    await printerCollection.doc(printerID).delete();
  }
}
