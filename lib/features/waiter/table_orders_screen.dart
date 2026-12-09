import 'package:flutter/material.dart';
import 'package:restaurant_management/common_app_bar.dart';

import '../../services/order_fetch_service.dart';
import '../../services/table_service.dart';
import '../../widgets/dialogs/order_type_dialog.dart';
import '../waiter/menu_screen.dart';

class TableOrdersScreen extends StatefulWidget {

  final int tableId;
  final int tableNumber;
  final String tableStatus;

  const TableOrdersScreen({
    super.key,
    required this.tableId,
    required this.tableNumber,
    required this.tableStatus,
  });

  @override
  State<TableOrdersScreen> createState() =>
      _TableOrdersScreenState();
}

class _TableOrdersScreenState
    extends State<TableOrdersScreen> {

  bool isLoading = true;

  final OrderFetchService _orderFetchService = OrderFetchService();
  final TableService _tableService = TableService();

  List orders = [];

  @override
  void initState() {
    super.initState();

    fetchOrders();
  }


  void _openOrderByType(String orderType) {

    final matchingOrders = orders.where(

          (order) =>

      order["orderType"] == orderType,

    ).toList();

    // ✅ Existing order found

    if (matchingOrders.isNotEmpty) {

      final existingOrder = matchingOrders.first;

      Navigator.push(

        context,

        MaterialPageRoute(

          builder: (_) => MenuScreen(

            tableId: widget.tableId,

            tableNumber: widget.tableNumber,

            orderType: orderType,

            orderId: int.parse(

              existingOrder["orderId"].toString(),

            ),

          ),

        ),

      ).then((_) {

        fetchOrders();

      });

      return;

    }

    // ✅ Create new order

    Navigator.push(

      context,

      MaterialPageRoute(

        builder: (_) => MenuScreen(

          tableId: widget.tableId,

          tableNumber: widget.tableNumber,

          orderType: orderType,

        ),

      ),

    ).then((_) {

      fetchOrders();

    });

  }

  Future<void> fetchOrders() async {

    try {

      final response = await _orderFetchService.getMergedTableOrders(
        widget.tableId,
      );

      if (response["status"] == true) {

        setState(() {

          orders =
          List<Map<String, dynamic>>.from(
              response["orders"]);

          isLoading = false;
        });
      }

    } catch (e) {

      setState(() {
        isLoading = false;
      });
    }
  }

  Future<void> closeTable() async {

    try {

      final response =
      await _tableService.markTableBilling(widget.tableId);

      if (response["status"] == true) {

        if (!mounted) return;

        ScaffoldMessenger.of(context)
            .showSnackBar(

          const SnackBar(

            content: Text(
              "Table sent for billing",
            ),
          ),
        );

        Navigator.pop(context);

      } else {

        ScaffoldMessenger.of(context)
            .showSnackBar(

          SnackBar(

            content: Text(
                response["message"]),
          ),
        );
      }

    } catch (e) {

      ScaffoldMessenger.of(context)
          .showSnackBar(

        SnackBar(
          content: Text(e.toString()),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {

    final theme = Theme.of(context);

    return Scaffold(

      appBar: CommonAppBar(
        title: "Table ${widget.tableNumber} Orders",
        actions: [

          IconButton(
            tooltip: "Refresh",
            icon: const Icon(Icons.refresh),
            onPressed: isLoading ? null : fetchOrders,
          ),

          IconButton(

            tooltip: "Add Order",

            icon: const Icon(Icons.add_circle_outline),

            onPressed: () async {


              final orderType = await OrderTypeDialog.show(context);

              if (orderType == null) {
                return;
              }


              _openOrderByType(orderType);

            },

          ),

        ],
      ),


      bottomNavigationBar: Container(

        padding: const EdgeInsets.all(16),

        child: ElevatedButton.icon(

          style: ElevatedButton.styleFrom(

            padding:
            const EdgeInsets.symmetric(
                vertical: 16),

            backgroundColor:
            Colors.red,
          ),

          onPressed: () {

            showDialog(

              context: context,

              builder: (_) {

                return AlertDialog(

                  title: const Text(
                    "Close Order",
                  ),

                  content: const Text(
                      "Send this table for billing?"
                  ),

                  actions: [

                    TextButton(

                      onPressed: () {

                        Navigator.pop(context);
                      },

                      child: const Text(
                        "Cancel",
                      ),
                    ),

                    ElevatedButton(

                      onPressed: () async {

                        Navigator.pop(context);

                        await closeTable();
                      },

                      child: const Text(
                        "OK",
                      ),
                    ),
                  ],
                );
              },
            );
          },

          icon: const Icon(
            Icons.receipt_long,
          ),

          label: const Text(
            "Send To Cashier",
          ),
        ),
      ),

      body: isLoading

          ? const Center(
        child:
        CircularProgressIndicator(),
      )

          : RefreshIndicator(
        onRefresh: fetchOrders,
        child: ListView.builder(

        padding:
        const EdgeInsets.all(16),

        itemCount: orders.length,

        itemBuilder: (context, index) {

          final order = orders[index];

          return Container(

            margin:
            const EdgeInsets.only(
              bottom: 14,
            ),

            decoration: BoxDecoration(

              color: theme.cardColor,

              borderRadius:
              BorderRadius.circular(
                16,
              ),

              boxShadow: [
                BoxShadow(
                  color: Colors.black
                      .withOpacity(0.05),

                  blurRadius: 8,

                  offset:
                  const Offset(0, 4),
                ),
              ],
            ),

            child: ListTile(

              contentPadding:
              const EdgeInsets.all(
                14,
              ),

              leading: CircleAvatar(

                backgroundColor:

                order["orderType"] ==
                    "Takeaway"

                    ? Colors.orange
                    .withOpacity(
                    0.15)

                    : Colors.green
                    .withOpacity(
                    0.15),

                child: Icon(

                  order["orderType"] ==
                      "Takeaway"

                      ? Icons
                      .takeout_dining

                      : Icons
                      .restaurant,

                  color:
                  order["orderType"] ==
                      "Takeaway"

                      ? Colors.orange

                      : Colors.green,
                ),
              ),

              title: Text(

                "${order["orderType"]} Order",

                style: const TextStyle(
                  fontWeight:
                  FontWeight.bold,
                ),
              ),

              subtitle: Padding(

                padding:
                const EdgeInsets.only(
                  top: 6,
                ),

                child: Text(

                  order["kitchenStatus"]
                      ?.toString() ??
                      "Order Sent",
                ),
              ),

              trailing: const Icon(
                Icons.arrow_forward_ios,
                size: 16,
              ),

              onTap: () {
                if (widget.tableStatus == "Billing") {

                  ScaffoldMessenger.of(context)
                      .showSnackBar(

                    const SnackBar(
                      content: Text(
                        "Table is locked for billing",
                      ),
                    ),
                  );

                  return;
                }
                Navigator.push(

                  context,

                  MaterialPageRoute(

                    builder: (_) =>
                        MenuScreen(

                          tableId:
                          widget.tableId,

                          tableNumber:
                          widget.tableNumber,

                          orderId: int.parse(
                            order["orderId"].toString(),
                          ),

                          orderType:
                          order["orderType"],
                        ),
                  ),
                ).then((_) {

                  fetchOrders();
                });
              },
            ),
          );
        },
      ),
      ),
    );
  }
}