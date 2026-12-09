import 'package:flutter/material.dart';

import '../../common_app_bar.dart';
import '../../services/kitchen_service.dart';

class UnavailableItemsScreen extends StatefulWidget {
  const UnavailableItemsScreen({super.key});

  @override
  State<UnavailableItemsScreen> createState() =>
      _UnavailableItemsScreenState();
}

class _UnavailableItemsScreenState
    extends State<UnavailableItemsScreen> {

  final KitchenService _kitchenService = KitchenService();

  bool isLoading = true;

  final searchController =
  TextEditingController();

  List<Map<String, dynamic>> allItems = [];

  List<Map<String, dynamic>> filteredItems = [];

  @override
  void initState() {
    super.initState();

    fetchItems();

    searchController.addListener(
      filterItems,
    );
  }

  @override
  void dispose() {

    searchController.dispose();

    super.dispose();
  }

  Future<void> fetchItems() async {

    setState(() {

      isLoading = true;
    });

    try {

      final response = await _kitchenService.getMenuAvailability();

      if (

      response["status"] == true

      ) {

        allItems =

        List<Map<String, dynamic>>
            .from(

          response["data"],
        );

        filterItems();
      }

    } catch (e) {

      debugPrint("fetchItems: $e");

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text("Couldn't load menu items, please try again."),
          ),
        );
      }
    }

    if (!mounted) {
      return;
    }

    setState(() {

      isLoading = false;
    });
  }

  void filterItems() {

    final query =

    searchController.text
        .trim()
        .toLowerCase();

    filteredItems =

        allItems.where(

              (item) {

            return item["itemName"]

                .toString()

                .toLowerCase()

                .contains(query);
          },

        ).toList();

    filteredItems.sort(

          (a, b) {

        final aAvailable =
            a["isAvailable"] == true;

        final bAvailable =
            b["isAvailable"] == true;

        if (

        aAvailable == bAvailable

        ) {

          return a["itemName"]

              .compareTo(
              b["itemName"]);
        }

        return aAvailable ? 1 : -1;
      },
    );

    setState(() {});
  }

  Future<void> updateAvailability(

      int itemId,

      bool isAvailable,

      int index,

      ) async {

    final bool previousValue =
        filteredItems[index]["isAvailable"] == true;

    // Flip immediately so the switch responds without waiting on the
    // network - the server call happens in the background below.
    filteredItems[index]
    ["isAvailable"] =

        isAvailable;

    for (

    var item in allItems

    ) {

      if (

      item["itemId"] == itemId

      ) {

        item["isAvailable"] =
            isAvailable;

        break;
      }
    }

    filterItems();

    try {

      await _kitchenService.updateMenuAvailability(
        itemId: itemId,
        isAvailable: isAvailable,
      );

    } catch (e) {

      debugPrint("updateAvailability: $e");

      // Revert - the server never actually saved this change.
      for (

      var item in allItems

      ) {

        if (

        item["itemId"] == itemId

        ) {

          item["isAvailable"] =
              previousValue;

          break;
        }
      }

      filterItems();

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text("Couldn't update item availability, please try again."),
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {

    return Scaffold(

      appBar: CommonAppBar(
        title: "Unavailable Items",
        actions: [
          IconButton(
            tooltip: "Refresh",
            icon: const Icon(Icons.refresh),
            onPressed: isLoading ? null : fetchItems,
          ),
        ],
      ),

      body: isLoading

          ? const Center(

        child:
        CircularProgressIndicator(),
      )

          : Column(

        children: [

          Padding(

            padding:
            const EdgeInsets.all(
              16,
            ),

            child: TextField(

              controller:
              searchController,

              decoration:
              const InputDecoration(

                prefixIcon:
                Icon(Icons.search),

                labelText:
                "Search Item",

                border:
                OutlineInputBorder(),
              ),
            ),
          ),

          Expanded(

            child: RefreshIndicator(
              onRefresh: fetchItems,
              child: ListView.builder(

              itemCount:
              filteredItems.length,

              itemBuilder:

                  (context, index) {

                final item =

                filteredItems[index];

                final isAvailable =

                    item["isAvailable"]
                        == true;

                return ListTile(

                  leading: Icon(

                    isAvailable

                        ? Icons.check_circle

                        : Icons.cancel,

                    color:

                    isAvailable

                        ? Colors.green

                        : Colors.red,
                  ),

                  title: Text(

                    item["itemName"],
                  ),

                  subtitle: Text(

                    item["category"].toString(),
                  ),

                  trailing: Switch(

                    value:
                    isAvailable,

                    onChanged:
                        (value) {

                      updateAvailability(

                        item["itemId"],

                        value,

                        index,
                      );
                    },
                  ),
                );
              },
            ),
            ),
          ),
        ],
      ),
    );
  }
}