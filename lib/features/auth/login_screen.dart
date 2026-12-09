import 'dart:async';

import 'package:flutter/material.dart';

import '../../core/network/api_client.dart';
import '../../core/session/user_session.dart';
import '../../core/session_manager.dart';
import '../../services/auth_service.dart';
import 'create_restaurant_screen.dart';
import '../admin/admin_menu_screen.dart';
import '../cashier/cashier_dashboard_screen.dart';
import '../chef/chef_dashboard_screen.dart';
import '../waiter/table_dashboard_screen.dart';

class _HeroSlide {
  final String image;
  final String headline;
  final String subtitle;

  const _HeroSlide({
    required this.image,
    required this.headline,
    required this.subtitle,
  });
}

class LoginScreen extends StatefulWidget {
  /// True when this screen was reached because a saved session's token
  /// had expired server-side (see ApiClient's 401 handling) - shows a
  /// one-time explanatory message instead of silently landing back here.
  final bool sessionExpired;

  const LoginScreen({super.key, this.sessionExpired = false});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  // Fixed dark "station login" palette - matches a supplied mockup exactly,
  // independent of the app's own light/dark theme setting (a pre-auth
  // branding screen staying visually constant is normal, same reasoning as
  // the splash screen).
  static const Color _brand500 = Color(0xFF5D5FEF);
  static const Color _brand400 = Color(0xFF7375F3);
  static const Color _obsidian950 = Color(0xFF070A10);
  static const Color _obsidian900 = Color(0xFF0B0F17);
  static const Color _obsidian850 = Color(0xFF111723);

  static const String _logoImage = "assets/images/app_logo.png";

  static const List<_HeroSlide> _slides = [
    _HeroSlide(
      image: "assets/images/login_slide_1.png",
      headline: "The heartbeat of your\nrestaurant floor.",
      subtitle: "Fast, dependable access for waiters, kitchen teams, and "
          "managers. Start your shift with a single touch.",
    ),
    _HeroSlide(
      image: "assets/images/login_slide_2.png",
      headline: "Precision in every plate\nand order.",
      subtitle: "Seamless kitchen communication and instant order routing "
          "directly from table to station.",
    ),
    _HeroSlide(
      image: "assets/images/login_slide_3.png",
      headline: "Effortless counter\n& bar billing.",
      subtitle: "Accelerate guest turnover with instant split checks, "
          "digital invoices, and contactless payments.",
    ),
  ];

  final TextEditingController usernameController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();
  final restaurantCodeController = TextEditingController();

  // "Chef" is this app's actual role string (sent to the backend, used for
  // dashboard routing below) - the mockup just displays it as "Kitchen",
  // so only the pill's label text differs, not the underlying value.
  String selectedRole = "Waiter";
  final List<String> roles = ["Waiter", "Chef", "Cashier", "Admin"];

  final AuthService _authService = AuthService();
  bool isLoading = false;
  bool _obscurePassword = true;
  bool _rememberDevice = true;

  int _currentSlide = 0;
  Timer? _autoplayTimer;

