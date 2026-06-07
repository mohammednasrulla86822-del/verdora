enum OrderStage {
  placed('Order placed', 'Confirmed and prepping'),
  packed('Packed', 'Hand-packed by our team'),
  outForDelivery('Out for delivery', 'Rider on the way'),
  delivered('Delivered', 'Enjoy your harvest 🌿');

  const OrderStage(this.label, this.detail);
  final String label;
  final String detail;
}
