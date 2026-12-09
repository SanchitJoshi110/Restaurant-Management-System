import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../common_app_bar.dart';
import '../../services/item_summary_service.dart';

class ItemSummaryScreen extends StatefulWidget {
  @override
  State<StatefulWidget> createState() => _ItemSummaryScreenState();
}

class _ItemSummaryScreenState extends State<ItemSummaryScreen> {

  DateTime fromDate = DateTime.now();

  DateTime toDate = DateTime.now();

  bool isLoading = true;

  bool isLoadingMore = false;

  int currentPage = 1;

  static const int pageSize = 50;

  int totalItems = 0;

  bool get hasMoreItems => items.length < totalItems;

  List items = [];

  final ItemSummaryService _service = ItemSummaryService();

  @override
  void initState() {
    super.initState();

    loadItems();
  }

  Future<void> loadItems() async {

    setState(() {

      isLoading = true;

      currentPage = 1;
    });

    final response =
    await _service.getItemSummary(

      fromDate:
      DateFormat(
        "yyyy-MM-dd",
      ).format(
        fromDate,
      ),

      toDate:
      DateFormat(
        "yyyy-MM-dd",
      ).format(
        toDate,
      ),

      page: currentPage,

      pageSize: pageSize,
    );

    if (
    response["status"] == true
    ) {

      items =
      response["items"];

      totalItems =
          response["totalItems"] ?? items.length;
    }

    if (!mounted) {
      return;
    }

    setState(() {

      isLoading = false;
    });
  }

  Future<void> loadMoreItems() async {

    if (isLoadingMore || !hasMoreItems) return;

    setState(() {
      isLoadingMore = true;
    });

    final response =
    await _service.getItemSummary(

      fromDate:
      DateFormat(
        "yyyy-MM-dd",
      ).format(
        fromDate,
      ),

      toDate:
      DateFormat(
        "yyyy-MM-dd",
      ).format(
        toDate,
      ),

      page: currentPage + 1,

      pageSize: pageSize,
    );

    if (response["status"] == true) {

      currentPage++;

      items.addAll(response["items"] ?? []);

      totalItems = response["totalItems"] ?? totalItems;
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
    loadItems();
  }

  @override
  Widget build(BuildContext context) {

    final isDesktop =
        MediaQuery.of(context).size.width > 900;

    return Scaffold(

      appBar: CommonAppBar(
        title: "Item Summary",
        actions: isDesktop
            ? [
                IconButton(
                  icon: const Icon(Icons.refresh),
                  tooltip: "Refresh",
                  onPressed: isLoading ? null : loadItems,
                ),
              ]
            : null,
      ),

      body: Column(

        children: [

          // =====================
          // DATE FILTERS
          // =====================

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

                const SizedBox(
                  width: 12,
                ),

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

          const SizedBox(
            height: 8,
          ),

          Expanded(

            child:

            isLoading

                ? const Center(

              child:
              CircularProgressIndicator(),
            )

                : isDesktop

                ? _buildDesktopGrid()

                : _buildMobileList(),
          ),
        ],
      ),
    );
  }

  Widget _buildDesktopGrid() {

    return Padding(

      padding:
      const EdgeInsets.symmetric(
        horizontal: 16,
      ),

      child: Column(

        children: [

          Container(

            width: double.infinity,

            padding:
            const EdgeInsets.symmetric(

              horizontal: 16,

              vertical: 14,
            ),

            decoration: BoxDecoration(

              color:
              Theme.of(context)

                  .colorScheme

                  .primaryContainer,

              borderRadius:
              BorderRadius.circular(
                12,
              ),
            ),

            child: const Row(

              children: [

                Expanded(
                  flex: 1,
                  child: Text("SNo."),
                ),

                Expanded(
                  flex: 5,
                  child: Text("Item Name"),
                ),

                Expanded(
                  flex: 2,
                  child: Text("Price"),
                ),

                Expanded(
                  flex: 2,
                  child: Text("Qty"),
                ),

                Expanded(
                  flex: 2,
                  child: Text("Amount"),
                ),
              ],
            ),
          ),

          const SizedBox(
            height: 8,
          ),

          Expanded(

            child: ListView.builder(

              itemCount:
              items.length + (hasMoreItems ? 1 : 0),

              itemBuilder:
                  (context, index) {

                if (index == items.length) {
                  return _buildLoadMoreButton();
                }

                final item =
                items[index];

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

                  decoration:
                  BoxDecoration(

                    border: Border.all(

                      color:
                      Colors.grey.shade300,
                    ),

                    borderRadius:
                    BorderRadius.circular(
                      12,
                    ),
                  ),

                  child: Row(

                    children: [

                      Expanded(
                        flex: 1,
                        child: Text(
                          "${index + 1}",
                        ),
                      ),

                      Expanded(
                        flex: 5,
                        child: Text(

                          "${item["itemName"]}"

                              " (${item["portionType"]})",
                        ),
                      ),

                      Expanded(
                        flex: 2,
                        child: Text(
                          "₹${item["price"]}",
                        ),
                      ),

                      Expanded(
                        flex: 2,
                        child: Text(

                          item["totalQty"]
                              .toString(),
                        ),
                      ),

                      Expanded(
                        flex: 2,
                        child: Text(

                          "₹${item["totalAmount"]}",
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMobileList() {

    return RefreshIndicator(
      onRefresh: loadItems,
      child: ListView.builder(

      itemCount:
      items.length + (hasMoreItems ? 1 : 0),

      itemBuilder:
          (context, index) {

        if (index == items.length) {
          return _buildLoadMoreButton();
        }

        final item =
        items[index];

        return Card(

          margin:
          const EdgeInsets.symmetric(

            horizontal: 12,

            vertical: 6,
          ),

          child: ListTile(

            title: Text(

              "${item["itemName"]}"

                  " (${item["portionType"]})",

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

              child: Column(

                crossAxisAlignment:
                CrossAxisAlignment.start,

                children: [

                  Text(
                    "Price : ₹${item["price"]}",
                  ),

                  Text(
                    "Quantity : ${item["totalQty"]}",
                  ),

                  Text(
                    "Amount : ₹${item["totalAmount"]}",
                  ),
                ],
              ),
            ),

            leading: CircleAvatar(

              child: Text(
                "${index + 1}",
              ),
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
          onPressed: loadMoreItems,
          child: const Text("Load More"),
        ),
      ),
    );
  }
 }