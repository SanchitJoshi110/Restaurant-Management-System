class PendingCustomerOrder {

  final int orderId;

  final int tableId;

  final int tableNumber;

  final String customerName;

  final int totalQuantity;

  final int totalMenuItems;

  final DateTime createdAt;

  PendingCustomerOrder({

    required this.orderId,

    required this.tableId,

    required this.tableNumber,

    required this.customerName,

    required this.totalQuantity,

    required this.totalMenuItems,

    required this.createdAt,

  });

  factory PendingCustomerOrder.fromJson(
      Map<String, dynamic> json) {

    return PendingCustomerOrder(

      orderId: int.parse(
        json["orderId"].toString(),
      ),

      tableId: int.parse(
        json["tableId"].toString(),
      ),

      tableNumber: int.parse(
        json["tableNumber"].toString(),
      ),

      customerName:
      json["customerName"] ?? "",

      totalQuantity: int.parse(
        json["totalQuantity"].toString(),
      ),

      totalMenuItems: int.parse(
        json["totalMenuItems"].toString(),
      ),

      createdAt: DateTime.parse(
        json["createdAt"],
      ),

    );

  }

}