  @override
  void initState() {
    super.initState();

    if (widget.sessionExpired) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;

        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text("Your session expired. Please log in again."),
            duration: Duration(seconds: 4),
          ),
        );
      });
    }

    _loadRememberedCredentials();
    _startAutoplay();
  }

  @override
  void dispose() {
    _autoplayTimer?.cancel();
    usernameController.dispose();
    passwordController.dispose();
    restaurantCodeController.dispose();
    super.dispose();
  }

  void _startAutoplay() {
    _autoplayTimer?.cancel();
    _autoplayTimer = Timer.periodic(const Duration(seconds: 5), (_) {
      _goToSlide(_currentSlide + 1, resetTimer: false);
    });
  }

  void _goToSlide(int index, {bool resetTimer = true}) {
    if (!mounted) return;

    setState(() {
      _currentSlide = index % _slides.length;
      if (_currentSlide < 0) _currentSlide += _slides.length;
    });

    if (resetTimer) _startAutoplay();
  }

  Future<void> _loadRememberedCredentials() async {
    final saved = await SessionManager.getRememberedCredentials();
    if (saved == null || !mounted) return;

    setState(() {
      usernameController.text = saved["username"]!;
      passwordController.text = saved["password"]!;
      restaurantCodeController.text = saved["restaurantCode"]!;
      if (roles.contains(saved["role"])) {
        selectedRole = saved["role"]!;
      }
      _rememberDevice = true;
    });
  }

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    final bool isDesktop = width >= 900;

    return Scaffold(
      backgroundColor: _obsidian950,
      body: isDesktop ? _buildDesktopLayout() : _buildMobileLayout(),
    );
  }

  Widget _buildDesktopLayout() {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Expanded(flex: 58, child: _buildHeroCarousel()),
        Expanded(flex: 42, child: _buildAuthPanel()),
      ],
    );
  }

  // ==========================================================
  // MOBILE - a distinct light "Staff Sign In" card layout (its own
  // mockup, separate from the dark desktop carousel above) rather than
  // just stacking the desktop panels - a vertical phone screen has no
  // room for a hero carousel and a long form both.
  // ==========================================================

  static const Color _mobileSurface = Color(0xFFFAFAFE);
  static const Color _mobileFieldBg = Color(0xFFF2F1FB);
  static const Color _mobileBorder = Color(0xFFE4E7FE);
  static const Color _mobileOnSurface = Color(0xFF171B2B);
  static const Color _mobileLabel = Color(0xFF464555);
  static const Color _mobileSecondary = Color(0xFF5C5E62);
  static const Color _mobileOutlineIcon = Color(0xFF767586);

  Widget _buildMobileLayout() {
    return Container(
      color: _mobileSurface,
      child: SafeArea(
        child: SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          padding: const EdgeInsets.only(bottom: 24),
          child: Column(
            children: [
              _buildMobileBanner(),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 18),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SizedBox(height: 18),
                    _buildMobileRoleSelector(),
                    const SizedBox(height: 16),
                    _buildMobileAuthCard(),
                  ],
                ),
              ),
              const SizedBox(height: 26),
              _buildMobileFooter(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildMobileBanner() {
    return Container(
      width: double.infinity,
      height: 208,
      decoration: BoxDecoration(
        color: _obsidian900,
        borderRadius: const BorderRadius.vertical(bottom: Radius.circular(32)),
      ),
      clipBehavior: Clip.antiAlias,
      child: Stack(
        fit: StackFit.expand,
        children: [
          Image.asset(_slides[_currentSlide].image, fit: BoxFit.cover),
          DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.bottomCenter,
                end: Alignment.topCenter,
                colors: [
                  _obsidian900.withOpacity(0.95),
                  _obsidian900.withOpacity(0.55),
                  Colors.black.withOpacity(0.2),
                ],
                stops: const [0.0, 0.6, 1.0],
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(22),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.end,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.restaurant_menu, color: _brand400, size: 18),
                    const SizedBox(width: 6),
                    Text(
                      "MULTIPRO RMS",
                      style: TextStyle(
                        color: _brand400,
                        fontSize: 11,
                        fontWeight: FontWeight.bold,
                        letterSpacing: .8,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                const Text(
                  "Staff Sign In",
                  style: TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 2),
                Text(
                  "Select role and verify passcode to start shift",
                  style: TextStyle(color: Colors.white.withOpacity(0.7), fontSize: 12.5, fontWeight: FontWeight.w500),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  String _roleFloorTag(String role) {
    switch (role) {
      case "Chef":
        return "Kitchen KDS";
      case "Cashier":
        return "Counter Cashier";
      case "Admin":
        return "Manager Oversight";
      default:
        return "Waiter Floor";
    }
  }

  Widget _buildMobileRoleSelector() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              "STATION ROLE",
              style: TextStyle(color: _mobileSecondary, fontSize: 11, fontWeight: FontWeight.bold, letterSpacing: .6),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
              decoration: BoxDecoration(
                color: _brand500.withOpacity(0.12),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(
                _roleFloorTag(selectedRole),
                style: TextStyle(color: _brand500, fontSize: 11.5, fontWeight: FontWeight.w600),
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        Row(
          children: roles.map((role) {
            final selected = role == selectedRole;

            return Expanded(
              child: Padding(
                padding: EdgeInsets.only(right: role == roles.last ? 0 : 8),
                child: InkWell(
                  borderRadius: BorderRadius.circular(16),
                  onTap: () => setState(() => selectedRole = role),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 150),
                    padding: const EdgeInsets.symmetric(vertical: 10),
                    decoration: BoxDecoration(
                      color: selected ? _brand500 : Colors.white,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: selected ? _brand500 : _mobileBorder),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.04),
                          blurRadius: 3,
                          offset: const Offset(0, 1),
                        ),
                      ],
                    ),
                    child: Column(
                      children: [
                        Icon(
                          _roleIcon(role),
                          size: 20,
                          color: selected ? Colors.white : _mobileSecondary,
                        ),
                        const SizedBox(height: 4),
                        Text(
                          _roleLabel(role),
                          style: TextStyle(
                            color: selected ? Colors.white : _mobileSecondary,
                            fontSize: 11.5,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            );
          }).toList(),
        ),
      ],
    );
  }

  Widget _buildMobileAuthCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: _mobileBorder.withOpacity(0.8)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildMobileFieldLabel("Username"),
          const SizedBox(height: 6),
          _buildMobileField(
            controller: usernameController,
            hint: "e.g. w1",
            icon: Icons.badge_outlined,
          ),

          const SizedBox(height: 14),

          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _buildMobileFieldLabel("Password"),
              InkWell(
                onTap: () {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text("Contact your Admin to reset your password.")),
                  );
                },
                child: Text(
                  "Forgot?",
                  style: TextStyle(color: _brand500, fontSize: 12, fontWeight: FontWeight.w600),
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          _buildMobileField(
            controller: passwordController,
            hint: "••••••••",
            icon: Icons.lock_outline,
            obscure: _obscurePassword,
            suffix: IconButton(
              onPressed: () => setState(() => _obscurePassword = !_obscurePassword),
              icon: Icon(
                _obscurePassword ? Icons.visibility_outlined : Icons.visibility_off_outlined,
                color: _mobileOutlineIcon,
                size: 19,
              ),
            ),
          ),

          const SizedBox(height: 14),

          _buildMobileFieldLabel("Restaurant Code"),
          const SizedBox(height: 6),
          _buildMobileField(
            controller: restaurantCodeController,
            hint: "e.g. bistro-92",
            icon: Icons.storefront_outlined,
          ),

          const SizedBox(height: 10),

          InkWell(
            onTap: () => setState(() => _rememberDevice = !_rememberDevice),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                SizedBox(
                  width: 20,
                  height: 20,
                  child: Checkbox(
                    value: _rememberDevice,
                    activeColor: _brand500,
                    side: BorderSide(color: _mobileOutlineIcon.withOpacity(0.5)),
                    onChanged: (value) => setState(() => _rememberDevice = value ?? true),
                  ),
                ),
                const SizedBox(width: 8),
                Text(
                  "Remember station on this device",
                  style: TextStyle(color: _mobileLabel, fontSize: 12, fontWeight: FontWeight.w500),
                ),
              ],
            ),
          ),

          const SizedBox(height: 14),

          _buildSignInButton(),
        ],
      ),
    );
  }

  Widget _buildMobileFieldLabel(String label) {
    return Text(
      label,
      style: TextStyle(color: _mobileLabel, fontSize: 10.5, fontWeight: FontWeight.bold, letterSpacing: .5),
    );
  }

  Widget _buildMobileField({
    required TextEditingController controller,
    required String hint,
    required IconData icon,
    bool obscure = false,
    Widget? suffix,
  }) {
    return TextField(
      controller: controller,
      obscureText: obscure,
      style: TextStyle(color: _mobileOnSurface, fontSize: 13.5, fontWeight: FontWeight.w500),
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: TextStyle(color: _mobileOutlineIcon.withOpacity(0.7)),
        prefixIcon: Icon(icon, color: _mobileOutlineIcon, size: 20),
        suffixIcon: suffix,
        filled: true,
        fillColor: _mobileFieldBg,
        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide.none,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide.none,
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide(color: _brand500, width: 1.5),
        ),
      ),
    );
  }

  Widget _buildMobileFooter() {
    return GestureDetector(
      onDoubleTap: _promptCreateRestaurant,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(10),
            child: Image.asset(_logoImage, width: 34, height: 34, fit: BoxFit.cover),
          ),
          const SizedBox(width: 10),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    "MultiPro RMS",
                    style: TextStyle(color: _mobileOnSurface, fontSize: 13.5, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(width: 6),
                  Container(
                    width: 7,
                    height: 7,
                    decoration: const BoxDecoration(color: Colors.greenAccent, shape: BoxShape.circle),
                  ),
                ],
              ),
              Text(
                "POS & Floor Management",
                style: TextStyle(color: _mobileSecondary, fontSize: 11),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // ==========================================================
  // LEFT - HERO SHOWCASE CAROUSEL
  // ==========================================================

  Widget _buildHeroCarousel() {
    final slide = _slides[_currentSlide];

    return Container(
      color: _obsidian950,
      child: Stack(
        fit: StackFit.expand,
        children: [
          for (int i = 0; i < _slides.length; i++)
            AnimatedOpacity(
              duration: const Duration(milliseconds: 700),
              curve: Curves.easeInOut,
              opacity: _currentSlide == i ? 1 : 0,
              child: Image.asset(_slides[i].image, fit: BoxFit.cover),
            ),

          // Vignette overlays
          DecoratedBox(
            decoration: BoxDecoration(
              gradient: RadialGradient(
                center: const Alignment(-0.4, -0.4),
                radius: 1.1,
                colors: [
                  _brand500.withOpacity(0.12),
                  Colors.transparent,
                ],
              ),
            ),
          ),
          DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  _obsidian950.withOpacity(0.3),
                  _obsidian950.withOpacity(0.55),
                  _obsidian950,
                ],
                stops: const [0.0, 0.55, 1.0],
              ),
            ),
          ),

          SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(32, 32, 32, 28),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildHeroHeader(),
                  Expanded(
                    child: Align(
                      alignment: Alignment.bottomLeft,
                      child: _buildHeroBody(slide),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    "Designed for tabletop tablets & counter stations",
                    style: TextStyle(color: Colors.white.withOpacity(0.55), fontSize: 12),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHeroHeader() {
    return GestureDetector(
      onDoubleTap: _promptCreateRestaurant,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: Image.asset(_logoImage, width: 44, height: 44, fit: BoxFit.cover),
          ),
          const SizedBox(width: 14),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              RichText(
                text: TextSpan(
                  style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                  children: [
                    const TextSpan(text: "MultiPro ", style: TextStyle(color: Colors.white)),
                    TextSpan(text: "RMS", style: TextStyle(color: _brand500)),
                  ],
                ),
              ),
              Text(
                "Crafted for seamless dining experiences",
                style: TextStyle(color: Colors.white.withOpacity(0.55), fontSize: 11.5),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildHeroBody(_HeroSlide slide) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 560),
          child: AnimatedSwitcher(
            duration: const Duration(milliseconds: 450),
            transitionBuilder: (child, animation) => FadeTransition(
              opacity: animation,
              child: SlideTransition(
                position: Tween<Offset>(
                  begin: const Offset(0.03, 0),
                  end: Offset.zero,
                ).animate(animation),
                child: child,
              ),
            ),
            child: Column(
              key: ValueKey(_currentSlide),
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  slide.headline,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 38,
                    fontWeight: FontWeight.bold,
                    height: 1.15,
                  ),
                ),
                const SizedBox(height: 14),
                SizedBox(
                  width: 440,
                  child: Text(
                    slide.subtitle,
                    style: TextStyle(
                      color: Colors.white.withOpacity(0.75),
                      fontSize: 15,
                      height: 1.5,
                      fontWeight: FontWeight.w300,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),

        const SizedBox(height: 26),

        Row(
          children: [
            Row(
              mainAxisSize: MainAxisSize.min,
              children: List.generate(_slides.length, (i) {
                final active = i == _currentSlide;
                return Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: GestureDetector(
                    onTap: () => _goToSlide(i),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 250),
                      height: 6,
                      width: active ? 32 : 10,
                      decoration: BoxDecoration(
                        color: active ? _brand500 : Colors.white.withOpacity(0.3),
                        borderRadius: BorderRadius.circular(3),
                      ),
                    ),
                  ),
                );
              }),
            ),
            const SizedBox(width: 10),
            _carouselArrow(Icons.chevron_left, () => _goToSlide(_currentSlide - 1)),
            const SizedBox(width: 8),
            _carouselArrow(Icons.chevron_right, () => _goToSlide(_currentSlide + 1)),
          ],
        ),

        const SizedBox(height: 26),

        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            _heroStatCard("FAST ORDERS", "Floor Tables"),
            const SizedBox(width: 10),
            _heroStatCard("LIVE SYNC", "Direct to KDS"),
            const SizedBox(width: 10),
            _heroStatCard("CHECKOUT", "Instant Bills"),
          ],
        ),
      ],
    );
  }

  Widget _carouselArrow(IconData icon, VoidCallback onTap) {
    return InkWell(
      borderRadius: BorderRadius.circular(16),
      onTap: onTap,
      child: Container(
        width: 32,
        height: 32,
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.1),
          shape: BoxShape.circle,
          border: Border.all(color: Colors.white.withOpacity(0.15)),
        ),
        child: Icon(icon, size: 18, color: Colors.white.withOpacity(0.85)),
      ),
    );
  }

  Widget _heroStatCard(String label, String value) {
    return Container(
      width: 112,
      padding: const EdgeInsets.all(11),
      decoration: BoxDecoration(
        color: _obsidian900.withOpacity(0.65),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.white.withOpacity(0.1)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            label,
            style: TextStyle(
              color: Colors.white.withOpacity(0.55),
              fontSize: 9.5,
              fontWeight: FontWeight.w600,
              letterSpacing: .5,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            value,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(color: Colors.white, fontSize: 12.5, fontWeight: FontWeight.bold),
          ),
        ],
      ),
    );
  }

  // ==========================================================
  // RIGHT - AUTH PANEL
  // ==========================================================

  Widget _buildAuthPanel() {
    return Container(
      color: _obsidian900,
      child: Stack(
        children: [
          Positioned(
            top: -90,
            right: -90,
            child: _glowBlob(_brand500.withOpacity(0.10)),
          ),
          Positioned(
            bottom: -90,
            left: -90,
            child: _glowBlob(Colors.indigo.withOpacity(0.10)),
          ),
          Center(
            child: SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 36),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 380),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Text(
                      "Station Login",
                      style: TextStyle(color: Colors.white, fontSize: 27, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 5),
                    Text(
                      "Select your role and enter your staff credentials.",
                      style: TextStyle(color: Colors.white.withOpacity(0.55), fontSize: 13),
                    ),

                    const SizedBox(height: 22),

                    Text(
                      "SELECT STATION ROLE",
                      style: TextStyle(
                        color: Colors.white.withOpacity(0.5),
                        fontSize: 10.5,
                        fontWeight: FontWeight.bold,
                        letterSpacing: .6,
                      ),
                    ),
                    const SizedBox(height: 9),
                    _buildRolePillGrid(),

                    const SizedBox(height: 20),

                    _buildFieldLabel("Staff ID"),
                    const SizedBox(height: 6),
                    _buildField(
                      controller: usernameController,
                      hint: "e.g. w1",
                      icon: Icons.person_outline,
                    ),

                    const SizedBox(height: 15),

                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        _buildFieldLabel("Password"),
                        InkWell(
                          onTap: () {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text("Contact your Admin to reset your password."),
                              ),
                            );
                          },
                          child: Text(
                            "Forgot?",
                            style: TextStyle(color: _brand400, fontSize: 12, fontWeight: FontWeight.w600),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    _buildField(
                      controller: passwordController,
                      hint: "••••••••",
                      icon: Icons.lock_outline,
                      obscure: _obscurePassword,
                      suffix: IconButton(
                        onPressed: () => setState(() => _obscurePassword = !_obscurePassword),
                        icon: Icon(
                          _obscurePassword ? Icons.visibility_outlined : Icons.visibility_off_outlined,
                          color: Colors.white.withOpacity(0.5),
                          size: 19,
                        ),
                      ),
                    ),

                    const SizedBox(height: 15),

                    _buildFieldLabel("Restaurant Code"),
                    const SizedBox(height: 6),
                    _buildField(
                      controller: restaurantCodeController,
                      hint: "e.g. demo003",
                      icon: Icons.storefront_outlined,
                    ),

                    const SizedBox(height: 10),

                    InkWell(
                      onTap: () => setState(() => _rememberDevice = !_rememberDevice),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          SizedBox(
                            width: 20,
                            height: 20,
                            child: Checkbox(
                              value: _rememberDevice,
                              activeColor: _brand500,
                              side: BorderSide(color: Colors.white.withOpacity(0.3)),
                              onChanged: (value) => setState(() => _rememberDevice = value ?? true),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Text(
                            "Remember this device for this shift",
                            style: TextStyle(color: Colors.white.withOpacity(0.55), fontSize: 12),
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 18),

                    _buildSignInButton(),

                    const SizedBox(height: 26),

                    Center(
                      child: Text(
                        "MultiPro RMS © 2026",
                        style: TextStyle(color: Colors.white.withOpacity(0.35), fontSize: 11.5),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _glowBlob(Color color) {
    return IgnorePointer(
      child: Container(
        width: 280,
        height: 280,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: RadialGradient(colors: [color, Colors.transparent]),
        ),
      ),
    );
  }

  Widget _buildFieldLabel(String label) {
    return Text(
      label,
      style: TextStyle(color: Colors.white.withOpacity(0.75), fontSize: 12.5, fontWeight: FontWeight.w600),
    );
  }

  Widget _buildRolePillGrid() {
    return Row(
      children: roles.map((role) {
        final selected = role == selectedRole;

        return Expanded(
          child: Padding(
            padding: EdgeInsets.only(right: role == roles.last ? 0 : 8),
            child: InkWell(
              borderRadius: BorderRadius.circular(12),
              onTap: () => setState(() => selectedRole = role),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 150),
                padding: const EdgeInsets.symmetric(vertical: 10),
                decoration: BoxDecoration(
                  color: selected ? _brand500.withOpacity(0.2) : _obsidian850,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: selected ? _brand500 : Colors.white.withOpacity(0.1),
                  ),
                ),
                child: Column(
                  children: [
                    Icon(
                      _roleIcon(role),
                      size: 19,
                      color: selected ? _brand400 : Colors.white.withOpacity(0.55),
                    ),
                    const SizedBox(height: 5),
                    Text(
                      _roleLabel(role),
                      style: TextStyle(
                        color: selected ? Colors.white : Colors.white.withOpacity(0.7),
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      }).toList(),
    );
  }

  // The mockup labels the kitchen role "Kitchen" - this app's actual role
  // value/backend string is "Chef" (see roles list above), unchanged.
  String _roleLabel(String role) => role == "Chef" ? "Kitchen" : role;

  IconData _roleIcon(String role) {
    switch (role) {
      case "Chef":
        return Icons.local_fire_department_outlined;
      case "Cashier":
        return Icons.point_of_sale_outlined;
      case "Admin":
        return Icons.verified_user_outlined;
      default:
        return Icons.room_service_outlined;
    }
  }

  Widget _buildField({
    required TextEditingController controller,
    required String hint,
    required IconData icon,
    bool obscure = false,
    Widget? suffix,
  }) {
    return TextField(
      controller: controller,
      obscureText: obscure,
      style: const TextStyle(color: Colors.white, fontSize: 13.5),
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: TextStyle(color: Colors.white.withOpacity(0.35)),
        prefixIcon: Icon(icon, color: Colors.white.withOpacity(0.5), size: 19),
        suffixIcon: suffix,
        filled: true,
        fillColor: _obsidian850,
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 15),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: Colors.white.withOpacity(0.1)),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: Colors.white.withOpacity(0.1)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: _brand500, width: 1.5),
        ),
      ),
    );
  }

  Widget _buildSignInButton() {
    return SizedBox(
      width: double.infinity,
      height: 50,
      child: ElevatedButton(
        style: ElevatedButton.styleFrom(
          elevation: 0,
          backgroundColor: _brand500,
          foregroundColor: Colors.white,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        ),
        onPressed: isLoading ? null : _handleLogin,
        child: AnimatedSwitcher(
          duration: const Duration(milliseconds: 250),
          child: isLoading
              ? const SizedBox(
                  key: ValueKey("loading"),
                  height: 22,
                  width: 22,
                  child: CircularProgressIndicator(strokeWidth: 2.5, color: Colors.white),
                )
              : const Row(
                  key: ValueKey("button"),
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      "Sign In",
                      style: TextStyle(fontSize: 14.5, fontWeight: FontWeight.w600),
                    ),
                    SizedBox(width: 8),
                    Icon(Icons.arrow_forward, size: 17),
                  ],
                ),
        ),
      ),
    );
  }

  Future<void> _handleLogin() async {
    setState(() {
      isLoading = true;
    });

    final response = await _authService.login(
      restaurantCode: restaurantCodeController.text.trim(),
      username: usernameController.text.trim(),
      password: passwordController.text.trim(),
      role: selectedRole,
    );

    if (mounted) {
      setState(() {
        isLoading = false;
      });
    }

    if (response["status"] == true) {
      UserSession.setUser(
        id: response["data"]["id"],
        userRole: response["data"]["role"],
        userName: response["data"]["username"],
        restaurantId: response["data"]["restaurantId"],
        restaurantName: response["data"]["restaurantName"],
        restaurantCode: response["data"]["restaurantCode"],
        token: response["data"]["token"],
      );

      ApiClient.setAuthToken(UserSession.token!);
      await SessionManager.saveSession();

      // Every successful login refreshes the saved credentials (or clears
      // them, if the device checkbox is unchecked), so a password/role/
      // restaurant-code change - or opting out of being remembered - takes
      // effect the next time the app is opened.
      if (_rememberDevice) {
        await SessionManager.saveRememberedCredentials(
          username: usernameController.text.trim(),
          password: passwordController.text.trim(),
          restaurantCode: restaurantCodeController.text.trim(),
          role: selectedRole,
        );
      } else {
        await SessionManager.clearRememberedCredentials();
      }

      Widget nextScreen;

      if (selectedRole == "Waiter") {
        nextScreen = const TableDashboardScreen();
      } else if (selectedRole == "Cashier") {
        nextScreen = CashierDashboardScreen();
      } else if (selectedRole == "Chef") {
        nextScreen = const ChefDashboardScreen();
      } else {
        nextScreen = const AdminMenuScreen();
      }

      if (!mounted) return;
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => nextScreen),
      );
    } else {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          behavior: SnackBarBehavior.floating,
          content: Text(response["message"]),
        ),
      );
    }
  }

  // Onboarding a new restaurant isn't a button exposed to every visitor of
  // the login screen anymore - double-tapping the brand header prompts for
  // the operator password instead, then opens the same form. The password is
  // no longer compared to a hardcoded value here; it is sent to the server,
  // which authorizes onboarding against ONBOARDING_SECRET (fix M4 / RMS-016).
  Future<void> _promptCreateRestaurant() async {
    final passwordController = TextEditingController();
    String? errorText;

    final secret = await showDialog<String>(
      context: context,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (dialogContext, setDialogState) {
            return AlertDialog(
              title: const Text("Create Restaurant"),
              content: TextField(
                controller: passwordController,
                obscureText: true,
                autofocus: true,
                keyboardType: TextInputType.number,
                decoration: InputDecoration(
                  labelText: "Password",
                  errorText: errorText,
                ),
                onSubmitted: (_) {
                  if (passwordController.text.isNotEmpty) {
                    Navigator.pop(dialogContext, passwordController.text);
                  } else {
                    setDialogState(() => errorText = "Enter the operator password");
                  }
                },
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(dialogContext),
                  child: const Text("Cancel"),
                ),
                ElevatedButton(
                  onPressed: () {
                    if (passwordController.text.isNotEmpty) {
                      Navigator.pop(dialogContext, passwordController.text);
                    } else {
                      setDialogState(() => errorText = "Enter the operator password");
                    }
                  },
                  child: const Text("Unlock"),
                ),
              ],
            );
          },
        );
      },
    );

    passwordController.dispose();

    if (secret != null && secret.isNotEmpty && mounted) {
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => CreateRestaurantScreen(onboardingSecret: secret),
        ),
      );
    }
  }
}
