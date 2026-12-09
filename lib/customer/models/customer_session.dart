class CustomerSession {

  String customerName;

  int restaurantId;

  int? tableId;

  int? tableNumber;

  CustomerSession({

    required this.customerName,

    required this.restaurantId,

    this.tableId,

    this.tableNumber,

  });

}