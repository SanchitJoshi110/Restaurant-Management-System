import 'package:flutter/material.dart';

import '../../common_app_bar.dart';
import '../../core/session/user_session.dart';
import '../../services/staff_service.dart';

/// One shift's start/end time entry - captured in the UI as selector boxes
/// (hour/minute/AM-PM, all fixed dropdowns - no free text, so there's no
/// way to type an invalid time), converted to a 24hr "H:mm" string only at
/// the point of saving/loading.
class _ShiftEntry {
  int startHour = 9;
  int startMinute = 0;
  String startAmPm = "AM";

  int endHour = 5;
  int endMinute = 0;
  String endAmPm = "PM";
}

/// Fixed options every hour/minute selector picks from - dropdowns only
/// ever hold one of these, so a saved shift is always a valid time.
const List<int> _kHourOptions = [1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12];
const List<int> _kMinuteOptions = [0, 15, 30, 45];

/// Converts a selector's 12hr hour/minute/AM-PM into a stored 24hr "H:mm".
String _to24Hr(int hour12, int minute, String amPm) {
  int hour24 = hour12 % 12;
  if (amPm == "PM") hour24 += 12;

  return "$hour24:${minute.toString().padLeft(2, '0')}";
}

/// The reverse of [_to24Hr] - splits a stored 24hr "H:mm" into the
/// hour/minute/AM-PM a selector displays. Falls back to the nearest
/// quarter-hour if the stored minute isn't one of [_kMinuteOptions] (e.g.
/// data saved before selectors existed).
({int hour, int minute, String amPm}) _to12Hr(String time24) {
  final parts = time24.trim().split(":");
  final hour24 = int.tryParse(parts[0].trim()) ?? 9;
  var minute = parts.length > 1 ? int.tryParse(parts[1].trim()) ?? 0 : 0;

  if (!_kMinuteOptions.contains(minute)) {
    minute = _kMinuteOptions.reduce(
      (a, b) => (minute - a).abs() <= (minute - b).abs() ? a : b,
    );
  }

  final amPm = hour24 >= 12 ? "PM" : "AM";
  var hour12 = hour24 % 12;
  if (hour12 == 0) hour12 = 12;

  return (hour: hour12, minute: minute, amPm: amPm);
}

/// Add/edit form for a staff account. Pass [user] as null to create a new
/// account, or with an existing user's data to edit it.
class UserFormScreen extends StatefulWidget {
  final Map<String, dynamic>? user;

  const UserFormScreen({super.key, this.user});

  @override
  State<UserFormScreen> createState() => _UserFormScreenState();
}

class _UserFormScreenState extends State<UserFormScreen> {
  bool get isEditing => widget.user != null;

  // Admin accounts are only ever created via restaurant onboarding, and
  // the backend rejects changing an Admin's role either way - so when
  // editing one, the role is shown as fixed rather than an editable
  // dropdown (only username/password can change).
  bool get isEditingAdmin => isEditing && widget.user!["role"] == "Admin";

  final _formKey = GlobalKey<FormState>();

  final StaffService _staffService = StaffService();

  final TextEditingController _usernameController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  final TextEditingController _mobileController = TextEditingController();

  bool loading = false;
  bool obscurePassword = true;
  String? selectedRole;

  // Shift Timings - Admin accounts don't get this section (see
  // isEditingAdmin below), so it's always at least one empty entry for
  // Cashier/Waiter/Chef.
  final List<_ShiftEntry> shiftEntries = [_ShiftEntry()];
  final TextEditingController _shiftCountController =
      TextEditingController(text: "1");

  @override
  void initState() {
    super.initState();

    if (isEditing) {
      _usernameController.text = widget.user!["username"];
      selectedRole = widget.user!["role"];
      _mobileController.text = widget.user!["mobile"] ?? "";

      if (!isEditingAdmin) {
        _loadShifts();
      }
    }
  }

  @override
  void dispose() {
    _usernameController.dispose();
    _passwordController.dispose();
    _mobileController.dispose();
    _shiftCountController.dispose();

    super.dispose();
  }

