import 'package:flutter/material.dart';

import '../../common_app_bar.dart';
import '../../globalFunctions.dart';
import '../../services/bill_detail_service.dart';
import '../../services/receipt_download_service.dart';

class BillDetailScreen extends StatefulWidget {

  final int docId;

  const BillDetailScreen({

    super.key,

    required this.docId,
  });

  @override
  State<BillDetailScreen> createState() =>
      _BillDetailScreenState();
}

class _BillDetailScreenState extends State<BillDetailScreen> {

  final BillDetailService _service =
  BillDetailService();

  bool isLoading = true;
  bool isPreparingReceipt = false;

  Map<String, dynamic> header = {};

  List items = [];

  double get billAmt =>
      double.tryParse(header["billAmt"]?.toString() ?? "0") ?? 0;

  double get discountAmt =>
      double.tryParse(header["discountAmt"]?.toString() ?? "0") ?? 0;

  @override
  void initState() {

    super.initState();

    loadBill();
  }

  Future<void> loadBill() async {

    final response =
    await _service.getBillDetails(
      widget.docId,
    );

    if (
    response["status"] == true
    ) {

      header =
      response["header"];

      items =
      response["items"];
    }

    if (!mounted) return;

    setState(() {

      isLoading = false;
    });
  }

  @override
  Widget build(BuildContext context) {

    return Scaffold(

      appBar: CommonAppBar(

        title: "Bill Details",

        actions: [

          IconButton(

            icon: isPreparingReceipt
                ? const SizedBox(
              height: 20,
              width: 20,
              child: CircularProgressIndicator(
                strokeWidth: 2,
                color: Colors.white,
              ),
            )
                : const Icon(
              Icons.print,
            ),

            onPressed: isPreparingReceipt
                ? null
                : () async {

              setState(() {
                isPreparingReceipt = true;
              });

              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text("Preparing receipt, please wait..."),
                  duration: Duration(seconds: 2),
                ),
              );

              try {
                await ReceiptDownloadService
                    .downloadAndOpenThermalReceipt(
                  docId: widget.docId,
                  fileNameHint: "Bill_${widget.docId}",
                );
              } catch (e) {
                if (!mounted) return;

                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text(e.toString())),
                );
              }

              if (!mounted) return;

              setState(() {
                isPreparingReceipt = false;
              });
            },
          ),
        ],
      ),

      body: isLoading

          ? const Center(
        child:
        CircularProgressIndicator(),
      )

          : SingleChildScrollView(

        padding:
        const EdgeInsets.all(16),

        child: Column(

          crossAxisAlignment:
          CrossAxisAlignment.start,

          children: [

            // =====================
            // HEADER CARD
            // =====================

            Card(

              elevation: 2,

              child: Padding(

                padding:
                const EdgeInsets.all(
                  16,
                ),

                child: Column(

                  crossAxisAlignment:
                  CrossAxisAlignment.start,

                  children: [

                    _detailRow(

                      "Bill No",

                      "${header["seriesName"]}/${header["billNo"]}",
                    ),

                    const Divider(),

                    _detailRow(

                      "Customer",

                      header["customerName"]
                          ?.toString() ??
                          "-",
                    ),

                    _detailRow(

                      "Phone",

                      header["customerPhone"]
                          ?.toString() ??
                          "-",
                    ),

                    _detailRow(

                      "Payment",

                      header["paymentMethod"]
                          ?.toString() ??
                          "-",
                    ),

                    _detailRow(

                      "Bill Date",

                      globalFunctions.formatDisplayDate(
                        header["billDate"],
                      ),
                    ),

                    _detailRow(

                      "Paid At",

                      globalFunctions.formatDisplayDateTime(
                        header["paidAt"],
                      ),
                    ),

                    const Divider(),

                    if (discountAmt > 0) ...[

                      _detailRow(

                        "Grand Total",

                        "₹${(billAmt + discountAmt).toStringAsFixed(2)}",
                      ),

                      _detailRow(

                        "Discount Amount",

                        "₹${discountAmt.toStringAsFixed(2)}",
                      ),
                    ],

                    _detailRow(

                      "Bill Amount",

                      "₹${header["billAmt"]}",
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(
              height: 20,
            ),

            // =====================
            // ITEMS TITLE
            // =====================

            Text(

              "Bill Items",

              style: Theme.of(context)
                  .textTheme
                  .titleLarge
                  ?.copyWith(
                fontWeight:
                FontWeight.bold,
              ),
            ),

            const SizedBox(
              height: 12,
            ),

            // =====================
            // ITEMS
            // =====================

            ...items.map((item) {

              final quantity =

                  int.tryParse(

                    item["quantity"]
                        .toString(),
                  ) ??
                      0;

              final price =

                  double.tryParse(

                    item["price"]
                        .toString(),
                  ) ??
                      0;

              final lineTotal =
                  quantity * price;

              return Card(

                margin:
                const EdgeInsets.only(
                  bottom: 10,
                ),

                child: ListTile(

                  leading: CircleAvatar(

                    child: Text(
                      quantity.toString(),
                    ),
                  ),

                  title: Text(

                    "${item["itemName"]} (${item["portionType"]})",
                  ),

                  subtitle: Column(
                    crossAxisAlignment:
                    CrossAxisAlignment.start,

                    children: [
                      Text(
                        "Order ID : ${item["orderId"]}",
                      ),

                      Text(
                        "$quantity x ₹${price.toStringAsFixed(2)}",
                      ),
                    ],
                  ),

                  trailing: Text(

                    "₹${lineTotal.toStringAsFixed(2)}",

                    style:
                    const TextStyle(

                      fontSize: 17,

                      fontWeight:
                      FontWeight.bold,
                    ),
                  ),
                ),
              );
            }),

            const SizedBox(
              height: 20,
            ),

            // =====================
            // GRAND TOTAL
            // =====================

            Card(

              color: Theme.of(context)
                  .colorScheme
                  .primaryContainer,

              child: Padding(

                padding:
                const EdgeInsets.all(
                  16,
                ),

                child: Row(

                  mainAxisAlignment:
                  MainAxisAlignment
                      .spaceBetween,

                  children: [

                    const Text(

                      "Grand Total",

                      style: TextStyle(

                        fontWeight:
                        FontWeight.bold,

                        fontSize: 18,
                      ),
                    ),

                    Text(

                      "₹${header["billAmt"]}",

                      style:
                      const TextStyle(

                        fontWeight:
                        FontWeight.bold,

                        fontSize: 20,
                      ),
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(
              height: 12,
            ),

            Text(
              "Amount in Words : ${globalFunctions.amountInWords(billAmt)}",
              style: const TextStyle(
                fontStyle: FontStyle.italic,
                fontWeight: FontWeight.w600,
              ),
            ),

            const SizedBox(
              height: 20,
            ),
          ],
        ),
      ),
    );
  }

  Widget _detailRow(
      String title,
      String value,
      ) {
    return Padding(
      padding: const EdgeInsets.symmetric(
        vertical: 4,
      ),
      child: Row(
        mainAxisAlignment:
        MainAxisAlignment.spaceBetween,
        children: [
          Text(
            title,
            style: const TextStyle(
              fontWeight: FontWeight.w600,
            ),
          ),
          Flexible(
            child: Text(
              value,
              textAlign: TextAlign.right,
            ),
          ),
        ],
      ),
    );
  }
  
}