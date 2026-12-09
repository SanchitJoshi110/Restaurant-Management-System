import 'dart:async';

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../common_app_bar.dart';
import '../../core/session/user_session.dart';
import '../../globalFunctions.dart';
import '../../services/bill_summary_service.dart';
import '../../services/staff_service.dart';
import 'bill_detail_screen.dart';

class BillSummaryScreen extends StatefulWidget{
    const BillSummaryScreen({super.key});
    @override
    State<BillSummaryScreen> createState() => _BillSummaryScreenState();
  }

  class _BillSummaryScreenState extends State<BillSummaryScreen>{

  final BillSummaryService _service = BillSummaryService();
  final StaffService _staffService = StaffService();

  // A Cashier can only ever see their own bills - the cashier filter
  // dropdown (and the get_users.php call behind it, which is Admin-only)
  // is only shown for Admin. The backend enforces the same rule
  // independently, this just keeps a Cashier from seeing a dropdown that
  // wouldn't do anything for them anyway.
  bool get isAdmin => UserSession.role == "Admin";

    DateTime fromDate = DateTime.now();

    DateTime toDate = DateTime.now();

    bool isLoading = true;

    bool isLoadingMore = false;

    int currentPage = 1;

    static const int pageSize = 50;

    int totalBillsList = 0;

    bool get hasMoreBills => bills.length < totalBillsList;

    List bills = [];

    Map<String, dynamic> summary = {};

    // null = "All Cashiers" (default, unfiltered behavior).
    List cashierOptions = [];
    int? selectedCashierId;

    final billSearchController =
      TextEditingController();

    Timer? _searchDebounce;

    @override
    void initState() {
      super.initState();

      billSearchController.addListener(
        _onSearchChanged,
      );

      loadBills();

      if (isAdmin) {
        _loadCashiers();
      }
    }

    Future<void> _loadCashiers() async {
      final response = await _staffService.getUsers();

      if (!mounted) return;

      if (response["status"] == true) {
        setState(() {
          cashierOptions = (response["data"] as List)
              .where((u) => u["role"] == "Cashier")
              .toList();
        });
      }
    }

    void _onCashierChanged(int? userId) {
      setState(() => selectedCashierId = userId);
      loadBills();
    }

  @override
  void dispose() {

    _searchDebounce?.cancel();

    billSearchController.dispose();

    super.dispose();
  }

  void _onSearchChanged() {

    if (_searchDebounce?.isActive ?? false) {

      _searchDebounce!.cancel();
    }

    _searchDebounce = Timer(

      const Duration(
        milliseconds: 300,
      ),

          () {

        loadBills();
      },
    );
  }

  Future<void> loadBills() async {

    setState(() {
      isLoading = true;
      currentPage = 1;
    });

    final response =
    await _service.getBills(

      fromDate:
      DateFormat("yyyy-MM-dd")
          .format(fromDate),

      toDate:
      DateFormat("yyyy-MM-dd")
          .format(toDate),

      billSearch:
      billSearchController.text
          .trim(),

      page: currentPage,

      pageSize: pageSize,

      cashierUserId: selectedCashierId,
    );

    if (response["status"] == true) {

      bills = response["bills"] ?? [];

      summary =
          response["summary"] ?? {};

      totalBillsList =
          response["totalBillsList"] ?? bills.length;
    }

    if (!mounted) return;

    setState(() {
      isLoading = false;
    });
  }

  Future<void> loadMoreBills() async {

    if (isLoadingMore || !hasMoreBills) return;

    setState(() {
      isLoadingMore = true;
    });

    final response =
    await _service.getBills(

      fromDate:
      DateFormat("yyyy-MM-dd")
          .format(fromDate),

      toDate:
      DateFormat("yyyy-MM-dd")
          .format(toDate),

      billSearch:
      billSearchController.text
          .trim(),

      page: currentPage + 1,

      pageSize: pageSize,

      cashierUserId: selectedCashierId,
    );

    if (response["status"] == true) {

      currentPage++;

      bills.addAll(response["bills"] ?? []);

      totalBillsList =
          response["totalBillsList"] ?? totalBillsList;
    }

    if (!mounted) return;

    setState(() {
      isLoadingMore = false;
    });
  }

  Future<void> selectDate(
      bool isFromDate,
      ) async {

    final picked =
    await showDatePicker(

      context: context,

      initialDate:

      isFromDate
          ? fromDate
          : toDate,

      firstDate:
      DateTime(2020),

      lastDate:
      DateTime(2100),
    );

    if (picked == null) {
      return;
    }

      setState(() {
          if (isFromDate) {

            fromDate = picked;

          } else {

            toDate = picked;
          }
      });

      loadBills();
    }

    @override
    Widget build(BuildContext context) {

      final isDesktop =
          MediaQuery.of(context).size.width > 900;

      return Scaffold(

        appBar: CommonAppBar(
          title: "Bill Summary",
          actions: isDesktop
              ? [
                  IconButton(
                    icon: const Icon(Icons.refresh),
                    tooltip: "Refresh",
                    onPressed: isLoading ? null : loadBills,
                  ),
                ]
              : null,
        ),

        body: Column(

          children: [

            TextField(

              controller:
              billSearchController,

              decoration: InputDecoration(

                labelText:
                "Search Bill No",

                hintText:
                "10 or Demo1-A/10",

                prefixIcon:
                const Icon(Icons.search),

                border:
                const OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 12),

            // ======================
            // FILTERS
            // ======================

            Padding(

              padding:
              const EdgeInsets.all(16),

              child: Row(

                children: [

                  Expanded(

                    child: OutlinedButton(

                      onPressed: () {
                        selectDate(true);
                      },

                      child: Text(

                        DateFormat(
                          "dd-MM-yyyy",
                        ).format(
                          fromDate,
                        ),
                      ),
                    ),
                  ),

                  const SizedBox(width: 12),

                  Expanded(

                    child: OutlinedButton(

                      onPressed: () {
                        selectDate(false);
                      },

                      child: Text(

                        DateFormat(
                          "dd-MM-yyyy",
                        ).format(
                          toDate,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),

            // ======================
            // CASHIER FILTER (Admin only)
            // ======================

            if (isAdmin)
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
              child: DropdownButtonFormField<int?>(
                value: selectedCashierId,
                isExpanded: true,
                decoration: const InputDecoration(
                  labelText: "Cashier",
                  prefixIcon: Icon(Icons.person_outline),
                  border: OutlineInputBorder(),
                ),
                items: [
                  const DropdownMenuItem<int?>(
                    value: null,
                    child: Text("All Cashiers"),
                  ),
                  ...cashierOptions.map<DropdownMenuItem<int?>>((user) {
                    return DropdownMenuItem<int?>(
                      value: user["userId"],
                      child: Text(user["username"] ?? ""),
                    );
                  }),
                ],
                onChanged: _onCashierChanged,
              ),
            ),

            // ======================
            // SUMMARY
            // ======================

            if (summary.isNotEmpty)

              Padding(

                padding:
                const EdgeInsets.symmetric(
                  horizontal: 16,
                ),

                child: Card(

                  child: Padding(

                    padding:
                    const EdgeInsets.all(16),

                    child: Column(

                      children: [

                        _summaryRow(
                          "Total Bills",
                          summary[
                          "totalBills"
                          ].toString(),
                        ),

                        _summaryRow(
                          "Cash",
                          "₹${summary["cashCollection"]}",
                        ),

                        _summaryRow(
                          "Card",
                          "₹${summary["cardCollection"]}",
                        ),

                        _summaryRow(
                          "UPI",
                          "₹${summary["upiCollection"]}",
                        ),

                        const Divider(),

                        _summaryRow(
                          "Grand Total",
                          "₹${summary["grandTotal"]}",
                        ),
                      ],
                    ),
                  ),
                ),
              ),

            const SizedBox(height: 12),

            // ======================
            // BILL LIST
            // ======================

            Expanded(
              child: isLoading

                  ? const Center(
                      child: CircularProgressIndicator(),
                    )

                  : isDesktop

                      ? _buildDesktopBillList()

                      : _buildMobileBillList(),
            )
          ],
        ),
      );
    }

  Widget _buildDesktopBillList() {

    const snoFlex = 1;
    const billNoFlex = 2;
    const dateFlex = 3;
    const customerFlex = 3;
    const paymentFlex = 2;
    const amountFlex = 2;

    return Column(

      children: [

        // HEADER

        Container(

          width: double.infinity,

          padding: const EdgeInsets.symmetric(
            horizontal: 16,
            vertical: 14,
          ),

          decoration: BoxDecoration(

            color: Theme.of(context)
                .colorScheme
                .primaryContainer,

            borderRadius:
            BorderRadius.circular(12),
          ),

          child: const Row(

            children: [

              Expanded(
                flex: snoFlex,
                child: Text("SNo"),
              ),

              Expanded(
                flex: billNoFlex,
                child: Text("Bill No"),
              ),

              Expanded(
                flex: dateFlex,
                child: Text("Date"),
              ),

              Expanded(
                flex: customerFlex,
                child: Text("Customer"),
              ),

              Expanded(
                flex: paymentFlex,
                child: Text("Payment"),
              ),

              Expanded(
                flex: amountFlex,
                child: Text("Amount"),
              ),

              SizedBox(
                width: 60,
              ),
            ],
          ),
        ),

        const SizedBox(height: 8),

        Expanded(

          child: ListView.builder(

            itemCount:
            bills.length + (hasMoreBills ? 1 : 0),

            itemBuilder: (context, index) {

              if (index == bills.length) {
                return _buildLoadMoreButton();
              }

              final bill = bills[index];

              return Container(

                margin:
                const EdgeInsets.only(
                  bottom: 8,
                ),

                padding:
                const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 12,
                ),

                decoration: BoxDecoration(

                  border: Border.all(
                    color: Colors.grey.shade300,
                  ),

                  borderRadius:
                  BorderRadius.circular(12),
                ),

                child: Row(

                  children: [

                    Expanded(
                      flex: snoFlex,
                      child: Text(
                        "${index + 1}",
                      ),
                    ),

                    Expanded(
                      flex: billNoFlex,
                      child: Text(
                        "${bill["seriesName"]}/${bill["billNo"]}",
                      ),
                    ),

                    Expanded(
                      flex: dateFlex,
                      child: Text(
                        globalFunctions.formatDisplayDate(bill["billDate"]),
                      ),
                    ),

                    Expanded(
                      flex: customerFlex,
                      child: Text(
                        bill["customerName"]?.toString().trim().isNotEmpty == true
                            ? bill["customerName"] : "-",
                      ),
                    ),

                    Expanded(
                      flex: paymentFlex,
                      child: Text(
                        bill["paymentMethod"],
                      ),
                    ),

                    Expanded(
                      flex: amountFlex,
                      child: Text(
                        "₹${bill["billAmt"]}",
                      ),
                    ),

                    SizedBox(

                      width: 60,

                      child: IconButton(

                        icon: const Icon(
                          Icons.visibility,
                        ),

                        onPressed: () {

                          Navigator.push(

                            context,

                            MaterialPageRoute(

                              builder: (_) =>

                                  BillDetailScreen(

                                    docId:
                                    int.parse(
                                      bill["DocId"]
                                          .toString(),
                                    ),
                                  ),
                            ),
                          );
                        },
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _buildMobileBillList() {

    return RefreshIndicator(
      onRefresh: loadBills,
      child: ListView.builder(

      itemCount:
      bills.length + (hasMoreBills ? 1 : 0),

      itemBuilder: (context, index) {

        if (index == bills.length) {
          return _buildLoadMoreButton();
        }

        final bill = bills[index];

        return Card(

          margin:
          const EdgeInsets.symmetric(
            horizontal: 12,
            vertical: 6,
          ),

          child: ListTile(

            title: Row(

              children: [

                Expanded(

                  child: Text(

                    "${bill["seriesName"]}/${bill["billNo"]}",

                    style: const TextStyle(
                      fontWeight:
                      FontWeight.bold,
                    ),
                  ),
                ),

                Text(
                  "₹${bill["billAmt"]}",
                ),
              ],
            ),

            subtitle: Padding(

              padding:
              const EdgeInsets.only(
                top: 6,
              ),

              child: Column(

                crossAxisAlignment:
                CrossAxisAlignment.start,

                children: [

                  Text(
                    bill["customerName"]?.toString().trim().isNotEmpty == true
                        ? bill["customerName"] : "-",
                  ),

                  Text(
                    "${bill["paymentMethod"]} • ${globalFunctions.formatDisplayDate(bill["billDate"])}",
                  ),
                ],
              ),
            ),

            trailing: IconButton(

              icon: const Icon(
                Icons.visibility,
              ),

              onPressed: () {

                Navigator.push(

                  context,

                  MaterialPageRoute(

                    builder: (_) =>

                        BillDetailScreen(

                          docId:
                          int.parse(
                            bill["DocId"]
                                .toString(),
                          ),
                        ),
                  ),
                );
              },
            ),
          ),
        );
      },
      ),
    );
  }

    Widget _buildLoadMoreButton() {

      return Padding(

        padding: const EdgeInsets.symmetric(vertical: 16),

        child: Center(

          child: isLoadingMore

              ? const CircularProgressIndicator()

              : OutlinedButton(
            onPressed: loadMoreBills,
            child: const Text("Load More"),
          ),
        ),
      );
    }

    Widget _summaryRow(

        String title,
        String value,

        ) {

      return Padding(

        padding:
        const EdgeInsets.symmetric(
          vertical: 4,
        ),

        child: Row(

          mainAxisAlignment:
          MainAxisAlignment.spaceBetween,

          children: [

            Text(title),

            Text(

              value,

              style:
              const TextStyle(
                fontWeight:
                FontWeight.bold,
              ),
            ),
          ],
        ),
      );
    }
}

