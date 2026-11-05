class Printer {
  // Variables
  String printerID;
  String manufacturerName;
  String printerType;
  String printerSpecs;
  String printerColors;
  String printerFeatures;
  double printerPrice;

  Printer({
    required this.printerID,
    required this.manufacturerName,
    required this.printerType,
    required this.printerSpecs,
    required this.printerColors,
    required this.printerFeatures,
    required this.printerPrice,
  });

  // Creates a Printer object from Firestore information.
  factory Printer.fromMap(String printerID, Map<String, dynamic> data) {
    return Printer(
      printerID: printerID,
      manufacturerName: data['manufacturerName'] ?? '',
      printerType: data['printerType'] ?? '',
      printerSpecs: data['printerSpecs'] ?? '',
      printerColors: data['printerColors'] ?? '',
      printerFeatures: data['printerFeatures'] ?? '',
      printerPrice: (data['printerPrice'] ?? 0).toDouble(),
    );
  }

  // Converts a Printer object into Firestore information.
  Map<String, dynamic> toMap() {
    return {
      'manufacturerName': manufacturerName,
      'printerType': printerType,
      'printerSpecs': printerSpecs,
      'printerColors': printerColors,
      'printerFeatures': printerFeatures,
      'printerPrice': printerPrice,
    };
  }
}
