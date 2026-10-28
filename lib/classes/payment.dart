class Payment {
  int paymentID;
  double paymentAmount;
  String paymentStatus;
  String paymentMethod;

  Payment({
    required this.paymentID,
    required this.paymentAmount,
    required this.paymentStatus,
    required this.paymentMethod,
  });

  // Functions
  void processPayment() {}

  void confirmPayment() {}
}
