import 'package:flutter/material.dart';

import '../../common_app_bar.dart';
import '../../globalFunctions.dart';
import '../../services/staff_service.dart';
import 'user_form_screen.dart';

/// Formats a stored 24hr "H:mm" (see save_staff_shifts.php) as "h:mm AM/PM".
String _formatShiftTime(String time24) {
  final parts = time24.trim().split(":");
  final hour = int.tryParse(parts[0].trim()) ?? 0;
  final minute = parts.length > 1 ? int.tryParse(parts[1].trim()) ?? 0 : 0;

  final amPm = hour >= 12 ? "PM" : "AM";
  var hour12 = hour % 12;
  if (hour12 == 0) hour12 = 12;

  return "$hour12:${minute.toString().padLeft(2, '0')} $amPm";
}

/// Formats a stored "H:mm - H:mm" shift as "h:mm AM/PM - h:mm AM/PM".
String _formatShiftRange(String shift) {
  final sides = shift.split(" - ");
  if (sides.length != 2) return shift;

  return "${_formatShiftTime(sides[0])} - ${_formatShiftTime(sides[1])}";
}

class ManageStaffScreen extends StatefulWidget {

  const ManageStaffScreen({super.key});

  @override
  State<ManageStaffScreen> createState() =>
      _ManageStaffScreenState();

}

