import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:opennutritracker/core/utils/navigation_options.dart';

class SplashScreen extends StatefulWidget {
  final bool userInitialized;
  const SplashScreen({super.key, required this.userInitialized});
  @override
  State<SplashScreen> createState() => _SplashScreenState();
}
class _SplashScreenState extends State<SplashScreen> with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  Timer? _timer;
  @override
  void initState() {
    super.initState();
    _controller = AnimationController(vsync: this, duration: const Duration(milliseconds: 850));
    final reduced = WidgetsBinding.instance.platformDispatcher.accessibilityFeatures.disableAnimations;
    if (reduced) {
      _controller.value = 1;
    } else {
      _controller.forward();
    }
    _timer = Timer(Duration(milliseconds: reduced ? 250 : 1300), () {
      if (!mounted) return;
      Navigator.of(context).pushReplacementNamed(widget.userInitialized
          ? NavigationOptions.mainRoute : NavigationOptions.onboardingRoute);
    });
  }
  @override
  void dispose() {
    _timer?.cancel();
    _controller.dispose();
    super.dispose();
  }
  @override
  Widget build(BuildContext context) {
    final curve = CurvedAnimation(parent: _controller, curve: Curves.easeOutCubic);
    return Scaffold(
      body: Center(
        child: FadeTransition(
          opacity: curve,
          child: ScaleTransition(
            scale: Tween<double>(begin: .86, end: 1).animate(curve),
            child: Column(mainAxisSize: MainAxisSize.min, children: [
              SvgPicture.asset('assets/icon/sehah_mark.svg', width: 120, height: 120),
              const SizedBox(height: 20),
              Text('sehah', style: Theme.of(context).textTheme.displaySmall?.copyWith(
                fontWeight: FontWeight.w800, letterSpacing: -1.6)),
              const SizedBox(height: 6),
              Text('صحة', style: Theme.of(context).textTheme.titleMedium),
            ]),
          ),
        ),
      ),
    );
  }
}
