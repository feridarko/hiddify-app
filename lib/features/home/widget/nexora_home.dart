import 'dart:math' as math;

import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:go_router/go_router.dart';
import 'package:hiddify/core/model/constants.dart';
import 'package:hiddify/core/router/bottom_sheets/bottom_sheets_notifier.dart';
import 'package:hiddify/core/router/dialog/dialog_notifier.dart';
import 'package:hiddify/features/connection/model/connection_status.dart';
import 'package:hiddify/features/connection/notifier/connection_notifier.dart';
import 'package:hiddify/features/home/widget/nexora_background.dart';
import 'package:hiddify/features/home/widget/nexora_screens.dart';
import 'package:hiddify/features/profile/notifier/active_profile_notifier.dart';
import 'package:hiddify/features/proxy/active/active_proxy_notifier.dart';
import 'package:hiddify/features/stats/notifier/stats_notifier.dart';
import 'package:hiddify/utils/utils.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:material_ui/material_ui.dart';

const _blue = Color(0xFF22C8FF);
const _deep = Color(0xFF1660FF);
const _muted = Color(0xFFA9BCD8);
const _upload = Color(0xFFA45CFF);

BoxDecoration _box([double radius = 20]) => BoxDecoration(
  borderRadius: BorderRadius.circular(radius),
  border: Border.all(color: const Color(0xFF1769C9)),
  gradient: const LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [Color(0xF207142A), Color(0xF2020813)],
  ),
  boxShadow: const [BoxShadow(color: Color(0x331E90FF), blurRadius: 12)],
);

Widget _tile({required Widget child, VoidCallback? onTap, double radius = 20}) => DecoratedBox(
  decoration: _box(radius),
  child: Material(
    color: Colors.transparent,
    child: InkWell(borderRadius: BorderRadius.circular(radius), onTap: onTap, child: child),
  ),
);

void _open(BuildContext context, Widget page) =>
    Navigator.of(context, rootNavigator: true).push(MaterialPageRoute<void>(builder: (_) => page));

