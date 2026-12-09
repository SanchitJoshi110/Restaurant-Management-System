import 'package:flutter/material.dart';

import '../../services/table_service.dart';
import '../models/customer_table.dart';

class SelectTableScreen extends StatefulWidget {

  final int restaurantId;

  const SelectTableScreen({

    super.key,

    required this.restaurantId,

  });

  @override
  State<SelectTableScreen> createState() =>
      _SelectTableScreenState();

}

class _SelectTableScreenState extends State<SelectTableScreen> {

  final TableService _tableService = TableService();

  bool loading = true;

  List<CustomerTable> tables = [];

  @override
  void initState() {
    super.initState();

    loadTables();
  }

  Future<void> loadTables() async {
    setState(() {
      loading = true;
    });

    try {
      final response = await _tableService.getAvailableTables(
        widget.restaurantId,
      );

      if (response["status"] == true) {
        tables = (response["data"] as List)

            .map(

              (e) =>

              CustomerTable.fromJson(e),

        )

            .toList();
      }
    }

    catch (e) {
      debugPrint("loadTables: $e");

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text("Couldn't load tables, please try again."),
          ),
        );
      }
    }

    if (mounted) {
      setState(() {
        loading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {

    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Scaffold(

      backgroundColor: theme.scaffoldBackgroundColor,

      body: Container(

        decoration: BoxDecoration(

          gradient: isDark
              ? null
              : const LinearGradient(

            begin: Alignment.topCenter,

            end: Alignment.bottomCenter,

            colors: [

              Color(0xFFFFF4E8),

              Color(0xFFFFFBF8),

              Color(0xFFF8F8F8),

            ],

          ),

        ),

        child: SafeArea(

          child: loading

              ? const Center(
            child: CircularProgressIndicator(),
          )

              : tables.isEmpty

              ? _buildEmptyState()

              : RefreshIndicator(
            onRefresh: loadTables,
            child: CustomScrollView(

            physics: const BouncingScrollPhysics(),

            slivers: [

              SliverToBoxAdapter(

                child: _buildHeader(),

              ),

              SliverPadding(

                padding: const EdgeInsets.symmetric(
                  horizontal: 24,
                  vertical: 16,
                ),

                sliver: SliverGrid(

                  delegate: SliverChildBuilderDelegate(

                        (context, index) {

                      return _buildTableCard(
                        tables[index],
                      );

                    },

                    childCount: tables.length,
                  ),

                  gridDelegate:

                  SliverGridDelegateWithMaxCrossAxisExtent(
                    maxCrossAxisExtent: 180,
                    mainAxisSpacing: 20,
                    crossAxisSpacing: 20,
                    childAspectRatio: MediaQuery.of(context).size.width < 500
                        ? 0.80
                        : 0.92,
                  ),
                ),
              ),

            ],

          ),
            ),

        ),

      ),

    );

  }

  Widget _buildHeader() {

    return Padding(

      padding: const EdgeInsets.fromLTRB(
        24,
        20,
        24,
        12,
      ),

      child: Column(

        children: [

          Container(

            width: 82,

            height: 82,

            decoration: BoxDecoration(

              shape: BoxShape.circle,

              gradient: const LinearGradient(

                colors: [

                  Color(0xFFFFA726),

                  Color(0xFFF57C00),

                ],
              ),

              boxShadow: [

                BoxShadow(

                  color: Colors.orange.withOpacity(.30),

                  blurRadius: 25,

                  offset: const Offset(0, 10),

                ),

              ],
            ),

            child: const Icon(

              Icons.table_restaurant,

              color: Colors.white,

              size: 42,

            ),
          ),

          const SizedBox(height: 18),

          const Text(

            "Choose Your Table",

            style: TextStyle(

              fontSize: 30,

              fontWeight: FontWeight.bold,

            ),
          ),

          const SizedBox(height: 8),

          Text(

            "Tap on your table number to continue.",

            textAlign: TextAlign.center,

            style: TextStyle(

              color: Theme.of(context).colorScheme.onSurfaceVariant,

              fontSize: 15,

            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState() {

    return Center(

      child: Padding(

        padding: const EdgeInsets.all(40),

        child: Column(

          mainAxisAlignment: MainAxisAlignment.center,

          children: [

            Icon(

              Icons.table_bar_outlined,

              size: 90,

              color: Theme.of(context).colorScheme.onSurfaceVariant,

            ),

            const SizedBox(height: 25),

            const Text(

              "No Tables Available",

              style: TextStyle(

                fontSize: 24,

                fontWeight: FontWeight.bold,

              ),
            ),

            const SizedBox(height: 10),

            Text(

              "Please ask our staff for assistance.",

              textAlign: TextAlign.center,

              style: TextStyle(

                color: Theme.of(context).colorScheme.onSurfaceVariant,

              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTableCard(CustomerTable table) {

    return Material(

      color: Colors.transparent,

      child: InkWell(

        borderRadius: BorderRadius.circular(24),

        onTap: () {

          Navigator.pop(
            context,
            table,
          );

        },

        child: Container(

          decoration: BoxDecoration(

            color: Theme.of(context).cardColor,

            borderRadius: BorderRadius.circular(24),

            border: Border.all(
              color: Colors.orange.shade100,
            ),

            boxShadow: [

              BoxShadow(

                color: Colors.orange.withOpacity(.10),

                blurRadius: 18,

                offset: const Offset(0, 8),

              ),

            ],

          ),

          child: Padding(

            padding: const EdgeInsets.all(18),

            child: Column(

              mainAxisAlignment:
              MainAxisAlignment.spaceEvenly,

              children: [

                Container(

                  width: 64,

                  height: 64,

                  decoration: BoxDecoration(

                    shape: BoxShape.circle,

                    gradient: LinearGradient(

                      colors: [

                        Colors.orange.shade400,

                        Colors.deepOrange,

                      ],

                    ),

                  ),

                  child: const Icon(

                    Icons.table_restaurant,

                    color: Colors.white,

                    size: 34,

                  ),

                ),

                Text(

                  "Table ${table.tableNumber}",

                  style: const TextStyle(

                    fontSize: 22,

                    fontWeight: FontWeight.bold,

                  ),

                ),

                Container(

                  padding: const EdgeInsets.symmetric(

                    horizontal: 10,

                    vertical: 6,

                  ),

                  decoration: BoxDecoration(

                    color: Colors.green.shade50,

                    borderRadius:
                    BorderRadius.circular(30),

                  ),

                  child: const Row(

                    mainAxisSize: MainAxisSize.min,

                    children: [

                      CircleAvatar(

                        radius: 4,

                        backgroundColor: Colors.green,

                      ),

                      SizedBox(width: 6),

                      Text(

                        "Available",

                        style: TextStyle(

                          color: Colors.green,

                          fontWeight: FontWeight.w600,

                          fontSize: 12,

                        ),

                      ),

                    ],

                  ),

                ),

              ],

            ),

          ),

        ),

      ),

    );

  }

}