class _ManageStaffScreenState
    extends State<ManageStaffScreen> {

  final StaffService _staffService = StaffService();

  bool loading = true;

  bool isLoadingMore = false;

  int currentPage = 1;

  static const int pageSize = 50;

  int totalUsers = 0;

  bool get hasMoreUsers => users.length < totalUsers;

  List<Map<String, dynamic>> users = [];

  List<Map<String, dynamic>> admins = [];

  List<Map<String, dynamic>> cashiers = [];

  List<Map<String, dynamic>> waiters = [];

  List<Map<String, dynamic>> chefs = [];

  @override
  void initState() {
    super.initState();

    loadUsers();
  }

  Future<void> loadUsers() async {
    setState(() {
      loading = true;
      currentPage = 1;
    });

    try {
      final response = await _staffService.getUsers(
        page: currentPage,
        pageSize: pageSize,
      );

      if (response["status"] == true) {
        users = List<Map<String, dynamic>>.from(

            response["data"]

        );

        totalUsers = response["totalUsers"] ?? users.length;

        groupUsers();
      }
    }

    catch (e) {
      debugPrint("loadUsers: $e");

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text("Couldn't load staff, please try again."),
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

  Future<void> loadMoreUsers() async {
    if (isLoadingMore || !hasMoreUsers) return;

    setState(() {
      isLoadingMore = true;
    });

    try {
      final response = await _staffService.getUsers(
        page: currentPage + 1,
        pageSize: pageSize,
      );

      if (response["status"] == true) {
        currentPage++;

        users.addAll(
          List<Map<String, dynamic>>.from(response["data"]),
        );

        totalUsers = response["totalUsers"] ?? totalUsers;

        groupUsers();
      }
    }

    catch (e) {
      debugPrint("loadMoreUsers: $e");

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text("Couldn't load more staff, please try again."),
          ),
        );
      }
    }

    if (mounted) {
      setState(() {
        isLoadingMore = false;
      });
    }
  }

  void groupUsers()
  {

    admins.clear();

    cashiers.clear();

    waiters.clear();

    chefs.clear();

    for(final user in users)
    {

      switch(user["role"])
      {

        case "Admin":

          admins.add(user);

          break;

        case "Cashier":

          cashiers.add(user);

          break;

        case "Waiter":

          waiters.add(user);

          break;

        case "Chef":

          chefs.add(user);

          break;

      }

    }
  }

  @override
  Widget build(BuildContext context) {

    return Scaffold(

      appBar: CommonAppBar(
        title: "Manage Staff",
        actions: [
          IconButton(
            tooltip: "Refresh",
            icon: const Icon(Icons.refresh),
            onPressed: loading ? null : loadUsers,
          ),
        ],
      ),

      body: loading

          ? const Center(
        child: CircularProgressIndicator(),
      )

          : RefreshIndicator(

        onRefresh: loadUsers,

        child: ListView(

          padding: const EdgeInsets.all(20),

          children: [

            _buildRoleSection(
              title: "Admin",
              icon: Icons.admin_panel_settings_outlined,
              color: Colors.purple,
              staff: admins,
            ),

            const SizedBox(height: 20),

            _buildRoleSection(
              title: "Cashiers",
              icon: Icons.point_of_sale,
              color: Colors.blue,
              staff: cashiers,
            ),

            const SizedBox(height: 20),

            _buildRoleSection(
              title: "Waiters",
              icon: Icons.room_service,
              color: Colors.green,
              staff: waiters,
            ),

            const SizedBox(height: 20),

            _buildRoleSection(
              title: "Chefs",
              icon: Icons.restaurant,
              color: Colors.orange,
              staff: chefs,
            ),

            if (hasMoreUsers)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 16),
                child: Center(
                  child: isLoadingMore
                      ? const CircularProgressIndicator()
                      : OutlinedButton(
                    onPressed: loadMoreUsers,
                    child: const Text("Load More"),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildRoleSection({

    required String title,

    required IconData icon,

    required Color color,

    required List<Map<String, dynamic>> staff,

  }) {

    final theme = Theme.of(context);

    return Container(

      padding: const EdgeInsets.all(18),

      decoration: BoxDecoration(

        color: theme.cardColor,

        borderRadius: BorderRadius.circular(20),

        boxShadow: [

          BoxShadow(

            color: Colors.black.withOpacity(0.05),

            blurRadius: 10,

            offset: const Offset(0, 4),
          ),
        ],
      ),

      child: Column(

        crossAxisAlignment: CrossAxisAlignment.start,

        children: [

          Row(

            children: [

              CircleAvatar(

                backgroundColor:
                color.withOpacity(.12),

                child: Icon(
                  icon,
                  color: color,
                ),
              ),

              const SizedBox(width: 12),

              Expanded(

                child: Column(

                  crossAxisAlignment:
                  CrossAxisAlignment.start,

                  children: [

                    Text(

                      title,

                      style: theme.textTheme.titleLarge
                          ?.copyWith(
                        fontWeight:
                        FontWeight.bold,
                      ),
                    ),

                    Text(
                      "${staff.length} Staff Member(s)",
                      style:
                      theme.textTheme.bodySmall,
                    ),
                  ],
                ),
              ),
            ],
          ),

          const SizedBox(height: 20),

          if (staff.isEmpty)

            Container(

              width: double.infinity,

              padding:
              const EdgeInsets.all(20),

              decoration: BoxDecoration(

                color: Colors.grey.withOpacity(.08),

                borderRadius:
                BorderRadius.circular(14),
              ),

              child: Text(
                "No $title Found",
              ),
            )

          else

            ...staff.map(_buildStaffCard),
        ],
      ),
    );
  }

  Future<void> toggleStatus(

      Map<String, dynamic> user,

      bool value,

      ) async {

    final previousValue = user["isActive"];

    // Flip immediately so the switch responds without waiting on the
    // network - the server call happens in the background below.
    setState(() {
      user["isActive"] = value ? 1 : 0;
    });

    try {

      await _staffService.updateUserStatus(
        userId: user["userId"],
        isActive: value,
      );

    }

    catch (e) {

      debugPrint("toggleStatus: $e");

      // Revert - the server never actually saved this change.
      if (mounted) {
        setState(() {
          user["isActive"] = previousValue;
        });
      }

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text("Couldn't update staff status, please try again."),
          ),
        );
      }

    }

  }

  Future<void> deleteStaff(

      Map<String, dynamic> user,

      ) async {

    final confirm = await showDialog<bool>(

      context: context,

      builder: (_) {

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
                Colors.red.withOpacity(0.12),

                child: const Icon(
                  Icons.delete_outline,
                  color: Colors.red,
                ),
              ),

              const SizedBox(width: 14),

              const Expanded(

                child: Text(

                  "Remove Staff",

                  style: TextStyle(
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

              const Text(
                "You are about to permanently remove the following staff member:",
              ),

              const SizedBox(height: 18),

              Container(

                padding: const EdgeInsets.all(16),

                decoration: BoxDecoration(

                  color: Colors.red.withOpacity(0.06),

                  borderRadius: BorderRadius.circular(16),
                ),

                child: Row(

                  children: [

                    const CircleAvatar(

                      backgroundColor: Colors.red,

                      foregroundColor: Colors.white,

                      child: Icon(Icons.person),
                    ),

                    const SizedBox(width: 14),

                    Expanded(

                      child: Column(

                        crossAxisAlignment:
                        CrossAxisAlignment.start,

                        children: [

                          Text(

                            user["username"],

                            style: const TextStyle(

                              fontWeight: FontWeight.bold,

                              fontSize: 16,
                            ),
                          ),

                          const SizedBox(height: 2),

                          Text(
                            user["role"] ?? "",
                            style: TextStyle(
                              color: Theme.of(context).colorScheme.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 16),

              Text(

                "This action cannot be undone.",

                style: TextStyle(
                  color: Colors.red.shade700,
                  fontWeight: FontWeight.w600,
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

              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.red,
                foregroundColor: Colors.white,
              ),

              icon: Padding(
                padding: const EdgeInsets.only(left: 8.0),
                child: const Icon(
                  Icons.delete_forever,
                ),
              ),

              onPressed: () {

                Navigator.pop(
                  context,
                  true,
                );
              },

              label: Padding(
                padding: const EdgeInsets.only(right: 8.0),
                child: const Text(
                  "Remove Staff",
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

    try {

      final response = await _staffService.deleteUser(user["userId"]);

      if (response["status"] == true) {

        // loadUsers();
        users.removeWhere(
              (u) => u["userId"] == user["userId"],
        );

        groupUsers();

        if (mounted) {
          setState(() {});
        }

      }

    }

    catch (e) {

      debugPrint("deleteStaff: $e");

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text("Couldn't remove staff member, please try again."),
          ),
        );
      }

    }

  }

  Widget _buildStaffCard(
      Map<String, dynamic> user) {

    final theme = Theme.of(context);

    final bool active =
        user["isActive"] == 1;

    // The Admin account is the only one that can log in and manage staff -
    // deactivating or removing it here would lock the restaurant out
    // entirely (the backend also rejects both), so those controls are
    // simply not offered for it. Its password can still be changed via Edit.
    final bool isAdmin = user["role"] == "Admin";

    return Container(

      margin: const EdgeInsets.only(
        bottom: 14,
      ),

      padding: const EdgeInsets.all(18),

      decoration: BoxDecoration(

        color: theme.cardColor,

        borderRadius:
        BorderRadius.circular(18),

        border: Border.all(
          color: theme.dividerColor
              .withOpacity(.15),
        ),
      ),

      child: Column(

        children: [

          Row(

            children: [

              CircleAvatar(

                radius: 22,

                child: Text(

                  user["username"]
                      .toString()[0]
                      .toUpperCase(),
                ),
              ),

              const SizedBox(width: 14),

              Expanded(

                child: Column(

                  crossAxisAlignment:
                  CrossAxisAlignment.start,

                  children: [

                    Text(

                      user["username"],

                      style: theme
                          .textTheme.titleMedium
                          ?.copyWith(
                        fontWeight:
                        FontWeight.bold,
                      ),
                    ),

                    const SizedBox(height: 4),

                    Text(
                      globalFunctions.formatDisplayDate(user["createdAt"]),
                      style:
                      theme.textTheme.bodySmall,
                    ),

                    if ((user["mobile"] ?? "").toString().isNotEmpty) ...[
                      const SizedBox(height: 4),
                      Row(
                        children: [
                          Icon(
                            Icons.phone_outlined,
                            size: 14,
                            color: theme.colorScheme.onSurfaceVariant,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            user["mobile"].toString(),
                            style: theme.textTheme.bodySmall,
                          ),
                        ],
                      ),
                    ],

                    // Admin accounts never get shift timings (see
                    // user_form_screen's isEditingAdmin) and are never
                    // shift-locked at login, so there's nothing to show.
                    if (!isAdmin) ...[
                      const SizedBox(height: 6),
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Icon(
                            Icons.schedule_outlined,
                            size: 14,
                            color: theme.colorScheme.onSurfaceVariant,
                          ),
                          const SizedBox(width: 4),
                          Expanded(
                            child: Builder(
                              builder: (context) {
                                final shifts = List<String>.from(
                                  user["shifts"] ?? [],
                                );

                                if (shifts.isEmpty) {
                                  return Text(
                                    "Shift not set",
                                    style: theme.textTheme.bodySmall?.copyWith(
                                      fontStyle: FontStyle.italic,
                                    ),
                                  );
                                }

                                return Text(
                                  shifts.map(_formatShiftRange).join(", "),
                                  style: theme.textTheme.bodySmall,
                                );
                              },
                            ),
                          ),
                        ],
                      ),
                    ],
                  ],
                ),
              ),

              Container(

                padding:
                const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 5,
                ),

                decoration: BoxDecoration(

                  color: active
                      ? Colors.green
                      .withOpacity(.12)
                      : Colors.red
                      .withOpacity(.12),

                  borderRadius:
                  BorderRadius.circular(20),
                ),

                child: Text(

                  active
                      ? "ACTIVE"
                      : "INACTIVE",

                  style: TextStyle(

                    color: active
                        ? Colors.green
                        : Colors.red,

                    fontWeight:
                    FontWeight.bold,

                    fontSize: 11,
                  ),
                ),
              ),
            ],
          ),

          if (!isAdmin) ...[
            const SizedBox(height: 18),

            Row(

              children: [

                const Expanded(
                  child: Text(
                    "Account Status",
                    style: TextStyle(
                      fontWeight:
                      FontWeight.w600,
                    ),
                  ),
                ),

                Switch(

                  value: active,

                  onChanged: (value) {

                    toggleStatus(
                      user,
                      value,
                    );
                  },
                ),
              ],
            ),
          ],

          const Divider(height: 28),

          Row(

            children: [

              Expanded(

                child: OutlinedButton.icon(

                  onPressed: () async {

                    await Navigator.push(

                      context,

                      MaterialPageRoute(

                        builder: (_) => UserFormScreen(

                          user: user,

                        ),

                      ),

                    );

                    loadUsers();

                  },

                  icon: const Icon(

                    Icons.edit_outlined,

                  ),

                  label: const Text(

                    "Edit",

                  ),

                ),

              ),

              if (!isAdmin) ...[
                const SizedBox(width: 12),

                Expanded(

                  child: ElevatedButton.icon(

                    style: ElevatedButton.styleFrom(

                      foregroundColor: Colors.red,

                    ),

                    onPressed: () {

                      deleteStaff(user);

                    },

                    icon: const Icon(

                      Icons.delete_outline,

                    ),

                    label: const Text(

                      "Remove",

                    ),

                  ),

                ),
              ],

            ],

          ),
        ],
      ),
    );
  }
}