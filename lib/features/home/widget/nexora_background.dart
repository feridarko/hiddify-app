import 'dart:math' as math;

import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:material_ui/material_ui.dart';

class NexoraScaffold extends HookConsumerWidget {
  const NexoraScaffold({super.key, this.appBar, required this.body});

  final PreferredSizeWidget? appBar;
  final Widget body;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final move = useAnimationController(duration: const Duration(seconds: 12));
    final still = MediaQuery.disableAnimationsOf(context);
    useEffect(() {
      if (still) {
        move.stop();
      } else {
        move.repeat();
      }
      return null;
    }, [still]);
    final theme = Theme.of(context);
    return Stack(
      fit: StackFit.expand,
      children: [
        Image.asset('assets/images/nexora_bg.jpg', fit: BoxFit.cover),
        RepaintBoundary(child: CustomPaint(painter: _SkyPainter(move))),
        Theme(
          data: theme.copyWith(
            appBarTheme: theme.appBarTheme.copyWith(backgroundColor: Colors.transparent),
            cardTheme: theme.cardTheme.copyWith(color: const Color(0xB30C1713)),
          ),
          child: Scaffold(backgroundColor: Colors.transparent, appBar: appBar, body: body),
        ),
      ],
    );
  }
}

/// Twinkling stars and two slow neon waves over the artwork.
class _SkyPainter extends CustomPainter {
  _SkyPainter(this.time) : super(repaint: time);

  final Animation<double> time;

  @override
  void paint(Canvas canvas, Size size) {
    final t = time.value * 2 * math.pi;
    final star = Paint();
    for (var i = 0; i < 45; i++) {
      final alpha = .15 + .7 * (0.5 + 0.5 * math.sin(t * (1 + i % 4) + i));
      star.color = const Color(0xFFCFF5E1).withValues(alpha: alpha);
      canvas.drawCircle(Offset((i * 97.3) % size.width, (i * 211.7) % (size.height * .7)), 1.0 + i % 3 * .5, star);
    }
    for (var w = 0; w < 2; w++) {
      final path = Path();
      for (var x = 0.0; x <= size.width; x += 8) {
        final y = size.height * (.86 + .04 * w) + 16 * math.sin(x / size.width * 7 + t * (w + 1) + w * 2);
        x == 0 ? path.moveTo(x, y) : path.lineTo(x, y);
      }
      canvas.drawPath(
        path,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2
          ..color = const Color(0xFF3FCF8E).withValues(alpha: .5),
      );
    }
  }

  @override
  bool shouldRepaint(_SkyPainter oldDelegate) => false;
}
