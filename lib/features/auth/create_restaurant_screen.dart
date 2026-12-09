import 'package:flutter/material.dart';

import '../../common_app_bar.dart';
import '../../services/restaurant_service.dart';
import '../../utils/gstin_validator.dart';
import '../../widgets/dialogs/common_status_dialog.dart';

/// Self-service onboarding form for provisioning a brand new restaurant.
/// Reachable from the login screen before any login/session exists for it.
///
/// The same form doubles as the logged-in Admin's "Manage Restaurant"
/// screen (via [isEditMode]) - it prefills from the restaurant's existing
/// profile and submits an update instead of a creation, so an Admin can
/// fill in details (like a mobile number) that were skipped at onboarding.
class CreateRestaurantScreen extends StatefulWidget {
  final bool isEditMode;

  // Operator secret entered at the onboarding gate; sent to the server so it
  // can authorize creating a restaurant (fix M4 / RMS-016). Not used in edit
  // mode (which updates an existing restaurant via the authenticated Admin).
  final String onboardingSecret;

  const CreateRestaurantScreen({
    super.key,
    this.isEditMode = false,
    this.onboardingSecret = "",
  });

  @override
  State<CreateRestaurantScreen> createState() =>
      _CreateRestaurantScreenState();
}

class _CreateRestaurantScreenState extends State<CreateRestaurantScreen> {
  final _formKey = GlobalKey<FormState>();
  final RestaurantService _restaurantService = RestaurantService();

  final nameController = TextEditingController();
  final codeController = TextEditingController();

  final mobile1Controller = TextEditingController();
  final mobile2Controller = TextEditingController();
  final phoneController = TextEditingController();
  final emailController = TextEditingController();
  final websiteController = TextEditingController();

  final address1Controller = TextEditingController();
  final address2Controller = TextEditingController();
  final cityController = TextEditingController();
  final countryController = TextEditingController();
  final pincodeController = TextEditingController();

  final gstNoController = TextEditingController();
  final panNoController = TextEditingController();
  final fssaiNoController = TextEditingController();

  // UPI ID (VPA) this restaurant receives payment at - used to build the
  // static UPI deep-link QR shown to customers at billing time (see
  // lib/widgets/dialogs/upi_payment_dialog.dart). Only ever set/edited
  // here, not at onboarding - a brand-new restaurant can add it later.
  final upiIdController = TextEditingController();

  final adminUsernameController = TextEditingController();
  final adminPasswordController = TextEditingController();
  bool _obscureAdminPassword = true;

  static const Color _basicColor = Color(0xFF4F6EF7);
  static const Color _adminColor = Color(0xFF8B5CF6);
  static const Color _contactColor = Color(0xFF10B981);
  static const Color _addressColor = Color(0xFFF59E0B);
  static const Color _legalColor = Color(0xFFEF4444);
  static const Color _paymentColor = Color(0xFF14B8A6);

  final List<String> dealerTypes = [
    "Regular dealer",
    "Composition dealer",
    "Unregistered dealer",
  ];

  String? selectedDealerType;

  final templateController = TextEditingController();

  List<Map<String, dynamic>> gstStateRecords = [];
  String? selectedState;
  bool isLoadingStates = true;

  int? get _selectedGstStateId {
    if (selectedState == null) return null;

    for (final record in gstStateRecords) {
      if (record["GSTSTATE"].toString() == selectedState) {
        return int.tryParse(record["GSTSTATEID"].toString());
      }
    }

    return null;
  }

  bool isLoading = false;

  bool isLoadingExisting = false;
  bool existingLoadFailed = false;

  @override
  void initState() {
    super.initState();
    _loadGstStates();

    if (widget.isEditMode) {
      _loadExistingRestaurant();
    }
  }

