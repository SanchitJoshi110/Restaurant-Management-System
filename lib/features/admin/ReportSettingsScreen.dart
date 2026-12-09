import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_colorpicker/flutter_colorpicker.dart';

import '../../common_app_bar.dart';
import '../../models/report_setting.dart';
import '../../services/report_settings_service.dart';


class ReportSettingsScreen extends StatefulWidget {

  const ReportSettingsScreen({super.key});

  @override
  State<ReportSettingsScreen> createState() =>
      _ReportSettingsScreenState();

}

class _ReportSettingsScreenState
    extends State<ReportSettingsScreen> {

  final ReportSettingsService _reportSettingsService = ReportSettingsService();

  bool loading = true;

  List<ReportSetting> settings = [];

  final Map<int, TextEditingController> _controllers = {};

  String searchQuery = "";
  Timer? _searchDebounce;

  String expandedSection = "Typography";

  @override
  void initState() {
    super.initState();

    _loadSettings();
  }

  @override
  void dispose() {

    _searchDebounce?.cancel();

    for(final controller
    in _controllers.values)
    {

      controller.dispose();

    }

    super.dispose();

  }

  Future<void> _loadSettings() async {
    setState(() {
      loading = true;
    });

    try {
      final response = await _reportSettingsService.getSettings();

      settings = (response["data"] as List)

          .map(

            (e) => ReportSetting.fromJson(e),

      )

          .toList();
    }

    catch (e) {
      debugPrint("_loadSettings: $e");

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text("Couldn't load report settings, please try again."),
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

  TextEditingController _controllerFor(
      ReportSetting setting,
      ) {

    if (!_controllers.containsKey(setting.styleId)) {

      _controllers[setting.styleId] =

          TextEditingController(

            text: setting.value,

          );

    }

    return _controllers[setting.styleId]!;

  }

  Future<void> _saveSettings() async {
    showDialog(

      context: context,

      barrierDismissible: false,

      builder: (_) {

        return const Center(

          child: CircularProgressIndicator(),

        );

      },

    );

    try {

      final List<Map<String, dynamic>> updatedSettings = [];

      for (final setting in settings) {

        updatedSettings.add({

          "styleId": setting.styleId,

          "value": _controllerFor(setting).text.trim(),

        });

      }

      final response = await _reportSettingsService.updateSettings(
        updatedSettings,
      );

      if (response["status"] != true) {

        throw Exception(

          response["message"],

        );

      }

      if(mounted) {
        Navigator.pop(context);
      }


      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            "Settings Updated!",
          ),
        ),
      );

    }

    catch(e)
    {

      if(mounted)
      {

        Navigator.pop(context);

        ScaffoldMessenger.of(context)

            .showSnackBar(

          SnackBar(

            content: Text(

              e.toString(),

            ),

          ),

        );

      }
    }

  }

  Future<void> _pickColor(
      ReportSetting setting,
      ) async {

    Color selectedColor = _parseColor(setting.value);

    await showDialog(

      context: context,

      builder: (_) {

        return AlertDialog(

          title: Text(

            setting.label,

          ),

          content: SingleChildScrollView(

            child: ColorPicker(

              pickerColor: selectedColor,

              onColorChanged: (color) {

                selectedColor = color;

              },

            ),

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

              onPressed: () {

                final controller =

                _controllerFor(setting);

                controller.text =

                "#${selectedColor.value.toRadixString(16).substring(2).toUpperCase()}";

                setState(() {});

                Navigator.pop(context);

              },

              child: const Text(

                "Select",

              ),

            ),

          ],

        );

      },

    );

  }

  @override
  Widget build(BuildContext context) {

    return Scaffold(

      appBar: CommonAppBar(
        title: "Invoice Styling",
        // No pull-to-refresh here - this screen holds unsaved local edits
        // (per-setting TextEditingControllers), and a stray swipe
        // silently discarding them would be a bad surprise. A toolbar
        // button is an explicit, deliberate action instead.
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            tooltip: "Refresh",
            onPressed: loading ? null : _loadSettings,
          ),
        ],
      ),

      body: loading

          ? const Center(
        child: CircularProgressIndicator(),
      )

          : _buildBody(),

      bottomNavigationBar: SafeArea(

        child: Padding(

          padding: const EdgeInsets.fromLTRB(
            20,
            12,
            20,
            20,
          ),

          child: SizedBox(

            height: 54,

            child: ElevatedButton.icon(

              onPressed: _saveSettings,

              icon: const Icon(Icons.save),

              label: const Text(
                "Save Changes",
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildBody() {

    final Map<String, List<ReportSetting>> grouped = {};

    for (final setting in settings) {

      final category = _getCategory(setting);

      grouped.putIfAbsent(category, () => []);

      grouped[category]!.add(setting);
    }

    return Center(

      child: ConstrainedBox(

        constraints: const BoxConstraints(
          maxWidth: 950,
        ),

        child: ListView(

          padding: const EdgeInsets.fromLTRB(
            20,
            20,
            20,
            100,
          ),

          children: [

            Text(
              "Customize Invoice Appearance",
              style: Theme.of(context)
                  .textTheme
                  .headlineSmall
                  ?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 6),

            Text(
              "Control fonts, colors, layout and printing options for invoice templates.",
              style: Theme.of(context)
                  .textTheme
                  .bodyMedium
                  ?.copyWith(
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
            ),

            const SizedBox(height: 24),

            TextField(

              decoration: const InputDecoration(

                hintText: "Search settings...",

                prefixIcon: Icon(Icons.search),
              ),

              onChanged: (value) {

                _searchDebounce?.cancel();

                _searchDebounce = Timer(
                  const Duration(milliseconds: 300),
                  () {

                    if (!mounted) return;

                    setState(() {

                      searchQuery = value.toLowerCase();

                    });

                  },
                );

              },

            ),

            const SizedBox(height: 24),

            ...grouped.entries.map(

                  (entry) {

                final filtered = entry.value.where((setting) {

                  if (searchQuery.isEmpty) return true;

                  return setting.label
                      .toLowerCase()
                      .contains(searchQuery);

                }).toList();

                if (filtered.isEmpty) {

                  return const SizedBox();

                }

                return _buildSection(

                  title: entry.key,

                  settings: filtered,

                );

              },

            ),

          ],

        ),

      ),

    );

  }

  String _getCategory(ReportSetting setting) {

    final key = setting.key.toLowerCase();

    if (key.contains("font") ||
        key.contains("heading") ||
        key.contains("body") ||
        key.contains("footer") ||
        key.contains("text")) {

      return "Typography";
    }

    if (key.contains("color")) {
      return "Colors";
    }

    if (key.contains("margin") ||
        key.contains("padding") ||
        key.contains("width") ||
        key.contains("height") ||
        key.contains("align") ||
        key.contains("radius")) {

      return "Layout";
    }

    if (key.contains("print") ||
        key.contains("thermal") ||
        key.contains("show") ||
        key.contains("logo") ||
        key.contains("qr")) {

      return "Printing";
    }

    return "Other";
  }

  IconData _getSectionIcon(String section) {

    switch (section) {

      case "Typography":
        return Icons.text_fields_rounded;

      case "Colors":
        return Icons.palette_outlined;

      case "Layout":
        return Icons.dashboard_customize_outlined;

      case "Printing":
        return Icons.print_outlined;

      default:
        return Icons.settings_outlined;
    }
  }

  Widget _buildSection({
    required String title,
    required List<ReportSetting> settings,
  }) {
    final theme = Theme.of(context);

    final bool expanded = expandedSection == title;

    return Container(
      margin: const EdgeInsets.only(bottom: 18),

      decoration: BoxDecoration(
        color: theme.cardColor,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: theme.dividerColor.withOpacity(0.15),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(
              theme.brightness == Brightness.dark ? 0.30 : 0.05,
            ),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),

      child: Column(
        children: [

          // HEADER
          InkWell(

            borderRadius: BorderRadius.circular(18),

            onTap: () {

              setState(() {

                expandedSection =
                expanded ? "" : title;

              });

            },

            child: Padding(

              padding: const EdgeInsets.symmetric(
                horizontal: 18,
                vertical: 16,
              ),

              child: Row(

                children: [

                  Container(

                    width: 48,
                    height: 48,

                    decoration: BoxDecoration(

                      color: theme.colorScheme.primary
                          .withOpacity(.10),

                      borderRadius:
                      BorderRadius.circular(14),

                    ),

                    child: Icon(
                      _getSectionIcon(title),
                      color: theme.colorScheme.primary,
                    ),
                  ),

                  const SizedBox(width: 16),

                  Expanded(

                    child: Column(

                      crossAxisAlignment:
                      CrossAxisAlignment.start,

                      children: [

                        Text(

                          title,

                          style: theme.textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),

                        ),

                        const SizedBox(height: 3),

                        Text(

                          "${settings.length} settings",

                          style: theme.textTheme.bodySmall?.copyWith(
                            color: theme.colorScheme.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),

                  AnimatedRotation(

                    turns: expanded ? 0.5 : 0,

                    duration: const Duration(
                      milliseconds: 250,
                    ),

                    child: Icon(
                      Icons.keyboard_arrow_down_rounded,
                      color: theme.colorScheme.primary,
                      size: 28,
                    ),
                  ),
                ],
              ),
            ),
          ),

          AnimatedCrossFade(

            duration: const Duration(
              milliseconds: 250,
            ),

            crossFadeState: expanded

                ? CrossFadeState.showSecond

                : CrossFadeState.showFirst,

            firstChild: const SizedBox(),

            secondChild: Column(

              children: [

                Divider(
                  height: 1,
                  color: theme.dividerColor,
                ),

                Padding(

                  padding: const EdgeInsets.all(18),

                  child: Column(

                    children: settings.map((setting) {

                      return _buildSettingTile(setting);

                    }).toList(),

                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSettingTile(ReportSetting setting) {
    final theme = Theme.of(context);

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),

      child: LayoutBuilder(
        builder: (context, constraints) {

          // Mobile Layout
          if (constraints.maxWidth < 600) {

            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [

                Text(
                  setting.label,
                  style: theme.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),

                const SizedBox(height: 10),

                _buildInput(setting),
              ],
            );
          }

          // Desktop Layout
          return Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [

              Expanded(
                flex: 3,
                child: Text(
                  setting.label,
                  style: theme.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),

              const SizedBox(width: 24),

              Expanded(
                flex: 2,
                child: _buildInput(setting),
              ),
            ],
          );
        },
      ),
    );
  }


  Widget _buildInput(ReportSetting setting) {

    switch (setting.type) {

      case "number":

        return _buildNumberField(setting);

      case "text":

        return _buildTextField(setting);

      case "color":

        return _buildColorField(setting);

      case "dropdown":

        return _buildDropdownField(setting);

      case "bool":

        return _buildBooleanField(setting);

      default:

        return Card(

          color: Colors.red.shade50,

          child: Padding(

            padding: const EdgeInsets.all(16),

            child: Text(

              "Unsupported type : ${setting.type}",

            ),

          ),

        );

    }
  }

  Widget _buildNumberField(
      ReportSetting setting,
      ) {
    return SizedBox(
      height: 46,

      child: TextFormField(
        controller: _controllerFor(setting),

        keyboardType: TextInputType.number,

        decoration: InputDecoration(
          isDense: true,
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 12,
            vertical: 12,
          ),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(10),
          ),
        ),
      ),
    );
  }

  Widget _buildTextField(ReportSetting setting) {

    return SizedBox(
      height: 46,

      child: TextFormField(
        controller: _controllerFor(setting),

        keyboardType: TextInputType.number,

        decoration: InputDecoration(
          isDense: true,
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 12,
            vertical: 12,
          ),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(10),
          ),
        ),
      ),
    );

  }

  Widget _buildColorField(
      ReportSetting setting,
      ) {

    final controller =

    _controllerFor(setting);

    return InkWell(

      onTap: () {

        _pickColor(setting);

      },

      child: Container(

        padding: const EdgeInsets.all(12),

        decoration: BoxDecoration(

          border: Border.all(

            color: Theme.of(context).dividerColor,

          ),

          borderRadius:

          BorderRadius.circular(8),

        ),

        child: Row(

          children: [

            Container(

              width: 32,

              height: 32,

              decoration: BoxDecoration(

                color: _parseColor(

                controller.text,

              ),

                border: Border.all(
                  color: Theme.of(context).dividerColor,
                ),

              ),

            ),

            const SizedBox(width: 16),

            Expanded(

              child: Text(

                controller.text,

              ),

            ),

            const Icon(

              Icons.color_lens,

            ),

          ],

        ),

      ),

    );

  }

  Color _parseColor(String value) {
    try {
      return Color(
        int.parse(
          value.replaceFirst("#", "0xff"),
        ),
      );
    } catch (_) {
      return Colors.black;
    }
  }

  Widget _buildDropdownField(ReportSetting setting) {

    return const Text(

      "Dropdown (Coming Soon)",

    );
  }

  Widget _buildBooleanField(ReportSetting setting) {

    return const Text(

      "Switch (Coming Soon)",

    );
  }
}