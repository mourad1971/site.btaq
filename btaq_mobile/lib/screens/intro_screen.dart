import 'dart:ui';
import 'package:flutter/material.dart';
import '../services/local_lock_service.dart';
import 'lock_screen.dart';
import 'login_screen.dart';
import 'main_shell.dart';

class IntroScreen extends StatelessWidget {
  final bool loggedIn;
  const IntroScreen({super.key, required this.loggedIn});

  Future<void> _go(BuildContext context) async {
    final dest = loggedIn ? const MainShell() : const LoginScreen();
    final locked = await LocalLockService.isEnabled();
    if (!context.mounted) return;
    Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => locked ? LockScreen(next: dest) : dest));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF07131E),
      body: Stack(
        children: [
          Positioned.fill(child: CustomPaint(painter: _IntroBgPainter())),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
              child: Column(
                children: [
                  Align(
                    alignment: Alignment.topRight,
                    child: OutlinedButton.icon(
                      onPressed: () => _go(context),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: Colors.white70,
                        side: const BorderSide(color: Colors.white24),
                        shape: const StadiumBorder(),
                        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                      ),
                      icon: const Text('Skip', style: TextStyle(fontSize: 13)),
                      label: const Icon(Icons.arrow_forward, size: 15),
                    ),
                  ),
                  const Spacer(flex: 2),
                  Container(
                    width: 68, height: 68,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: const LinearGradient(colors: [Color(0xFFF3E2B3), Color(0xFFB8860B)]),
                      boxShadow: [BoxShadow(color: const Color(0xFFD4AF37).withValues(alpha: 0.35), blurRadius: 18)],
                    ),
                    child: const Center(child: Text('β', style: TextStyle(fontSize: 42, fontWeight: FontWeight.w900, color: Color(0xFF07131E)))),
                  ),
                  const SizedBox(height: 10),
                  RichText(
                    text: const TextSpan(
                      style: TextStyle(fontSize: 40, fontWeight: FontWeight.w900, letterSpacing: 1.5),
                      children: [
                        TextSpan(text: 'β', style: TextStyle(color: Color(0xFFD4AF37))),
                        TextSpan(text: 'TAQ', style: TextStyle(color: Colors.white)),
                        TextSpan(text: '.AI', style: TextStyle(color: Color(0xFF16A34A))),
                      ],
                    ),
                  ),
                  const SizedBox(height: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 5),
                    decoration: BoxDecoration(color: const Color(0xFFD4AF37), borderRadius: BorderRadius.circular(4)),
                    child: const Text('GLOBAL WEALTH & QUANTITATIVE ANALYTICS', style: TextStyle(color: Color(0xFF07131E), fontSize: 10.5, fontWeight: FontWeight.w900, letterSpacing: 0.6)),
                  ),
                  const Spacer(flex: 2),
                  const TraderCockpitOverlay(),
                  const Spacer(flex: 3),
                  ElevatedButton(
                    onPressed: () => _go(context),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF16A34A),
                      foregroundColor: Colors.white,
                      shape: const StadiumBorder(),
                      padding: const EdgeInsets.symmetric(horizontal: 26, vertical: 13),
                    ),
                    child: const Text('Explore βTAQ.AI • www.btaq.ai', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13.5)),
                  ),
                  const SizedBox(height: 18),
                  const Text('GLOBAL WEALTH & MULTI-MARKET TERMINAL', style: TextStyle(color: Color(0xFFD4AF37), fontSize: 10.5, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 3),
                  const Text('Initializing multi-market analytics cockpit...', style: TextStyle(color: Colors.white70, fontSize: 11)),
                  const SizedBox(height: 8),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(4),
                    child: const LinearProgressIndicator(value: 1.0, minHeight: 4, backgroundColor: Colors.white12, valueColor: AlwaysStoppedAnimation(Color(0xFF16A34A))),
                  ),
                  const SizedBox(height: 6),
                  const Text('btaq.ai • 11 MENA & African Exchanges • Institutional Analytics', style: TextStyle(color: Colors.white38, fontSize: 9.5)),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _IntroBgPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final bg = Paint()..shader = const LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [Color(0xFF07131E), Color(0xFF0E2433), Color(0xFF061019)]).createShader(Offset.zero & size);
    canvas.drawRect(Offset.zero & size, bg);
    final grid = Paint()..color = Colors.white.withValues(alpha: 0.04)..strokeWidth = 1;
    for (double x = 0; x < size.width; x += 32) canvas.drawLine(Offset(x, 0), Offset(x, size.height), grid);
    for (double y = 0; y < size.height; y += 32) canvas.drawLine(Offset(0, y), Offset(size.width, y), grid);
    final path = Path()..moveTo(0, size.height * 0.74)..quadraticBezierTo(size.width * 0.35, size.height * 0.62, size.width * 0.6, size.height * 0.67)..quadraticBezierTo(size.width * 0.82, size.height * 0.71, size.width, size.height * 0.56);
    canvas.drawPath(path, Paint()..color = const Color(0xFFD4AF37).withValues(alpha: 0.35)..style = PaintingStyle.stroke..strokeWidth = 2.2);
  }
  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class TraderCockpitOverlay extends StatefulWidget {
  final VoidCallback? onFinished;
  const TraderCockpitOverlay({super.key, this.onFinished});
  @override
  State<TraderCockpitOverlay> createState() => _TraderCockpitOverlayState();
}

