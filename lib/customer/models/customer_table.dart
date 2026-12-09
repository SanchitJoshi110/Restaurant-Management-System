class CustomerTable {

  final int tableId;

  final int tableNumber;

  CustomerTable({

    required this.tableId,

    required this.tableNumber,

  });

  factory CustomerTable.fromJson(
      Map<String, dynamic> json) {

    return CustomerTable(

      tableId:

      int.parse(

        json["tableId"].toString(),

      ),

      tableNumber:

      int.parse(

        json["tableNumber"].toString(),

      ),

    );

  }

}