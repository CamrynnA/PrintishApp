class Printer {
  // Variables
  String printerID;
  String printerName;
  String manufacturerName;
  List<String> printerCategories;
  String printerSpecs;
  String printerColors;
  String printerFeatures;
  double printerPrice;

  Printer({
    required this.printerID,
    this.printerName = '',
    required this.manufacturerName,
    required this.printerCategories,
    required this.printerSpecs,
    required this.printerColors,
    required this.printerFeatures,
    required this.printerPrice,
  });

  // Creates a Printer object from Firestore information.
  factory Printer.fromMap(String printerID, Map<String, dynamic> data) {
    return Printer(
      printerID: printerID,
      printerName: data['printerName'] ?? data['manufacturerName'] ?? '',
      manufacturerName: data['manufacturerName'] ?? '',
      printerCategories: List<String>.from(data['printerCategories'] ?? []),
      printerSpecs: data['printerSpecs'] ?? '',
      printerColors: data['printerColors'] ?? '',
      printerFeatures: data['printerFeatures'] ?? '',
      printerPrice: (data['printerPrice'] ?? 0).toDouble(),
    );
  }

  // Converts a Printer object into Firestore information.
  Map<String, dynamic> toMap() {
    return {
      'printerName': printerName,
      'manufacturerName': manufacturerName,
      'printerCategories': printerCategories,
      'printerSpecs': printerSpecs,
      'printerColors': printerColors,
      'printerFeatures': printerFeatures,
      'printerPrice': printerPrice,
    };
  }
}
