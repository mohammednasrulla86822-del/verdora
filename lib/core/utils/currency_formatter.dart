/// ₹ formatter with no decimals — matches spec line 12-1.
String inr(num value) => '₹${value.toStringAsFixed(0)}';
