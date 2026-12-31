import 'package:flutter/material.dart';
import 'app/theme.dart';
import 'core/app_controller.dart';
import 'features/shell/adaptive_shell.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final controller = InroutineController();
  await controller.load();
  runApp(InroutineApp(controller: controller));
}

class InroutineApp extends StatelessWidget {
  final InroutineController controller;

  const InroutineApp({super.key, required this.controller});

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: controller,
      builder: (context, _) {
        return MaterialApp(
          title: 'INROUTINE',
          debugShowCheckedModeBanner: false,
          themeMode: controller.isDarkMode ? ThemeMode.dark : ThemeMode.light,
          theme: InroutineTheme.light(),
          darkTheme: InroutineTheme.dark(),
          home: _SplashGate(controller: controller),
        );
      },
    );
  }
}

class _SplashGate extends StatefulWidget {
  final InroutineController controller;

  const _SplashGate({required this.controller});

  @override
  State<_SplashGate> createState() => _SplashGateState();
}

class _SplashGateState extends State<_SplashGate> {
  bool _fading = false;
  bool _done = false;

  @override
  void initState() {
    super.initState();
    Future.delayed(const Duration(milliseconds: 900), () {
      if (mounted) setState(() => _fading = true);
    });
    Future.delayed(const Duration(milliseconds: 1120), () {
      if (mounted) setState(() => _done = true);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        AdaptiveShell(controller: widget.controller),
        if (!_done)
          Positioned.fill(
            child: IgnorePointer(
              ignoring: _fading,
              child: AnimatedOpacity(
                opacity: _fading ? 0.0 : 1.0,
                duration: const Duration(milliseconds: 220),
                child: ColoredBox(
                  color: const Color(0xFF0A1322),
                  child: Center(
                    child: Image.asset(
                      'assets/splash_logo.png',
                      width: 210,
                      height: 210,
                      fit: BoxFit.contain,
                      errorBuilder: (_, __, ___) => const SizedBox.shrink(),
                    ),
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }
}
