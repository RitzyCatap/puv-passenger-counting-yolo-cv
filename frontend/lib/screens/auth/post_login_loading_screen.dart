import 'dart:async';

import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../constants/app_colors.dart';
import '../../services/session_manager.dart';
import '../../widgets/brand_logo.dart';

class PostLoginLoadingScreen extends StatefulWidget {
  const PostLoginLoadingScreen({super.key});

  @override
  State<PostLoginLoadingScreen> createState() =>
      _PostLoginLoadingScreenState();
}

class _PostLoginLoadingScreenState extends State<PostLoginLoadingScreen>
    with SingleTickerProviderStateMixin {
  static const List<String> _messages = [
    'Preparing your workspace...',
    'Loading your dashboard...',
    'Almost ready...',
  ];

  final SessionManager _session = SessionManager.instance;

  late final AnimationController _pulseController;
  Timer? _messageTimer;
  Timer? _navigationTimer;
  int _messageIndex = 0;

  @override
  void initState() {
    super.initState();

    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1100),
    )..repeat(reverse: true);

    _messageTimer = Timer.periodic(
      const Duration(milliseconds: 650),
      (_) {
        if (!mounted) return;
        setState(() {
          _messageIndex = (_messageIndex + 1) % _messages.length;
        });
      },
    );

    // A short branded transition after authentication has succeeded.
    // The session is already established; this does not simulate an API call.
    _navigationTimer = Timer(
      const Duration(milliseconds: 1950),
      _openDashboard,
    );
  }

  void _openDashboard() {
    if (!mounted) return;

    if (!_session.isAuthenticated) {
      context.go('/login');
      return;
    }

    if (_session.isAdmin) {
      context.go('/dashboard/admin');
    } else if (_session.isOperator) {
      context.go('/dashboard/operator');
    } else {
      context.go('/login');
    }
  }

  @override
  void dispose() {
    _messageTimer?.cancel();
    _navigationTimer?.cancel();
    _pulseController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.primary,
      body: SafeArea(
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(28),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 430),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  ScaleTransition(
                    scale: Tween<double>(begin: 0.96, end: 1.04).animate(
                      CurvedAnimation(
                        parent: _pulseController,
                        curve: Curves.easeInOut,
                      ),
                    ),
                    child: const BrandLogo(
                      darkBackground: true,
                      showTagline: false,
                      size: 76,
                    ),
                  ),
                  const SizedBox(height: 42),
                  const Text(
                    'Welcome to SakaySense',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: AppColors.textLight,
                      fontSize: 23,
                      fontWeight: FontWeight.w700,
                      letterSpacing: -0.4,
                    ),
                  ),
                  const SizedBox(height: 12),
                  const Text(
                    'Login successful. Your session is ready.',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: AppColors.sidebarText,
                      fontSize: 14,
                    ),
                  ),
                  const SizedBox(height: 30),
                  SizedBox(
                    width: 30,
                    height: 30,
                    child: CircularProgressIndicator(
                      strokeWidth: 3,
                      valueColor: const AlwaysStoppedAnimation<Color>(
                        AppColors.accent,
                      ),
                      backgroundColor: AppColors.sidebarHover,
                    ),
                  ),
                  const SizedBox(height: 20),
                  AnimatedSwitcher(
                    duration: const Duration(milliseconds: 300),
                    child: Text(
                      _messages[_messageIndex],
                      key: ValueKey<int>(_messageIndex),
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        color: AppColors.accent,
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  const Text(
                    'Please wait while we prepare your dashboard.',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: AppColors.sidebarText,
                      fontSize: 12,
                      height: 1.5,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