  Future<void> _loadExistingRestaurant() async {
    setState(() {
      isLoadingExisting = true;
      existingLoadFailed = false;
    });

    try {
      final response = await _restaurantService.getRestaurantDetails();

      if (!mounted) return;

      if (response["status"] != true) {
        setState(() {
          isLoadingExisting = false;
          existingLoadFailed = true;
        });
        return;
      }

      final r = Map<String, dynamic>.from(response["data"]);

      String text(String key) => (r[key] ?? "").toString();
      String? textOrNull(String key) => text(key).isEmpty ? null : text(key);

      setState(() {
        nameController.text = text("restaurantName");
        codeController.text = text("restaurantCode");
        templateController.text = text("reportTemplate");
        mobile1Controller.text = text("mobile1");
        mobile2Controller.text = text("mobile2");
        phoneController.text = text("phone");
        emailController.text = text("email");
        websiteController.text = text("website");
        address1Controller.text = text("address1");
        address2Controller.text = text("address2");
        cityController.text = text("city");
        countryController.text = text("country");
        pincodeController.text = text("pincode");
        gstNoController.text = text("GstNo");
        panNoController.text = text("PanNo");
        fssaiNoController.text = text("FSSAINo");
        upiIdController.text = text("upiId");
        selectedDealerType = textOrNull("DealerType");
        selectedState = textOrNull("state");
        isLoadingExisting = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        isLoadingExisting = false;
        existingLoadFailed = true;
      });
    }
  }

  bool statesLoadFailed = false;

  Future<void> _loadGstStates() async {
    setState(() {
      isLoadingStates = true;
      statesLoadFailed = false;
    });

    try {
      final states = await _restaurantService.getGstStates();

      if (!mounted) return;

      setState(() {
        gstStateRecords = states
            .where((s) => s["GSTSTATE"].toString().trim().isNotEmpty)
            .toList();
        isLoadingStates = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        isLoadingStates = false;
        statesLoadFailed = true;
      });
    }
  }

  @override
  void dispose() {
    nameController.dispose();
    codeController.dispose();
    adminUsernameController.dispose();
    adminPasswordController.dispose();
    templateController.dispose();
    mobile1Controller.dispose();
    mobile2Controller.dispose();
    phoneController.dispose();
    emailController.dispose();
    websiteController.dispose();
    address1Controller.dispose();
    address2Controller.dispose();
    cityController.dispose();
    countryController.dispose();
    pincodeController.dispose();
    gstNoController.dispose();
    panNoController.dispose();
    fssaiNoController.dispose();
    upiIdController.dispose();

    super.dispose();
  }

  bool get _requiresGst =>
      selectedDealerType == "Regular dealer" ||
      selectedDealerType == "Composition dealer";

  String? _requiredValidator(String? value) {
    if (value == null || value.trim().isEmpty) {
      return "Required";
    }

    return null;
  }

  String? _passwordValidator(String? value) {
    if (value == null || value.isEmpty) {
      return "Required";
    }

    if (value.length < 4) {
      return "At least 4 characters";
    }

    return null;
  }

