class Payment {
  // Variables
  String paymentID;
  String orderID;
  double paymentAmount;
  String paymentStatus;
  String paymentMethod;

  Payment({
    required this.paymentID,
    required this.orderID,
    required this.paymentAmount,
    required this.paymentStatus,
    required this.paymentMethod,
  });

  // Converts Payment objects into map.
  Map<String, dynamic> toMap() {
    return {
      'orderID': orderID,
      'paymentAmount': paymentAmount,
      'paymentStatus': paymentStatus,
      'paymentMethod': paymentMethod,
    };
  }

  // Creates a Payment object from Firestore database.
  factory Payment.fromMap(String paymentID, Map<String, dynamic> data) {
    return Payment(
      paymentID: paymentID,
      orderID: data['orderID'] ?? '',
      paymentAmount: (data['paymentAmount'] ?? 0).toDouble(),
      paymentStatus: data['paymentStatus'] ?? 'Pending',
      paymentMethod: data['paymentMethod'] ?? '',
    );
  }
}