  Future<void> _loadShifts() async {
    final response = await _staffService.getStaffShifts(
      widget.user!["userId"],
    );

    if (!mounted || response["status"] != true) return;

    final shifts = List<String>.from(response["data"] ?? []);
    if (shifts.isEmpty) return;

    setState(() {
      shiftEntries.clear();

      for (final shift in shifts) {
        final sides = shift.split(" - ");
        final entry = _ShiftEntry();

        if (sides.isNotEmpty) {
          final start = _to12Hr(sides[0]);
          entry.startHour = start.hour;
          entry.startMinute = start.minute;
          entry.startAmPm = start.amPm;
        }

        if (sides.length > 1) {
          final end = _to12Hr(sides[1]);
          entry.endHour = end.hour;
          entry.endMinute = end.minute;
          entry.endAmPm = end.amPm;
        }

        shiftEntries.add(entry);
      }

      _shiftCountController.text = shiftEntries.length.toString();
    });
  }

  void _setShiftCount(int count) {
    final target = count < 1 ? 1 : count;

    setState(() {
      while (shiftEntries.length < target) {
        shiftEntries.add(_ShiftEntry());
      }

      while (shiftEntries.length > target) {
        shiftEntries.removeLast();
      }

      _shiftCountController.text = target.toString();
    });
  }

  void _onShiftCountTextChanged(String value) {
    final parsed = int.tryParse(value.trim());
    if (parsed != null && parsed >= 1) {
      _setShiftCount(parsed);
    }
  }

  /// Converts every shift entry to a 24hr "H:mm - H:mm" string for saving.
  /// Every entry is always a fully valid time - the selector boxes never
  /// allow anything else to be entered.
  List<String> _buildShiftStrings() {
    return [
      for (final entry in shiftEntries)
        "${_to24Hr(entry.startHour, entry.startMinute, entry.startAmPm)}"
        " - "
        "${_to24Hr(entry.endHour, entry.endMinute, entry.endAmPm)}",
    ];
  }

