import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../config/route_config.dart';
import '../../config/theme_config.dart';
import '../../models/user_model.dart';
import '../../providers/auth_provider.dart';
import '../../providers/language_provider.dart';
import '../../widgets/language_toggle_chip.dart';

/// Initial splash screen that restores the saved JWT session and routes by role.
class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _bootstrapSession());
  }

  Future<void> _bootstrapSession() async {
    final auth = context.read<AuthProvider>();
    final loggedIn = await auth.tryAutoLogin();
    if (!mounted) return;

    if (!loggedIn || auth.user == null) {
      Navigator.of(context).pushReplacementNamed(RouteConfig.login);
      return;
    }

    Navigator.of(context).pushReplacementNamed(routeForRole(auth.user!.role));
  }

  @override
  Widget build(BuildContext context) {
    final lang = context.watch<LanguageProvider>();

    return Scaffold(
      backgroundColor: ThemeConfig.background,
      body: SafeArea(
        child: Stack(
          children: [
            const Positioned(
              top: 12,
              right: 16,
              child: LanguageToggleChip(),
            ),
            Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 76,
                    height: 76,
                    decoration: BoxDecoration(
                      color: ThemeConfig.primaryEmerald,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: const Icon(
                      Icons.home_work_rounded,
                      color: Colors.white,
                      size: 40,
                    ),
                  ),
                  const SizedBox(height: 18),
                  Text(
                    lang.t('app_name'),
                    style: const TextStyle(
                      fontSize: 28,
                      fontWeight: FontWeight.w800,
                      color: ThemeConfig.textDark,
                      letterSpacing: -0.5,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    lang.t('splash_tagline'),
                    style: const TextStyle(
                      fontSize: 14,
                      color: ThemeConfig.textMuted,
                    ),
                  ),
                  const SizedBox(height: 28),
                  const SizedBox(
                    width: 26,
                    height: 26,
                    child: CircularProgressIndicator(
                      strokeWidth: 2.6,
                      color: ThemeConfig.primaryEmerald,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Maps a [UserRole] to its dedicated home shell route.
String routeForRole(UserRole role) {
  switch (role) {
    case UserRole.renter:
      return RouteConfig.userHome;
    case UserRole.landlord:
      return RouteConfig.landlordHome;
    case UserRole.admin:
      return RouteConfig.adminHome;
  }
}
