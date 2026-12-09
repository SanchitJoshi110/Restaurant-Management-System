import 'package:flutter/material.dart';
import 'package:restaurant_management/customer/screens/select_table_screen.dart';
import 'package:restaurant_management/models/customer_session_storage.dart';

import '../services/customer_session_service.dart';
import '../models/customer_session.dart';
import '../models/customer_table.dart';
import 'customer_menu_screen.dart';

class CustomerLandingScreen extends StatefulWidget {

  final int restaurantId;

  const CustomerLandingScreen({

    super.key,

    required this.restaurantId,

  });

  @override
  State<CustomerLandingScreen> createState() =>
      _CustomerLandingScreenState();

}

class _CustomerLandingScreenState
    extends State<CustomerLandingScreen> {

  final TextEditingController nameController =
  TextEditingController();

  int? selectedTableId;

  int? selectedTableNumber;

  bool _isResumingSession = false;

  @override
  void initState() {

    super.initState();

    _checkExistingSession();

  }

  Future<void> _checkExistingSession() async {

    final session =
    await CustomerSessionService().getSession();

    debugPrint(
        "Restored Session : ${session?.orderId}");

    if (session == null || !mounted) {
      return;
    }

    setState(() {
      _isResumingSession = true;
    });

    await _resumeCustomerSession(session);

  }

  Future<void> _resumeCustomerSession(
      CustomerSessionStorage session,
      ) async {

    await Future.delayed(
      const Duration(milliseconds: 1200),
    );

    if (!mounted) return;

    final customerSession = CustomerSession(

      customerName: session.customerName,

      restaurantId: session.restaurantId,

      tableId: session.tableId,

      tableNumber: session.tableNumber,

    );

    setState(() {

      _isResumingSession = false;

    });

    Navigator.pushReplacement(

      context,

      MaterialPageRoute(

        builder: (_) => CustomerMenuScreen(

          session: customerSession,

          orderId: session.orderId,

        ),

      ),

    );

  }

  Future<void> continuePressed() async {

    if (nameController.text.trim().isEmpty) {

      ScaffoldMessenger.of(context).showSnackBar(

        const SnackBar(

          content: Text(

            "Please enter your name",

          ),

        ),

      );

      return;

    }

    if (selectedTableId == null) {

      ScaffoldMessenger.of(context).showSnackBar(

        const SnackBar(

          content: Text(

            "Please select a table",

          ),

        ),

      );

      return;

    }

    await CustomerSessionService().saveSession(

      CustomerSessionStorage(

        restaurantId: widget.restaurantId,

        tableId: selectedTableId!,

        tableNumber: selectedTableNumber!,

        customerName: nameController.text.trim(),

        orderId: null,

      ),

    );

    await CustomerSessionService().saveSession(

      CustomerSessionStorage(

        restaurantId: widget.restaurantId,

        tableId: selectedTableId!,

        tableNumber: selectedTableNumber!,

        customerName: nameController.text.trim(),

        orderId: null,

      ),

    );

    Navigator.pushReplacement(

      context,

      MaterialPageRoute(

        builder: (_) => CustomerMenuScreen(

          session: CustomerSession(

            customerName:

            nameController.text.trim(),

            restaurantId:

            widget.restaurantId,

            tableId:

            selectedTableId,

            tableNumber:

            selectedTableNumber,

          ),

        ),

      ),

    );

  }


  @override
  Widget build(BuildContext context) {

    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Stack(

      children: [

        Scaffold(

          backgroundColor: theme.scaffoldBackgroundColor,

          body: Container(

            decoration: BoxDecoration(

              // The warm cream gradient is part of the customer flow's
              // branding - keep it in light mode, but a light gradient on
              // a dark theme would fight the scaffold instead of blending
              // in, so just use the flat dark background there.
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

            child: Stack(

              children: [

                // Decorative circles

                Positioned(

                  top: -80,

                  right: -60,

                  child: Container(

                    width: 220,

                    height: 220,

                    decoration: BoxDecoration(

                      color: Colors.orange.withOpacity(.08),

                      shape: BoxShape.circle,
                    ),
                  ),
                ),

                Positioned(

                  left: -70,

                  bottom: 120,

                  child: Container(

                    width: 180,

                    height: 180,

                    decoration: BoxDecoration(

                      color: Colors.red.withOpacity(.05),

                      shape: BoxShape.circle,
                    ),
                  ),
                ),

                SafeArea(

                  child: SingleChildScrollView(

                    physics:
                    const BouncingScrollPhysics(),

                    padding: const EdgeInsets.fromLTRB(
                      22,
                      20,
                      22,
                      28,
                    ),

                    child: Column(

                      children: [

                        _buildHeroSection(),

                        const SizedBox(height: 28),

                        _buildCustomerCard(),

                        const SizedBox(height: 30),

                        _buildContinueButton(),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),

        if (_isResumingSession)

          Container(

            color: theme.scaffoldBackgroundColor.withOpacity(.82),

            child: Center(

              child: Container(

                width: 270,

                padding: const EdgeInsets.all(28),

                decoration: BoxDecoration(

                  color: theme.cardColor,

                  borderRadius:
                  BorderRadius.circular(24),

                  boxShadow: [

                    BoxShadow(

                      color: Colors.black.withOpacity(.08),

                      blurRadius: 25,

                      offset: const Offset(0, 8),
                    )
                  ],
                ),

                child: const Column(

                  mainAxisSize: MainAxisSize.min,

                  children: [

                    SizedBox(

                      width: 42,

                      height: 42,

                      child: CircularProgressIndicator(
                        strokeWidth: 3,
                      ),
                    ),

                    SizedBox(height: 24),

                    Text(

                      "Restoring your session...",

                      style: TextStyle(

                        fontSize: 18,

                        fontWeight: FontWeight.bold,
                      ),
                    ),

                    SizedBox(height: 10),

                    Text(

                      "Please wait while we reconnect you to your previous order.",

                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              ),
            ),
          ),
      ],
    );
  }

  Widget _buildHeroSection() {

    return Column(

      children: [

        // 🍽 Restaurant Logo Circle

        Container(

          width: 110,

          height: 110,

          decoration: BoxDecoration(

            shape: BoxShape.circle,

            gradient: const LinearGradient(

              colors: [

                Color(0xFFFFA726),

                Color(0xFFF57C00),

              ],

              begin: Alignment.topLeft,

              end: Alignment.bottomRight,
            ),

            boxShadow: [

              BoxShadow(

                color: Colors.orange.withOpacity(.35),

                blurRadius: 28,

                offset: const Offset(0, 12),

              ),

            ],

          ),

          child: const Icon(

            Icons.restaurant_menu,

            color: Colors.white,

            size: 56,

          ),

        ),

        const SizedBox(height: 30),

        // 👋 Welcome

        const Text(

          "Welcome!",

          style: TextStyle(

            fontSize: 34,

            fontWeight: FontWeight.w800,

            letterSpacing: -.5,

          ),

        ),

        const SizedBox(height: 10),

        Container(

          constraints: const BoxConstraints(
            maxWidth: 330,
          ),

          child: Text(

            "Order your favourite dishes directly from your table in just a few taps.",

            textAlign: TextAlign.center,

            style: TextStyle(

              fontSize: 16,

              color: Theme.of(context).colorScheme.onSurfaceVariant,

              height: 1.5,

            ),

          ),

        ),

        const SizedBox(height: 28),

        // ⭐ Features

        Wrap(

          spacing: 12,

          runSpacing: 12,

          alignment: WrapAlignment.center,

          children: [

            _buildFeatureChip(
              Icons.flash_on,
              "Fast Ordering",
            ),

            _buildFeatureChip(
              Icons.table_restaurant,
              "Table Service",
            ),

            _buildFeatureChip(
              Icons.payments_outlined,
              "Easy Billing",
            ),

          ],

        ),
      ],
    );
  }

  Widget _buildFeatureChip(
      IconData icon,
      String text,
      ) {

    return Container(

      padding: const EdgeInsets.symmetric(

        horizontal: 14,

        vertical: 10,

      ),

      decoration: BoxDecoration(

        color: Theme.of(context).cardColor,

        borderRadius: BorderRadius.circular(30),

        boxShadow: [

          BoxShadow(

            color: Colors.black.withOpacity(.05),

            blurRadius: 10,

            offset: const Offset(0, 4),

          ),

        ],

      ),

      child: Row(

        mainAxisSize: MainAxisSize.min,

        children: [

          Icon(

            icon,

            size: 18,

            color: Colors.deepOrange,

          ),

          const SizedBox(width: 8),

          Text(

            text,

            style: const TextStyle(

              fontWeight: FontWeight.w600,

            ),

          ),

        ],

      ),

    );

  }

  Widget _buildCustomerCard() {

    return Container(

      padding: const EdgeInsets.all(22),

      decoration: BoxDecoration(

        color: Theme.of(context).cardColor,

        borderRadius: BorderRadius.circular(28),

        boxShadow: [

          BoxShadow(

            color: Colors.black.withOpacity(.08),

            blurRadius: 30,

            offset: const Offset(0, 15),

          ),

        ],

      ),

      child: Column(

        crossAxisAlignment: CrossAxisAlignment.start,

        children: [

          Row(

            children: [

              Container(

                width: 46,

                height: 46,

                decoration: BoxDecoration(

                  color: Colors.orange.shade100,

                  borderRadius: BorderRadius.circular(14),

                ),

                child: Icon(

                  Icons.person_outline,

                  color: Colors.orange.shade800,

                ),

              ),

              const SizedBox(width: 14),

              Expanded(

                child: Column(

                  crossAxisAlignment: CrossAxisAlignment.start,

                  children: [

                    const Text(

                      "Customer Details",

                      style: TextStyle(

                        fontSize: 20,

                        fontWeight: FontWeight.bold,

                      ),

                    ),

                    const SizedBox(height: 3),

                    Text(

                      "Enter your name and select your table",

                      style: TextStyle(

                        color: Theme.of(context).colorScheme.onSurfaceVariant,

                      ),

                    ),

                  ],

                ),

              ),

            ],

          ),

          const SizedBox(height: 28),

          _buildPremiumNameField(),

          const SizedBox(height: 24),

          _buildPremiumTableCard(),

        ],

      ),

    );

  }

  Widget _buildPremiumNameField() {

    final isDark = Theme.of(context).brightness == Brightness.dark;

    return TextField(

      controller: nameController,

      textCapitalization: TextCapitalization.words,

      onChanged: (_) {
        setState(() {});
      },

      decoration: InputDecoration(

        hintText: "Your Name",

        labelText: "What should we call you?",

        prefixIcon: const Icon(

          Icons.person_outline,

        ),

        filled: true,

        fillColor: isDark
            ? Colors.white.withOpacity(0.05)
            : Colors.grey.shade50,

        border: OutlineInputBorder(

          borderRadius: BorderRadius.circular(18),

          borderSide: BorderSide.none,

        ),

        enabledBorder: OutlineInputBorder(

          borderRadius: BorderRadius.circular(18),

          borderSide: BorderSide(

            color: Theme.of(context).dividerColor,

          ),

        ),

        focusedBorder: OutlineInputBorder(

          borderRadius: BorderRadius.circular(18),

          borderSide: const BorderSide(

            color: Colors.deepOrange,

            width: 2,

          ),

        ),

      ),

    );

  }

  Widget _buildPremiumTableCard() {

    final selected = selectedTableNumber != null;

    return Material(

      color: Colors.transparent,

      child: InkWell(

        borderRadius: BorderRadius.circular(22),

        onTap: () async {

          final CustomerTable? table =

          await Navigator.push(

            context,

            MaterialPageRoute(

              builder: (_) =>

                  SelectTableScreen(

                    restaurantId: widget.restaurantId,

                  ),
            ),
          );

          if (table != null) {

            if (!mounted) return;

            setState(() {

              selectedTableId = table.tableId;

              selectedTableNumber = table.tableNumber;

            });

          }

        },

        child: AnimatedContainer(

          duration: const Duration(
            milliseconds: 300,
          ),

          padding: const EdgeInsets.all(20),

          decoration: BoxDecoration(

            gradient: selected

                ? const LinearGradient(

              colors: [

                Color(0xFF43A047),

                Color(0xFF2E7D32),

              ],
            )

                : LinearGradient(

              colors: [

                Colors.orange.shade50,

                Colors.orange.shade100,

              ],
            ),

            borderRadius:
            BorderRadius.circular(22),

            boxShadow: [

              BoxShadow(

                color: selected

                    ? Colors.green.withOpacity(.28)

                    : Colors.orange.withOpacity(.18),

                blurRadius: 20,

                offset: const Offset(0, 8),

              ),

            ],

          ),

          child: Row(

            children: [

              AnimatedContainer(

                duration: const Duration(
                  milliseconds: 300,
                ),

                width: 62,

                height: 62,

                decoration: BoxDecoration(

                  color: Colors.white,

                  borderRadius:
                  BorderRadius.circular(18),

                ),

                child: Icon(

                  selected

                      ? Icons.check_circle

                      : Icons.table_restaurant,

                  size: 34,

                  color: selected

                      ? Colors.green

                      : Colors.deepOrange,

                ),

              ),

              const SizedBox(width: 18),

              Expanded(

                child: Column(

                  crossAxisAlignment:
                  CrossAxisAlignment.start,

                  children: [

                    Text(

                      selected

                          ? "Table ${selectedTableNumber}"

                          : "Select Your Table",

                      style: TextStyle(

                        fontSize: 20,

                        fontWeight: FontWeight.bold,

                        color: selected

                            ? Colors.white

                            : Colors.black87,

                      ),

                    ),

                    const SizedBox(height: 6),

                    Text(

                      selected

                          ? "Ready to place your order"

                          : "Tap here to choose your table",

                      style: TextStyle(

                        color: selected

                            ? Colors.white70

                            : Colors.black54,

                      ),

                    ),

                  ],

                ),

              ),

              AnimatedRotation(

                turns: selected ? .25 : 0,

                duration: const Duration(
                  milliseconds: 300,
                ),

                child: Icon(

                  Icons.arrow_forward_ios,

                  color: selected

                      ? Colors.white

                      : Colors.black54,

                ),

              ),

            ],

          ),

        ),

      ),

    );

  }


  Widget _buildContinueButton() {

    final bool ready =

        nameController.text.trim().isNotEmpty &&

            selectedTableId != null;

    return Column(

      children: [

        if (!ready)

          Padding(

            padding: const EdgeInsets.only(
              bottom: 14,
            ),

            child: Row(

              mainAxisAlignment: MainAxisAlignment.center,

              children: [

                Icon(
                  Icons.info_outline,
                  size: 18,
                  color: Colors.orange.shade700,
                ),

                const SizedBox(width: 8),

                Text(

                  "Enter your name and choose a table",

                  style: TextStyle(

                    color: Colors.orange.shade700,

                    fontWeight: FontWeight.w500,

                  ),

                ),
              ],
            ),
          ),

        SizedBox(

          width: double.infinity,

          height: 60,

          child: DecoratedBox(

            decoration: BoxDecoration(

              gradient: LinearGradient(

                colors: ready

                    ? const [

                  Color(0xFFFF9800),

                  Color(0xFFE65100),

                ]

                    : [

                  Colors.grey.shade400,

                  Colors.grey.shade500,

                ],

              ),

              borderRadius: BorderRadius.circular(20),

              boxShadow: ready

                  ? [

                BoxShadow(

                  color: Colors.orange.withOpacity(.35),

                  blurRadius: 22,

                  offset: const Offset(0, 10),

                ),

              ]

                  : [],

            ),

            child: ElevatedButton(

              onPressed: ready

                  ? continuePressed

                  : null,

              style: ElevatedButton.styleFrom(

                backgroundColor: Colors.transparent,

                shadowColor: Colors.transparent,

                disabledBackgroundColor: Colors.transparent,

                shape: RoundedRectangleBorder(

                  borderRadius: BorderRadius.circular(20),

                ),

              ),

              child: const Row(

                mainAxisAlignment: MainAxisAlignment.center,

                children: [

                  Icon(

                    Icons.restaurant_menu,

                    color: Colors.white,

                  ),

                  SizedBox(width: 12),

                  Text(

                    "Start Ordering",

                    style: TextStyle(

                      fontSize: 18,

                      fontWeight: FontWeight.bold,

                      color: Colors.white,

                    ),

                  ),

                  SizedBox(width: 12),

                  Icon(

                    Icons.arrow_forward_rounded,

                    color: Colors.white,

                  ),

                ],

              ),

            ),

          ),

        ),

        const SizedBox(height: 16),

        Text(

          "Your order will be sent directly to our kitchen.",

          textAlign: TextAlign.center,

          style: TextStyle(

            color: Theme.of(context).colorScheme.onSurfaceVariant,

            fontSize: 13,

          ),

        ),

      ],

    );

  }

}