  Future<void> _createUser() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    if (selectedRole == null ||
        _usernameController.text.trim().isEmpty ||
        _passwordController.text.trim().isEmpty ||
        _mobileController.text.trim().isEmpty) {

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            "All fields are required",
          ),
        ),
      );

      return;
    }

    final bool? confirm = await showDialog<bool>(
      context: context,

      builder: (_) => AlertDialog(
        title: const Text(
          "Create User",
        ),

        content: const Text(
          "Are you sure you want to create this user?",
        ),

        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(context, false);
            },

            child: const Text(
              "Cancel",
            ),
          ),

          ElevatedButton(
            onPressed: () {
              Navigator.pop(context, true);
            },

            child: const Text(
              "Create",
            ),
          ),
        ],
      ),
    );

    if (confirm != true) return;

    setState(() {
      loading = true;
    });

    try {
      final response = await _staffService.createUser(
        restaurantId: UserSession.restaurantId,
        name: _usernameController.text.trim(),
        password: _passwordController.text.trim(),
        role: selectedRole!,
        mobile: _mobileController.text.trim(),
      );

      if (response["status"] == true) {
        if (!mounted) return;

        final newUserId = response["userId"];
        final shifts = _buildShiftStrings();

        if (newUserId != null && shifts.isNotEmpty) {
          await _staffService.saveStaffShifts(
            userId: newUserId,
            shifts: shifts,
          );
        }

        if (!mounted) return;

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              response["message"],
            ),
          ),
        );

        _usernameController.clear();
        _passwordController.clear();
        _mobileController.clear();

        setState(() {
          selectedRole = null;

          shiftEntries
            ..clear()
            ..add(_ShiftEntry());
          _shiftCountController.text = "1";
        });
      } else {
        if (!mounted) return;

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              response["message"],
            ),
          ),
        );
      }
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            e.toString(),
          ),
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          loading = false;
        });
      }
    }
  }

  Future<void> _updateUser() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    if (selectedRole == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            "Please select a role.",
          ),
        ),
      );

      return;
    }

    if (_mobileController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            "Please enter a mobile number.",
          ),
        ),
      );

      return;
    }

    final bool? confirm = await showDialog<bool>(
      context: context,

      builder: (_) {
        final theme = Theme.of(context);

        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(22),
          ),

          titlePadding: const EdgeInsets.fromLTRB(
            24,
            22,
            24,
            12,
          ),

          contentPadding: const EdgeInsets.fromLTRB(
            24,
            0,
            24,
            12,
          ),

          actionsPadding: const EdgeInsets.fromLTRB(
            16,
            0,
            16,
            16,
          ),

          title: Row(
            children: [
              CircleAvatar(
                radius: 22,

                backgroundColor:
                theme.colorScheme.primary.withOpacity(0.12),

                child: Icon(
                  Icons.edit_note,
                  color: theme.colorScheme.primary,
                ),
              ),

              const SizedBox(width: 14),

              Expanded(
                child: Text(
                  "Confirm Update",

                  style: theme.textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),

          content: Column(
            mainAxisSize: MainAxisSize.min,

            crossAxisAlignment: CrossAxisAlignment.start,

            children: [
              Text(
                "Please review the changes before updating this user.",

                style: theme.textTheme.bodyMedium,
              ),

              const SizedBox(height: 20),

              Container(
                padding: const EdgeInsets.all(16),

                decoration: BoxDecoration(
                  color: theme.colorScheme.primary
                      .withOpacity(0.06),

                  borderRadius: BorderRadius.circular(16),
                ),

                child: Column(
                  children: [
                    _buildSummaryRow(
                      Icons.person_outline,
                      "Username",
                      _usernameController.text.trim(),
                    ),

                    const SizedBox(height: 14),

                    _buildSummaryRow(
                      Icons.badge_outlined,
                      "Role",
                      selectedRole ?? "-",
                    ),

                    const SizedBox(height: 14),

                    _buildSummaryRow(
                      Icons.phone_outlined,
                      "Mobile",
                      _mobileController.text.trim(),
                    ),

                    if (_passwordController.text
                        .trim()
                        .isNotEmpty) ...[

                      const SizedBox(height: 14),

                      _buildSummaryRow(
                        Icons.lock_outline,
                        "Password",
                        "Will be updated",
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),

          actions: [
            OutlinedButton(
              onPressed: () {
                Navigator.pop(
                  context,
                  false,
                );
              },

              child: const Text(
                "Cancel",
              ),
            ),

            ElevatedButton.icon(
              icon: const Padding(
                padding: EdgeInsets.only(left: 7),
                child: Icon(
                  Icons.save_outlined,
                ),
              ),

              onPressed: () {
                Navigator.pop(
                  context,
                  true,
                );
              },

              label: const Padding(
                padding: EdgeInsets.only(right: 7),
                child: Text(
                  "Update User",
                ),
              ),
            ),
          ],
        );
      },
    );

    if (confirm != true) {
      return;
    }

    setState(() {
      loading = true;
    });

    try {
      final response = await _staffService.updateUser(
        userId: widget.user!["userId"],
        username: _usernameController.text.trim(),
        password: _passwordController.text.trim(),
        role: selectedRole!,
        mobile: _mobileController.text.trim(),
      );

      if (response["status"] == true) {
        if (!mounted) return;

        if (!isEditingAdmin) {
          await _staffService.saveStaffShifts(
            userId: widget.user!["userId"],
            shifts: _buildShiftStrings(),
          );
        }

        if (!mounted) return;

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              response["message"],
            ),
          ),
        );

        Navigator.pop(context, true);
      } else {
        if (!mounted) return;

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              response["message"],
            ),
          ),
        );
      }
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            e.toString(),
          ),
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          loading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    final isDark =
        theme.brightness == Brightness.dark;

    final width =
        MediaQuery.of(context).size.width;

    final bool isDesktop = width >= 900;

    return Scaffold(
      appBar: CommonAppBar(
        title: isEditing ? "Edit User" : "Create User",
      ),

      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),

          child: ConstrainedBox(
            constraints: BoxConstraints(
              maxWidth: isDesktop ? 500 : 600,
            ),

            child: Container(
              padding: const EdgeInsets.all(24),

              decoration: BoxDecoration(
                color: theme.cardColor,

                borderRadius:
                BorderRadius.circular(24),

                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(
                      isDark ? 0.25 : 0.06,
                    ),

                    blurRadius: 18,

                    offset: const Offset(0, 8),
                  ),
                ],
              ),

              child: Form(
                key: _formKey,

                child: Column(
                  crossAxisAlignment:
                  CrossAxisAlignment.start,

                  children: [
                    Text(
                      isEditing
                          ? "Update Staff Account"
                          : "Create Staff Account",

                      style: theme.textTheme.headlineSmall
                          ?.copyWith(
                        fontWeight:
                        FontWeight.bold,
                      ),
                    ),

                    const SizedBox(height: 6),

                    Text(
                      isEditing
                          ? "Modify account details or change the user's role and password."
                          : "Create a new account for restaurant staff.",

                      style: theme.textTheme.bodyMedium
                          ?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),

                    const SizedBox(height: 28),

                    // USERNAME / STAFF NAME

                    TextFormField(
                      controller: _usernameController,

                      decoration: InputDecoration(
                        labelText:
                        isEditing ? "Username" : "Staff Name",

                        prefixIcon: const Icon(
                          Icons.person_outline,
                        ),
                      ),

                      validator: (value) {
                        if (value == null ||
                            value.trim().isEmpty) {

                          return isEditing
                              ? "Enter username"
                              : "Enter staff name";
                        }

                        return null;
                      },
                    ),

                    const SizedBox(height: 20),

                    // PASSWORD

                    TextFormField(
                      controller:
                      _passwordController,

                      obscureText:
                      obscurePassword,

                      decoration: InputDecoration(
                        labelText: isEditing
                            ? "New Password (Optional)"
                            : "Password",

                        helperText: isEditing
                            ? "Leave blank to keep the current password."
                            : null,

                        prefixIcon: const Icon(
                          Icons.lock_outline,
                        ),

                        suffixIcon: IconButton(
                          icon: Icon(
                            obscurePassword

                                ? Icons.visibility

                                : Icons.visibility_off,
                          ),

                          onPressed: () {
                            setState(() {
                              obscurePassword =
                              !obscurePassword;
                            });
                          },
                        ),
                      ),
                    ),

                    const SizedBox(height: 20),

                    // MOBILE NUMBER

                    TextFormField(
                      controller: _mobileController,

                      keyboardType: TextInputType.phone,

                      decoration: const InputDecoration(
                        labelText: "Mobile Number",

                        prefixIcon: Icon(
                          Icons.phone_outlined,
                        ),
                      ),

                      validator: (value) {
                        if (value == null || value.trim().isEmpty) {
                          return "Enter mobile number";
                        }

                        return null;
                      },
                    ),

                    const SizedBox(height: 20),

                    // ROLE

                    if (isEditingAdmin)
                      TextFormField(
                        initialValue: "Admin",
                        enabled: false,
                        decoration: const InputDecoration(
                          labelText: "Role",
                          helperText: "The Admin role cannot be changed.",
                          prefixIcon: Icon(
                            Icons.admin_panel_settings_outlined,
                          ),
                        ),
                      )
                    else
                      DropdownButtonFormField<String>(
                        value: selectedRole,

                        decoration: const InputDecoration(
                          labelText: "Role",

                          prefixIcon: Icon(
                            Icons.badge_outlined,
                          ),
                        ),

                        items: const [
                          DropdownMenuItem(
                            value: "Cashier",

                            child: Text(
                              "Cashier",
                            ),
                          ),

                          DropdownMenuItem(
                            value: "Waiter",

                            child: Text(
                              "Waiter",
                            ),
                          ),

                          DropdownMenuItem(
                            value: "Chef",

                            child: Text(
                              "Chef",
                            ),
                          ),
                        ],

                        onChanged: (value) {
                          setState(() {
                            selectedRole = value;
                          });
                        },
                      ),

                    if (!isEditingAdmin) ...[
                      const SizedBox(height: 28),
                      _buildShiftSection(theme),
                    ],

                    const SizedBox(height: 36),

                    SizedBox(
                      width: double.infinity,

                      height: 54,

                      child: ElevatedButton.icon(
                        onPressed:
                        loading
                            ? null
                            : (isEditing ? _updateUser : _createUser),

                        icon: loading

                            ? const SizedBox(
                          height: 20,

                          width: 20,

                          child:
                          CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        )

                            : Icon(
                          isEditing
                              ? Icons.save_outlined
                              : Icons.person_add_alt_1,
                        ),

                        label: Text(
                          loading
                              ? (isEditing
                              ? "Updating User..."
                              : "Creating User...")
                              : (isEditing ? "Update User" : "Create User"),

                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildShiftSection(ThemeData theme) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          "Shift Timings",
          style: theme.textTheme.titleSmall
              ?.copyWith(fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 12),

        // NUMBER OF SHIFTS
        Row(
          children: [
            Text(
              "Number of Shifts",
              style: theme.textTheme.bodyMedium,
            ),
            const Spacer(),
            IconButton(
              icon: const Icon(Icons.remove_circle_outline),
              onPressed: () => _setShiftCount(shiftEntries.length - 1),
            ),
            SizedBox(
              width: 48,
              child: TextField(
                controller: _shiftCountController,
                textAlign: TextAlign.center,
                keyboardType: TextInputType.number,
                onChanged: _onShiftCountTextChanged,
                decoration: const InputDecoration(
                  isDense: true,
                  contentPadding: EdgeInsets.symmetric(vertical: 8),
                ),
              ),
            ),
            IconButton(
              icon: const Icon(Icons.add_circle_outline),
              onPressed: () => _setShiftCount(shiftEntries.length + 1),
            ),
          ],
        ),

        const SizedBox(height: 8),

        for (int i = 0; i < shiftEntries.length; i++)
          Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: _buildShiftRow(shiftEntries[i], i + 1),
          ),
      ],
    );
  }

  Widget _buildShiftRow(_ShiftEntry entry, int shiftNumber) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          "Shift $shiftNumber",
          style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
        ),
        const SizedBox(height: 6),
        Row(
          children: [
            Expanded(
              child: _buildTimeSelector(
                label: "Start Time",
                hour: entry.startHour,
                minute: entry.startMinute,
                amPm: entry.startAmPm,
                onHourChanged: (v) => setState(() => entry.startHour = v),
                onMinuteChanged: (v) => setState(() => entry.startMinute = v),
                onAmPmChanged: (v) => setState(() => entry.startAmPm = v),
              ),
            ),
            const SizedBox(width: 8),
            const Padding(
              padding: EdgeInsets.only(top: 8),
              child: Text(
                "-",
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: _buildTimeSelector(
                label: "End Time",
                hour: entry.endHour,
                minute: entry.endMinute,
                amPm: entry.endAmPm,
                onHourChanged: (v) => setState(() => entry.endHour = v),
                onMinuteChanged: (v) => setState(() => entry.endMinute = v),
                onAmPmChanged: (v) => setState(() => entry.endAmPm = v),
              ),
            ),
          ],
        ),
      ],
    );
  }

  /// One time selector: Hour / Minute / AM-PM dropdowns side by side -
  /// every value comes from a fixed list, so there's no way to enter an
  /// invalid time.
  Widget _buildTimeSelector({
    required String label,
    required int hour,
    required int minute,
    required String amPm,
    required ValueChanged<int> onHourChanged,
    required ValueChanged<int> onMinuteChanged,
    required ValueChanged<String> onAmPmChanged,
  }) {
    final theme = Theme.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: theme.textTheme.bodySmall
              ?.copyWith(color: theme.colorScheme.onSurfaceVariant),
        ),
        const SizedBox(height: 4),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 8),
          decoration: BoxDecoration(
            border: Border.all(color: theme.dividerColor),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              DropdownButton<int>(
                value: hour,
                underline: const SizedBox.shrink(),
                items: [
                  for (final h in _kHourOptions)
                    DropdownMenuItem(value: h, child: Text("$h")),
                ],
                onChanged: (v) => onHourChanged(v ?? hour),
              ),
              const Text(":"),
              DropdownButton<int>(
                value: minute,
                underline: const SizedBox.shrink(),
                items: [
                  for (final m in _kMinuteOptions)
                    DropdownMenuItem(
                      value: m,
                      child: Text(m.toString().padLeft(2, '0')),
                    ),
                ],
                onChanged: (v) => onMinuteChanged(v ?? minute),
              ),
              const SizedBox(width: 4),
              DropdownButton<String>(
                value: amPm,
                underline: const SizedBox.shrink(),
                items: const [
                  DropdownMenuItem(value: "AM", child: Text("AM")),
                  DropdownMenuItem(value: "PM", child: Text("PM")),
                ],
                onChanged: (v) => onAmPmChanged(v ?? amPm),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildSummaryRow(
      IconData icon,
      String title,
      String value,
      ) {
    final theme = Theme.of(context);

    return Row(
      children: [
        Icon(
          icon,
          size: 20,
          color: theme.colorScheme.primary,
        ),

        const SizedBox(width: 12),

        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,

            children: [
              Text(
                title,

                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),

              const SizedBox(height: 2),

              Text(
                value,

                style: theme.textTheme.bodyLarge?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
