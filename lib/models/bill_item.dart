class BillItem {

  final String name;
  final double price;
  final int quantity;

  BillItem({

    required this.name,
    required this.price,
    required this.quantity,
  });

  double get total =>
      price * quantity;
}