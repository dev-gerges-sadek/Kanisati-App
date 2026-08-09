import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../settings/presentation/bloc/settings_bloc.dart';
import '../../../home/presentation/screens/home_screen.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});
  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with TickerProviderStateMixin {
  late final AnimationController _icon = AnimationController(
      vsync: this, duration: const Duration(milliseconds: 1000));
  late final AnimationController _text = AnimationController(
      vsync: this, duration: const Duration(milliseconds: 700));
  late final Animation<double> _iconScale =
      CurvedAnimation(parent: _icon, curve: Curves.elasticOut);
  late final Animation<double> _textFade =
      CurvedAnimation(parent: _text, curve: Curves.easeIn);

  @override
  void initState() {
    super.initState();
    _run();
  }

  Future<void> _run() async {
    await Future.delayed(const Duration(milliseconds: 200));
    _icon.forward();
    await Future.delayed(const Duration(milliseconds: 600));
    _text.forward();
    await Future.delayed(const Duration(milliseconds: 1500));
    if (mounted) {
      Navigator.of(context).pushReplacement(
        PageRouteBuilder(
          pageBuilder: (_, __, ___) => const HomeScreen(),
          transitionDuration: const Duration(milliseconds: 500),
          transitionsBuilder: (_, a, __, child) =>
              FadeTransition(opacity: a, child: child),
        ),
      );
    }
  }

  @override
  void dispose() {
    _icon.dispose();
    _text.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = context.watch<SettingsBloc>().state.isDark;
    final isArabic = context.watch<SettingsBloc>().state.isArabic;

    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: isDark
                ? [const Color(0xFF0F1F3D), const Color(0xFF1A2D4F)]
                : [AppColors.primaryBlue, AppColors.lightBlue],
          ),
        ),
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // Icon
              ScaleTransition(
                scale: _iconScale,
                child: Container(
                  width: 110, height: 110,
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.12),
                    shape: BoxShape.circle,
                    border: Border.all(
                        color: AppColors.primaryGold, width: 2),
                  ),
                  child: const Icon(Icons.church_rounded,
                      size: 58, color: AppColors.primaryGold),
                ),
              ),
              const SizedBox(height: 28),
              // Text
              FadeTransition(
                opacity: _textFade,
                child: Column(children: [
                  Text(
                    isArabic ? 'كنيستي' : 'Kanisati',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: isArabic ? 42 : 40,
                      fontWeight: FontWeight.bold,
                      fontFamily: isArabic ? 'Amiri' : 'Cairo',
                      letterSpacing: isArabic ? 1 : 3,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    isArabic
                        ? 'اكتشف أقرب كنيسة ليك'
                        : 'Discover the Nearest Church',
                    style: TextStyle(
                        color: Colors.white.withOpacity(0.75),
                        fontSize: 14),
                  ),
                  const SizedBox(height: 10),
                  Container(
                      width: 50, height: 2,
                      color: AppColors.primaryGold),
                ]),
              ),
              const SizedBox(height: 60),
              FadeTransition(
                opacity: _textFade,
                child: SizedBox(
                  width: 22, height: 22,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: AppColors.primaryGold.withOpacity(0.7),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