class NexoraHome extends HookConsumerWidget {
  const NexoraHome({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final status = ref.watch(connectionNotifierProvider);
    final profile = ref.watch(activeProfileProvider).value;
    final stats = ref.watch(statsNotifierProvider).value;
    final delay = ref.watch(activeProxyNotifierProvider).value?.urlTestDelay ?? 0;
    final pulse = useAnimationController(duration: const Duration(seconds: 4));
    final still = MediaQuery.disableAnimationsOf(context);
    useEffect(() {
      if (still) {
        pulse.stop();
      } else {
        pulse.repeat();
      }
      return null;
    }, [still]);

    final (String title, String accent) = switch (status.value) {
      Connected() => ('Tap to ', 'Disconnect'),
      Connecting() || Waiting() || HotReloading() => ('', 'Connecting…'),
      Disconnecting() => ('', 'Disconnecting…'),
      NoAvailableProxies() => ('No server ', 'response'),
      _ => ('Tap to ', 'Connect'),
    };

    Future<void> tap() async {
      final connection = ref.read(connectionNotifierProvider.notifier);
      if (status.value is Disconnected || status.hasError) {
        final dialogs = ref.read(dialogNotifierProvider.notifier);
        if (profile == null) {
          await dialogs.showNoActiveProfile();
          await ref.read(bottomSheetsNotifierProvider.notifier).showAddProfile();
          return;
        }
        if (!await dialogs.showExperimentalFeatureNotice()) return;
      }
      await connection.toggleConnection();
    }

    void servers() {
      if (status.value is Connected) {
        context.goNamed('proxies');
      } else {
        ref.read(bottomSheetsNotifierProvider.notifier).showProfilesOverview();
      }
    }

    Widget metric(IconData icon, String value, String label, Color color) => Expanded(
      child: Column(
        children: [
          Icon(icon, color: color),
          Text(value, maxLines: 1, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
          Text(label, style: TextStyle(fontSize: 12, color: color)),
        ],
      ),
    );

    Widget feature(IconData icon, String text, VoidCallback? onTap) => Expanded(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 4),
        child: _tile(
          radius: 16,
          onTap: onTap,
          child: SizedBox(
            height: 86,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(icon, color: _blue),
                const SizedBox(height: 8),
                Text(text, textAlign: TextAlign.center, style: const TextStyle(fontSize: 11, height: 1.2)),
              ],
            ),
          ),
        ),
      ),
    );

    return Directionality(
      textDirection: TextDirection.ltr,
      child: NexoraScaffold(
        body: SafeArea(
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Row(
                children: [
                  const SizedBox(width: 48, height: 48, child: CustomPaint(painter: _LogoPainter())),
                  const SizedBox(width: 12),
                  const Column(
                    children: [
                      Text.rich(
                        TextSpan(
                          text: 'NEX',
                          children: [TextSpan(text: 'ORA', style: TextStyle(color: _blue))],
                        ),
                        style: TextStyle(fontSize: 24, fontWeight: FontWeight.w800, letterSpacing: 1),
                      ),
                      Text('V P N', style: TextStyle(fontSize: 11, letterSpacing: 4)),
                    ],
                  ),
                  const Spacer(),
                  IconButton.outlined(
                    tooltip: 'Settings',
                    icon: const Icon(Icons.settings_rounded),
                    onPressed: () => context.goNamed('settings'),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              SizedBox(
                height: 250,
                child: AnimatedBuilder(
                  animation: pulse,
                  builder: (context, child) => CustomPaint(painter: _OrbitPainter(pulse.value), child: child),
                  child: Center(
                    child: Semantics(
                      button: true,
                      label: '$title$accent',
                      child: Container(
                        width: 160,
                        height: 160,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: const Color(0xFF030A18),
                          border: Border.all(color: const Color(0xFF43C8FF), width: 5),
                          boxShadow: const [BoxShadow(color: Color(0xFF0A7CFF), blurRadius: 36, spreadRadius: 2)],
                        ),
                        child: Material(
                          color: Colors.transparent,
                          shape: const CircleBorder(),
                          clipBehavior: Clip.antiAlias,
                          child: InkWell(
                            onTap: status.value is Disconnecting ? null : tap,
                            child: const Icon(Icons.power_settings_new_rounded, size: 72),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              Text.rich(
                TextSpan(text: title, children: [TextSpan(text: accent, style: const TextStyle(color: _blue))]),
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 6),
              const Text(
                'Fast  •  Secure  •  Unlimited',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 12, letterSpacing: 2, color: _muted),
              ),
              const SizedBox(height: 20),
              _tile(
                onTap: servers,
                child: ListTile(
                  leading: const Icon(Icons.dns_rounded, size: 32),
                  title: const Text('Best Server'),
                  subtitle: Text(profile?.name ?? 'Auto Selection', maxLines: 1, overflow: TextOverflow.ellipsis),
                  trailing: const Icon(Icons.chevron_right_rounded),
                ),
              ),
              const SizedBox(height: 14),
              DecoratedBox(
                decoration: _box(),
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  child: Row(
                    children: [
                      metric(Icons.arrow_downward_rounded, stats?.downlink.toInt().speed() ?? '—', 'Download', _blue),
                      metric(Icons.arrow_upward_rounded, stats?.uplink.toInt().speed() ?? '—', 'Upload', _upload),
                      metric(Icons.schedule_rounded, delay > 0 && delay < 65000 ? '$delay ms' : '—', 'Ping', _blue),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 14),
              Row(
                children: [
                  feature(Icons.verified_user_outlined, 'Secure\nConnection', null),
                  feature(Icons.bolt_rounded, 'Ultra Fast', null),
                  feature(Icons.language_rounded, 'Global\nServers', servers),
                  feature(
                    Icons.workspace_premium_rounded,
                    'Premium\nPlan',
                    () => _open(context, const NexoraPremiumPage()),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class NexoraNavBar extends StatelessWidget {
  const NexoraNavBar({super.key, required this.onHome});

  final VoidCallback onHome;

  @override
  Widget build(BuildContext context) => Directionality(
    textDirection: TextDirection.ltr,
    child: NavigationBar(
      backgroundColor: const Color(0xFF030B1A),
      indicatorColor: const Color(0x5522A8FF),
      selectedIndex: 0,
      destinations: const [
        NavigationDestination(icon: Icon(Icons.home_rounded), label: 'Home'),
        NavigationDestination(icon: Icon(Icons.bar_chart_rounded), label: 'Stats'),
        NavigationDestination(icon: Icon(Icons.grid_view_rounded), label: 'Configs'),
        NavigationDestination(icon: Icon(Icons.workspace_premium_rounded), label: 'Premium'),
      ],
      onDestinationSelected: (index) {
        switch (index) {
          case 0:
            onHome();
          case 1:
            _open(context, const NexoraStatsPage());
          case 2:
            _open(context, const NexoraAddPage());
          case 3:
            _open(context, const NexoraPremiumPage());
        }
      },
    ),
  );
}

class NexoraStatsPage extends HookConsumerWidget {
  const NexoraStatsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final stats = ref.watch(statsNotifierProvider).value;
    Widget row(String title, String value, Color color) => Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: _tile(
        child: ListTile(
          title: Text(title),
          trailing: Text(value, style: TextStyle(color: color, fontSize: 15, fontWeight: FontWeight.w700)),
        ),
      ),
    );

    return Directionality(
      textDirection: TextDirection.ltr,
      child: NexoraScaffold(
        appBar: AppBar(title: const Text('Stats')),
        body: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            row('Download speed', stats?.downlink.toInt().speed() ?? '—', _blue),
            row('Upload speed', stats?.uplink.toInt().speed() ?? '—', _upload),
            row('Total received', stats?.downlinkTotal.toInt().size() ?? '—', _blue),
            row('Total sent', stats?.uplinkTotal.toInt().size() ?? '—', _upload),
          ],
        ),
      ),
    );
  }
}

class NexoraPremiumPage extends StatelessWidget {
  const NexoraPremiumPage({super.key});

  @override
  Widget build(BuildContext context) => Directionality(
    textDirection: TextDirection.ltr,
    child: NexoraScaffold(
      appBar: AppBar(title: const Text('Premium')),
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.workspace_premium_rounded, size: 90, color: _blue),
            const Text('Nexora Premium', style: TextStyle(fontSize: 22, fontWeight: FontWeight.w700)),
            const SizedBox(height: 8),
            const Text('Coming soon', style: TextStyle(color: _muted)),
            const SizedBox(height: 24),
            FilledButton(
              style: FilledButton.styleFrom(backgroundColor: _deep, foregroundColor: Colors.white),
              onPressed: () => UriUtils.tryLaunchAppOrWeb(
                Uri.parse(Constants.telegramChannelAppUrl),
                Uri.parse(Constants.telegramChannelUrl),
              ),
              child: const Text('Support'),
            ),
          ],
        ),
      ),
    ),
  );
}

class _LogoPainter extends CustomPainter {
  const _LogoPainter();

  @override
  void paint(Canvas canvas, Size size) {
    canvas.scale(size.width / 52);
    final line = Paint()
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..shader = const LinearGradient(
        begin: Alignment.bottomLeft,
        end: Alignment.topRight,
        colors: [_deep, _blue, Color(0xFFB8F4FF)],
      ).createShader(const Rect.fromLTWH(0, 0, 52, 52));
    final hex = Path()
      ..moveTo(26, 3)
      ..lineTo(46, 14.5)
      ..lineTo(46, 37.5)
      ..lineTo(26, 49)
      ..lineTo(6, 37.5)
      ..lineTo(6, 14.5)
      ..close();
    canvas.drawPath(hex, line..strokeWidth = 2);
    final n = Path()
      ..moveTo(17, 36)
      ..lineTo(17, 17)
      ..lineTo(35, 35)
      ..lineTo(35, 16);
    canvas.drawPath(n, line..strokeWidth = 5.5);
    final orbit = Path()
      ..moveTo(4, 34)
      ..cubicTo(10, 40, 38, 26, 48, 14);
    canvas.drawPath(orbit, line..strokeWidth = 1.5);
    canvas.drawCircle(const Offset(48, 14), 3, Paint()..color = Colors.white);
  }

  @override
  bool shouldRepaint(_LogoPainter oldDelegate) => false;
}

class _OrbitPainter extends CustomPainter {
  _OrbitPainter(this.time);

  final double time;

  @override
  void paint(Canvas canvas, Size size) {
    final center = size.center(Offset.zero);
    final ring = Paint()
      ..style = PaintingStyle.stroke
      ..color = const Color(0xFF16427A);
    canvas.drawCircle(center, 96, ring);
    canvas.drawCircle(center, 108, ring);
    canvas.save();
    canvas.translate(center.dx, center.dy);
    canvas.rotate(-.31);
    const oval = Rect.fromLTRB(-150, -46, 150, 46);
    canvas.drawOval(oval, ring..color = const Color(0xFF1E90FF));
    final angle = time * 2 * math.pi;
    canvas.drawCircle(Offset(150 * math.cos(angle), 46 * math.sin(angle)), 3, Paint()..color = _blue);
    canvas.restore();
  }

  @override
  bool shouldRepaint(_OrbitPainter oldDelegate) => oldDelegate.time != time;
}
