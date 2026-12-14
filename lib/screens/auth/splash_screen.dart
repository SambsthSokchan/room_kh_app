import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../config/route_config.dart';
import '../../config/theme_config.dart';
import '../../models/user_model.dart';
import '../../providers/auth_provider.dart';
import '../../providers/language_provider.dart';
import '../../utils/constants.dart';
import '../../widgets/custom_button.dart';
import '../../widgets/language_toggle_chip.dart';

/// Initial splash & welcome screen that restores any saved JWT session
/// or presents Sign In / Create Account actions matching the Stitch design.
class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  bool _checkingSession = true;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _bootstrapSession());
  }

  Future<void> _bootstrapSession() async {
    final auth = context.read<AuthProvider>();
    final loggedIn = await auth.tryAutoLogin();
    if (!mounted) return;

    if (loggedIn && auth.user != null) {
      Navigator.of(context).pushReplacementNamed(routeForRole(auth.user!.role));
      return;
    }

    setState(() => _checkingSession = false);
  }

  @override
  Widget build(BuildContext context) {
    final lang = context.watch<LanguageProvider>();

    return Scaffold(
      backgroundColor: ThemeConfig.background,
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(
              maxWidth: AppConstants.maxAuthCardWidth,
            ),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
              child: Column(
                children: [
                  const Align(
                    alignment: Alignment.centerRight,
                    child: LanguageToggleChip(),
                  ),
                  const Spacer(),
                  const _RoomKhBadgeLogo(size: 88),
                  const SizedBox(height: 20),
                  Text(
                    lang.t('app_name'),
                    style: const TextStyle(
                      fontSize: 30,
                      fontWeight: FontWeight.w800,
                      color: ThemeConfig.textDark,
                      letterSpacing: -0.5,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: Text(
                      lang.t('splash_tagline'),
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontSize: 15,
                        height: 1.5,
                        color: ThemeConfig.textMuted,
                      ),
                    ),
                  ),
                  const Spacer(),
                  if (_checkingSession) ...[
                    const SizedBox(
                      width: 28,
                      height: 28,
                      child: CircularProgressIndicator(
                        strokeWidth: 2.6,
                        color: ThemeConfig.primaryEmerald,
                      ),
                    ),
                    const SizedBox(height: 48),
                  ] else ...[
                    CustomButton(
                      label: lang.t('sign_in'),
                      onPressed: () =>
                          Navigator.of(context).pushNamed(RouteConfig.login),
                    ),
                    const SizedBox(height: 12),
                    SizedBox(
                      width: double.infinity,
                      height: 48,
                      child: OutlinedButton(
                        onPressed: () => Navigator.of(context)
                            .pushNamed(RouteConfig.register),
                        style: OutlinedButton.styleFrom(
                          backgroundColor: ThemeConfig.surfaceCard,
                          foregroundColor: ThemeConfig.primaryEmerald,
                          side: const BorderSide(
                            color: ThemeConfig.border,
                            width: 1.2,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        child: Text(
                          lang.t('create_account'),
                          style: const TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 18),
                    Text(
                      lang.t('splash_trusted'),
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontSize: 12.5,
                        color: ThemeConfig.textMuted,
                      ),
                    ),
                    const SizedBox(height: 8),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Emerald rounded-square brand mark with pin + house and verified badge.
class _RoomKhBadgeLogo extends StatelessWidget {
  final double size;

  const _RoomKhBadgeLogo({required this.size});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size + 8,
      height: size + 8,
      child: Stack(
        clipBehavior: Clip.none,
        alignment: Alignment.center,
        children: [
          Container(
            width: size,
            height: size,
            decoration: BoxDecoration(
              color: ThemeConfig.primaryEmerald,
              borderRadius: BorderRadius.circular(22),
              boxShadow: [
                BoxShadow(
                  color: ThemeConfig.primaryEmerald.withValues(alpha: 0.22),
                  blurRadius: 18,
                  offset: const Offset(0, 8),
                ),
              ],
            ),
            child: Stack(
              alignment: Alignment.center,
              children: [
                Icon(
                  Icons.location_on_rounded,
                  color: Colors.white,
                  size: size * 0.56,
                ),
                Positioned(
                  top: size * 0.29,
                  child: Icon(
                    Icons.home_rounded,
                    color: ThemeConfig.primaryEmerald,
                    size: size * 0.22,
                  ),
                ),
              ],
            ),
          ),
          Positioned(
            right: 0,
            bottom: 0,
            child: Container(
              width: 26,
              height: 26,
              decoration: BoxDecoration(
                color: Colors.white,
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.08),
                    blurRadius: 6,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: const Icon(
                Icons.verified_rounded,
                color: ThemeConfig.primaryEmerald,
                size: 18,
              ),
            ),
          ),
        ],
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
