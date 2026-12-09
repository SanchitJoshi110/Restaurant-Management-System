class CustomerSessionStorage {

  final int restaurantId;

  final int tableId;

  final int? orderId;

  // Per-order secret token returned by place_customer_order (fix C4). Stored
  // so the customer device can prove ownership when it later reads/updates
  // its own order.
  final String? orderToken;

  final String customerName;

  final int tableNumber;

  const CustomerSessionStorage({

    required this.restaurantId,

    required this.tableId,

    this.orderId,

    this.orderToken,

    required this.customerName,

    required this.tableNumber,
  });

  Map<String, dynamic> toJson() {

    return {

      "restaurantId": restaurantId,

      "tableId": tableId,

      "orderId": orderId,

      "orderToken": orderToken,

      "customerName": customerName,

      "tableNumber": tableNumber,
    };

  }

  factory CustomerSessionStorage.fromJson(
      Map<String, dynamic> json) {

    return CustomerSessionStorage(

      restaurantId: json["restaurantId"],

      tableId: json["tableId"],

      orderId: json["orderId"],

      orderToken: json["orderToken"],

      customerName: json["customerName"],

      tableNumber: int.parse(json["tableNumber"].toString()),

    );

  }

}