class _TraderCockpitOverlayState extends State<TraderCockpitOverlay> with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl;
  bool _done = false;
  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(vsync: this, duration: const Duration(milliseconds: 3000))
      ..forward().whenComplete(() { if (mounted) { setState(() => _done = true); widget.onFinished?.call(); } });
  }
  @override
  void dispose() { _ctrl.dispose(); super.dispose(); }
  @override
  Widget build(BuildContext context) {
    if (_done) return const SizedBox.shrink();
    return IgnorePointer(
      child: AnimatedBuilder(
        animation: _ctrl,
        builder: (context, _) {
          final t = _ctrl.value;
          double opacity = 1.0, spread = 0.0;
          if (t < 0.24) { final p = Curves.easeOutCubic.transform(t / 0.24); opacity = p; spread = 1.0 - p; }
          else if (t > 0.76) { final p = Curves.easeInCubic.transform((t - 0.76) / 0.24); opacity = 1.0 - p; spread = p; }
          final blur = spread * 6.0;
          return Center(
            child: Opacity(
              opacity: opacity.clamp(0.0, 1.0),
              child: Transform.scale(
                scale: 1.0 + (spread * 0.08),
                child: ImageFiltered(
                  imageFilter: ImageFilter.blur(sigmaX: blur, sigmaY: blur),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(16),
                    child: BackdropFilter(
                      filter: ImageFilter.blur(sigmaX: 8, sigmaY: 8),
                      child: Container(
                        margin: const EdgeInsets.symmetric(horizontal: 12),
                        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
                        decoration: BoxDecoration(
                          color: const Color(0xFF132232).withValues(alpha: 0.78),
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(color: Colors.white.withValues(alpha: 0.22)),
                        ),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text('YOUR TRADER COCKPIT', textAlign: TextAlign.center, style: TextStyle(fontSize: 19, fontWeight: FontWeight.w800, letterSpacing: 1.4 + (spread * 10.0), color: const Color(0xFFF3E2B3))),
                            const SizedBox(height: 8),
                            Text('• Ready • Loading Real-Time Data •', textAlign: TextAlign.center, style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w500, letterSpacing: 0.4 + (spread * 3.0), color: const Color(0xFF4ADE80))),
                            const SizedBox(height: 10),
                            const Icon(Icons.explore_outlined, size: 16, color: Color(0xFFE6C875)),
                            const SizedBox(height: 10),
                            Text('Initializing your institutional terminal...', textAlign: TextAlign.center, style: TextStyle(fontSize: 12, letterSpacing: 0.3 + (spread * 2.5), color: Colors.white.withValues(alpha: 0.78))),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