  String? _gstinValidator(String? value) {
    final gstin = value?.trim() ?? "";

    if (gstin.isEmpty) {
      return _requiresGst ? "Required" : null;
    }

    if (selectedState == null) {
      return "Select a State first";
    }

    final errorMask = checkGstin(gstin, gstStateId: _selectedGstStateId);

    if (errorMask == GstinError.noError) return null;

    return gstinErrorMessages(errorMask).join(", ");
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    setState(() {
      isLoading = true;
    });

    try {
      final reportTemplate = templateController.text.trim().isEmpty
          ? null
          : templateController.text.trim();
      final mobile1 = mobile1Controller.text.trim().isEmpty
          ? null
          : mobile1Controller.text.trim();
      final mobile2 = mobile2Controller.text.trim().isEmpty
          ? null
          : mobile2Controller.text.trim();
      final phone = phoneController.text.trim().isEmpty
          ? null
          : phoneController.text.trim();
      final email = emailController.text.trim().isEmpty
          ? null
          : emailController.text.trim();
      final website = websiteController.text.trim().isEmpty
          ? null
          : websiteController.text.trim();
      final address1 = address1Controller.text.trim().isEmpty
          ? null
          : address1Controller.text.trim();
      final address2 = address2Controller.text.trim().isEmpty
          ? null
          : address2Controller.text.trim();
      final city = cityController.text.trim().isEmpty
          ? null
          : cityController.text.trim();
      final country = countryController.text.trim().isEmpty
          ? null
          : countryController.text.trim();
      final pincode = pincodeController.text.trim().isEmpty
          ? null
          : pincodeController.text.trim();
      final gstNo = gstNoController.text.trim().isEmpty
          ? null
          : gstNoController.text.trim();
      final panNo = panNoController.text.trim().isEmpty
          ? null
          : panNoController.text.trim();
      final fssaiNo = fssaiNoController.text.trim().isEmpty
          ? null
          : fssaiNoController.text.trim();
      final upiId = upiIdController.text.trim().isEmpty
          ? null
          : upiIdController.text.trim();

      final response = widget.isEditMode
          ? await _restaurantService.updateRestaurant(
              restaurantName: nameController.text.trim(),
              dealerType: selectedDealerType!,
              reportTemplate: reportTemplate,
              mobile1: mobile1,
              mobile2: mobile2,
              phone: phone,
              email: email,
              website: website,
              address1: address1,
              address2: address2,
              city: city,
              state: selectedState!,
              country: country,
              pincode: pincode,
              upiId: upiId,
              gstNo: gstNo,
              panNo: panNo,
              fssaiNo: fssaiNo,
            )
          : await _restaurantService.createRestaurant(
              restaurantName: nameController.text.trim(),
              restaurantCode: codeController.text.trim(),
              dealerType: selectedDealerType!,
              adminUsername: adminUsernameController.text.trim(),
              adminPassword: adminPasswordController.text,
              onboardingSecret: widget.onboardingSecret,
              reportTemplate: reportTemplate,
              mobile1: mobile1,
              mobile2: mobile2,
              phone: phone,
              email: email,
              website: website,
              address1: address1,
              address2: address2,
              city: city,
              state: selectedState!,
              country: country,
              pincode: pincode,
              gstNo: gstNo,
              panNo: panNo,
              fssaiNo: fssaiNo,
            );

      if (!mounted) return;

      if (response["status"] == true) {
        final ok = await CommonStatusDialog.show(
          context: context,
          type: DialogType.success,
          title: widget.isEditMode ? "Restaurant Updated" : "Restaurant Created",
          message: widget.isEditMode
              ? "\"${response["data"]["restaurantName"]}\" details have been "
                  "updated successfully."
              : "\"${response["data"]["restaurantName"]}\" has been created "
                  "with code ${response["data"]["restaurantCode"]}. You can now "
                  "log in as Admin using the username you just created.",
          buttonText: widget.isEditMode ? "Done" : "Back to Login",
        );

        // When opened via Navigator.push (onboarding, before login), pop
        // back to the login screen as before. When embedded directly as an
        // Admin dashboard pane ("Manage Restaurant"), there is no route to
        // pop - popping anyway closes the dashboard itself, leaving a blank
        // screen. Just stay in place so the Admin can keep editing.
        if (ok == true && mounted && Navigator.canPop(context)) {
          Navigator.pop(context);
        }
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(response["message"])),
        );
      }
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.toString())),
      );
    }

    if (mounted) {
      setState(() {
        isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    final width = MediaQuery.sizeOf(context).width;
    final isDesktop = width >= 900;

    return Scaffold(
      backgroundColor: isDark
          ? theme.scaffoldBackgroundColor
          : const Color(0xFFF4F5FA),
      appBar: CommonAppBar(
        title: widget.isEditMode
            ? "Manage Restaurant"
            : "New Restaurant Onboarding",
      ),
      body: SafeArea(
        child: widget.isEditMode && isLoadingExisting
            ? const Center(child: CircularProgressIndicator())
            : widget.isEditMode && existingLoadFailed
            ? Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      "Failed to load restaurant details.",
                      style: theme.textTheme.bodyMedium,
                    ),
                    const SizedBox(height: 12),
                    ElevatedButton(
                      onPressed: _loadExistingRestaurant,
                      child: const Text("Retry"),
                    ),
                  ],
                ),
              )
            : Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: ConstrainedBox(
              constraints: BoxConstraints(
                maxWidth: isDesktop ? 940 : 600,
              ),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      widget.isEditMode
                          ? "Manage Restaurant"
                          : "New Restaurant Onboarding",
                      style: theme.textTheme.headlineSmall?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      widget.isEditMode
                          ? "Update your restaurant's profile details. "
                              "Fields marked with an asterisk (*) are "
                              "required."
                          : "Complete this form to provision a new restaurant "
                              "instance. Fields marked with an asterisk (*) are "
                              "required for initial setup.",
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                        height: 1.5,
                      ),
                    ),

                    const SizedBox(height: 24),

                    _buildSection(
                      icon: Icons.storefront_outlined,
                      title: "Basic Information",
                      color: _basicColor,
                      isDesktop: isDesktop,
                      fields: [
                        _buildField(
                          controller: nameController,
                          label: "Restaurant Name *",
                          hint: "e.g. The Rustic Spoon",
                          color: _basicColor,
                          validator: _requiredValidator,
                        ),
                        _buildField(
                          controller: codeController,
                          label: widget.isEditMode
                              ? "Restaurant Code"
                              : "Restaurant Code *",
                          hint: widget.isEditMode
                              ? "Cannot be changed"
                              : "e.g. TRS001",
                          color: _basicColor,
                          enabled: !widget.isEditMode,
                          validator: _requiredValidator,
                        ),
                        _buildDropdownField<String>(
                          label: "Dealer Type *",
                          color: _basicColor,
                          value: selectedDealerType,
                          hint: "Select type",
                          items: dealerTypes
                              .map((d) => DropdownMenuItem(
                                    value: d,
                                    child: Text(d),
                                  ))
                              .toList(),
                          onChanged: (value) {
                            setState(() {
                              selectedDealerType = value;
                            });
                          },
                          validator: _requiredValidator,
                        ),
                        _buildField(
                          controller: templateController,
                          label: "Bill Template",
                          hint: "e.g. Restaurant_1Bill (case-sensitive)",
                          color: _basicColor,
                        ),
                      ],
                    ),

                    const SizedBox(height: 20),

                    if (!widget.isEditMode) ...[
                      _buildSection(
                        icon: Icons.admin_panel_settings_outlined,
                        title: "Admin Account",
                        color: _adminColor,
                        isDesktop: isDesktop,
                        fields: [
                          _buildField(
                            controller: adminUsernameController,
                            label: "Admin Username *",
                            hint: "e.g. admin",
                            color: _adminColor,
                            icon: Icons.person_outline,
                            validator: _requiredValidator,
                          ),
                          _buildField(
                            controller: adminPasswordController,
                            label: "Admin Password *",
                            hint: "At least 4 characters",
                            color: _adminColor,
                            icon: Icons.lock_outline,
                            obscureText: _obscureAdminPassword,
                            validator: _passwordValidator,
                            suffixIcon: IconButton(
                              icon: Icon(
                                _obscureAdminPassword
                                    ? Icons.visibility_outlined
                                    : Icons.visibility_off_outlined,
                                size: 18,
                              ),
                              onPressed: () {
                                setState(() {
                                  _obscureAdminPassword =
                                      !_obscureAdminPassword;
                                });
                              },
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 20),
                    ],

                    _buildSection(
                      icon: Icons.contact_phone_outlined,
                      title: "Contact Details",
                      color: _contactColor,
                      isDesktop: isDesktop,
                      fields: [
                        _buildField(
                          controller: mobile1Controller,
                          label: "Primary Mobile",
                          hint: "10-digit mobile number",
                          color: _contactColor,
                          icon: Icons.phone_iphone_outlined,
                          keyboardType: TextInputType.phone,
                        ),
                        _buildField(
                          controller: mobile2Controller,
                          label: "Secondary Mobile",
                          hint: "Optional",
                          color: _contactColor,
                          icon: Icons.phone_iphone_outlined,
                          keyboardType: TextInputType.phone,
                        ),
                        _buildField(
                          controller: phoneController,
                          label: "Landline Phone",
                          hint: "Optional",
                          color: _contactColor,
                          icon: Icons.call_outlined,
                          keyboardType: TextInputType.phone,
                        ),
                        _buildField(
                          controller: emailController,
                          label: "Official Email",
                          hint: "name@restaurant.com",
                          color: _contactColor,
                          icon: Icons.mail_outline,
                          keyboardType: TextInputType.emailAddress,
                        ),
                        _buildField(
                          controller: websiteController,
                          label: "Website",
                          hint: "www.restaurant.com",
                          color: _contactColor,
                          icon: Icons.language_outlined,
                          keyboardType: TextInputType.url,
                        ),
                      ],
                    ),

                    const SizedBox(height: 20),

                    // Only editable once the restaurant already exists -
                    // create_restaurant.php doesn't accept this field, it's
                    // meant to be added afterwards via Manage Restaurant.
                    if (widget.isEditMode) ...[
                      _buildSection(
                        icon: Icons.qr_code_2_outlined,
                        title: "Payment Settings",
                        color: _paymentColor,
                        isDesktop: isDesktop,
                        fields: [
                          _buildField(
                            controller: upiIdController,
                            label: "UPI ID",
                            hint: "e.g. restaurantname@okaxis",
                            color: _paymentColor,
                            icon: Icons.account_balance_outlined,
                            fullWidth: true,
                          ),
                        ],
                      ),
                      const SizedBox(height: 20),
                    ],

                    _buildSection(
                      icon: Icons.location_on_outlined,
                      title: "Address",
                      color: _addressColor,
                      isDesktop: isDesktop,
                      fields: [
                        _buildField(
                          controller: address1Controller,
                          label: "Address Line 1",
                          hint: "Street, building, area",
                          color: _addressColor,
                          fullWidth: true,
                        ),
                        _buildField(
                          controller: address2Controller,
                          label: "Address Line 2",
                          hint: "Optional",
                          color: _addressColor,
                          fullWidth: true,
                        ),
                        _buildField(
                          controller: cityController,
                          label: "City",
                          color: _addressColor,
                        ),
                        isLoadingStates
                            ? _buildLoadingStatePlaceholder(_addressColor)
                            : statesLoadFailed
                            ? _buildStatesLoadRetry(_addressColor)
                            : _buildDropdownField<String>(
                                label: "State *",
                                color: _addressColor,
                                // Guard against a stale/mismatched value from
                                // the restaurant record not matching any
                                // currently-seeded GST state - passing an
                                // unmatched value would crash the dropdown.
                                value: gstStateRecords.any(
                                  (s) => s["GSTSTATE"].toString() == selectedState,
                                )
                                    ? selectedState
                                    : null,
                                hint: "Select state",
                                items: gstStateRecords
                                    .map((s) => DropdownMenuItem(
                                          value: s["GSTSTATE"].toString(),
                                          child: Text(s["GSTSTATE"].toString()),
                                        ))
                                    .toList(),
                                onChanged: (value) {
                                  setState(() {
                                    selectedState = value;
                                  });
                                },
                                validator: _requiredValidator,
                              ),
                        _buildField(
                          controller: countryController,
                          label: "Country",
                          color: _addressColor,
                        ),
                        _buildField(
                          controller: pincodeController,
                          label: "Pincode",
                          color: _addressColor,
                          keyboardType: TextInputType.number,
                        ),
                      ],
                    ),

                    const SizedBox(height: 20),

                    _buildSection(
                      icon: Icons.gavel_outlined,
                      title: "Legal & Tax Configuration",
                      color: _legalColor,
                      isDesktop: isDesktop,
                      fields: [
                        _buildField(
                          controller: gstNoController,
                          label: _requiresGst ? "GST No. *" : "GST No.",
                          hint: _requiresGst
                              ? "Required for this dealer type"
                              : "Optional",
                          color: _legalColor,
                          validator: _gstinValidator,
                        ),
                        _buildField(
                          controller: panNoController,
                          label: "PAN No.",
                          hint: "Optional",
                          color: _legalColor,
                        ),
                        _buildField(
                          controller: fssaiNoController,
                          label: "FSSAI No.",
                          hint: "Optional",
                          color: _legalColor,
                        ),
                      ],
                    ),

                    const SizedBox(height: 28),

                    Row(
                      children: [
                        if (isDesktop)
                          TextButton(
                            onPressed: isLoading
                                ? null
                                : () => Navigator.pop(context),
                            child: const Text("Cancel"),
                          ),
                        const Spacer(),
                        _buildGradientButton(theme),
                      ],
                    ),

                    if (!isDesktop) ...[
                      const SizedBox(height: 12),
                      Center(
                        child: TextButton(
                          onPressed: isLoading
                              ? null
                              : () => Navigator.pop(context),
                          child: const Text("Cancel"),
                        ),
                      ),
                    ],

                    const SizedBox(height: 20),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildGradientButton(ThemeData theme) {
    return Container(
      height: 52,
      constraints: const BoxConstraints(minWidth: 220),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(30),
        gradient: LinearGradient(
          colors: [
            theme.colorScheme.primary,
            theme.colorScheme.primary.withOpacity(.7),
          ],
        ),
        boxShadow: [
          BoxShadow(
            color: theme.colorScheme.primary.withOpacity(.35),
            blurRadius: 18,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(30),
          onTap: isLoading ? null : _submit,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 26),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                isLoading
                    ? const SizedBox(
                        height: 18,
                        width: 18,
                        child: CircularProgressIndicator(
                          strokeWidth: 2.5,
                          color: Colors.white,
                        ),
                      )
                    : Icon(
                        widget.isEditMode
                            ? Icons.save_outlined
                            : Icons.add_business_outlined,
                        color: Colors.white,
                        size: 20,
                      ),
                const SizedBox(width: 10),
                Text(
                  isLoading
                      ? (widget.isEditMode ? "Saving..." : "Creating Restaurant...")
                      : (widget.isEditMode ? "Save Changes" : "Create Restaurant"),
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w700,
                    fontSize: 15,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildSection({
    required IconData icon,
    required String title,
    required Color color,
    required bool isDesktop,
    required List<Widget> fields,
  }) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: theme.cardColor,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(isDark ? .30 : .06),
            blurRadius: 22,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(9),
                decoration: BoxDecoration(
                  color: color.withOpacity(.12),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  icon,
                  color: color,
                  size: 20,
                ),
              ),
              const SizedBox(width: 12),
              Text(
                title,
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          LayoutBuilder(
            builder: (context, constraints) {
              const spacing = 16.0;
              const columns = 3;

              final fieldWidth = isDesktop
                  ? (constraints.maxWidth - spacing * (columns - 1)) /
                      columns
                  : constraints.maxWidth;

              return Wrap(
                spacing: spacing,
                runSpacing: spacing,
                children: fields
                    .map(
                      (field) => SizedBox(
                        width: field is _FullWidthMarker
                            ? constraints.maxWidth
                            : fieldWidth,
                        child: field,
                      ),
                    )
                    .toList(),
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _buildField({
    required TextEditingController controller,
    required String label,
    required Color color,
    String? hint,
    IconData? icon,
    TextInputType? keyboardType,
    String? Function(String?)? validator,
    bool fullWidth = false,
    bool obscureText = false,
    bool enabled = true,
    Widget? suffixIcon,
  }) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    final field = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label.toUpperCase(),
          style: theme.textTheme.labelSmall?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
            fontWeight: FontWeight.w700,
            letterSpacing: .4,
          ),
        ),
        const SizedBox(height: 6),
        TextFormField(
          controller: controller,
          keyboardType: keyboardType,
          validator: validator,
          obscureText: obscureText,
          enabled: enabled,
          style: theme.textTheme.bodyMedium,
          decoration: InputDecoration(
            hintText: hint,
            prefixIcon: icon == null
                ? null
                : Icon(icon, size: 18, color: color),
            suffixIcon: suffixIcon,
            filled: true,
            fillColor: isDark
                ? color.withOpacity(.08)
                : color.withOpacity(.06),
            isDense: true,
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 14,
              vertical: 14,
            ),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide.none,
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide.none,
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(color: color, width: 1.6),
            ),
            errorBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(color: theme.colorScheme.error),
            ),
          ),
        ),
      ],
    );

    return fullWidth ? _FullWidthMarker(child: field) : field;
  }

  Widget _buildLoadingStatePlaceholder(Color color) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          "STATE *",
          style: theme.textTheme.labelSmall?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
            fontWeight: FontWeight.w700,
            letterSpacing: .4,
          ),
        ),
        const SizedBox(height: 6),
        Container(
          height: 48,
          padding: const EdgeInsets.symmetric(horizontal: 14),
          decoration: BoxDecoration(
            color: isDark ? color.withOpacity(.08) : color.withOpacity(.06),
            borderRadius: BorderRadius.circular(12),
          ),
          alignment: Alignment.centerLeft,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              SizedBox(
                height: 14,
                width: 14,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  color: color,
                ),
              ),
              const SizedBox(width: 10),
              Text(
                "Loading states...",
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildStatesLoadRetry(Color color) {
    final theme = Theme.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          "STATE *",
          style: theme.textTheme.labelSmall?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
            fontWeight: FontWeight.w700,
            letterSpacing: .4,
          ),
        ),
        const SizedBox(height: 6),
        InkWell(
          borderRadius: BorderRadius.circular(12),
          onTap: _loadGstStates,
          child: Container(
            height: 48,
            padding: const EdgeInsets.symmetric(horizontal: 14),
            decoration: BoxDecoration(
              color: theme.colorScheme.error.withOpacity(.08),
              borderRadius: BorderRadius.circular(12),
            ),
            alignment: Alignment.centerLeft,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.refresh, size: 16, color: theme.colorScheme.error),
                const SizedBox(width: 8),
                Text(
                  "Failed to load states. Tap to retry.",
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: theme.colorScheme.error,
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildDropdownField<T>({
    required String label,
    required Color color,
    required T? value,
    required List<DropdownMenuItem<T>> items,
    required void Function(T?) onChanged,
    String? hint,
    String? Function(T?)? validator,
  }) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label.toUpperCase(),
          style: theme.textTheme.labelSmall?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
            fontWeight: FontWeight.w700,
            letterSpacing: .4,
          ),
        ),
        const SizedBox(height: 6),
        DropdownButtonFormField<T>(
          initialValue: value,
          isExpanded: true,
          borderRadius: BorderRadius.circular(12),
          decoration: InputDecoration(
            hintText: hint,
            filled: true,
            fillColor: isDark
                ? color.withOpacity(.08)
                : color.withOpacity(.06),
            isDense: true,
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 14,
              vertical: 14,
            ),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide.none,
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide.none,
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(color: color, width: 1.6),
            ),
          ),
          items: items,
          onChanged: onChanged,
          validator: validator,
        ),
      ],
    );
  }
}

/// Marker wrapper so [_buildSection]'s [Wrap] can size a field to the full
/// row width (e.g. Address Line 1/2) instead of the shared column width.
class _FullWidthMarker extends StatelessWidget {
  final Widget child;

  const _FullWidthMarker({required this.child});

  @override
  Widget build(BuildContext context) => child;
}
