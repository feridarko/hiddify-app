import 'package:hiddify/features/home/widget/nexora_background.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:go_router/go_router.dart';
import 'package:hiddify/features/home/widget/nexora_screens.dart';
import 'package:hiddify/core/router/bottom_sheets/bottom_sheets_notifier.dart';
import 'package:hiddify/core/router/dialog/dialog_notifier.dart';
import 'package:hiddify/features/connection/model/connection_status.dart';
import 'package:hiddify/features/connection/notifier/connection_notifier.dart';
import 'package:hiddify/features/profile/notifier/active_profile_notifier.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:material_ui/material_ui.dart';

const _purple = Color(0xFF2FBF7F);
const _light = Color(0xFF8FE3B8);
const _card = Color(0xCC0C1713);

class NexoraHome extends HookConsumerWidget {
  const NexoraHome({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final status = ref.watch(connectionNotifierProvider);
    final profile = ref.watch(activeProfileProvider).value;
    final pulse = useAnimationController(duration: const Duration(seconds: 3));
    final still = MediaQuery.disableAnimationsOf(context);
    useEffect(() {
      if (still) {
        pulse.stop();
      } else {
        pulse.repeat();
      }
      return null;
    }, [still]);

    final (String label, String action, Color dot) = switch (status.value) {
      Connected() => ('متصل', 'قطع', Colors.greenAccent),
      Connecting() || Waiting() || HotReloading() => ('در حال اتصال…', 'لغو', Colors.amber),
      Disconnecting() => ('در حال قطع…', '…', Colors.amber),
      NoAvailableProxies() => ('سروری پاسخ نمی‌دهد', 'قطع', Colors.redAccent),
      _ => ('آماده اتصال', 'اتصال', Colors.greenAccent),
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

    Widget feature(IconData icon, String text) => Expanded(
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 4),
        padding: const EdgeInsets.symmetric(vertical: 14),
        decoration: BoxDecoration(color: _card, borderRadius: BorderRadius.circular(14)),
        child: Column(
          children: [
            Icon(icon, color: _light),
            const SizedBox(height: 6),
            Text(text, style: const TextStyle(fontSize: 12)),
          ],
        ),
      ),
    );

    return Directionality(
      textDirection: TextDirection.rtl,
      child: NexoraScaffold(
        body: DecoratedBox(
          decoration: const BoxDecoration(
            image: DecorationImage(
              image: AssetImage('assets/images/world_map.png'),
              alignment: Alignment(0, -.6),
              opacity: .35,
              colorFilter: ColorFilter.mode(_purple, BlendMode.srcIn),
            ),
          ),
          child: SafeArea(
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                Row(
                  children: [
                    IconButton(
                      tooltip: 'تنظیمات',
                      icon: const Icon(Icons.menu_rounded, color: _light, size: 30),
                      onPressed: () => context.goNamed('settings'),
                    ),
                    const Expanded(
                      child: Column(
                        children: [
                          Text('NEXORA', style: TextStyle(fontSize: 26, fontWeight: FontWeight.w800, letterSpacing: 2)),
                          Text('V P N', style: TextStyle(fontSize: 11, letterSpacing: 4)),
                        ],
                      ),
                    ),
                    IconButton(
                      tooltip: 'پروفایل‌ها',
                      icon: const Icon(Icons.workspace_premium_rounded, size: 30),
                      onPressed: () => ref.read(bottomSheetsNotifierProvider.notifier).showProfilesOverview(),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Image.asset('assets/images/nexora_logo.png', height: 110),
                const SizedBox(height: 20),
                Center(
                  child: AnimatedBuilder(
                    animation: pulse,
                    builder: (context, child) {
                      final wave = 1 - (2 * pulse.value - 1).abs();
                      return Container(
                        width: 210,
                        height: 210,
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          gradient: SweepGradient(
                            colors: const [_purple, _light, _purple, Color(0xFF0E4A32), _purple],
                            transform: GradientRotation(pulse.value * 6.28318),
                          ),
                          boxShadow: [
                            BoxShadow(color: _purple, blurRadius: 24 + 36 * wave, spreadRadius: 2 + 8 * wave),
                          ],
                        ),
                        child: child,
                      );
                    },
                    child: Material(
                      color: const Color(0xFF07100C),
                      shape: const CircleBorder(),
                      clipBehavior: Clip.antiAlias,
                      child: InkWell(
                        onTap: status.value is Disconnecting ? null : tap,
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const Icon(Icons.power_settings_new_rounded, size: 70),
                            Text(action, style: const TextStyle(fontSize: 18)),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 32),
                Center(
                  child: Chip(
                    avatar: Icon(Icons.circle, color: dot, size: 16),
                    label: Text(label),
                  ),
                ),
                const SizedBox(height: 16),
                Card(
                  color: _card,
                  child: ListTile(
                    leading: const Icon(Icons.public_rounded, color: _light),
                    title: Text(profile?.name ?? 'هنوز کانفیگی اضافه نشده'),
                    subtitle: const Text('سرور انتخاب‌شده'),
                    trailing: const Icon(Icons.chevron_right_rounded, color: _light),
                    onTap: () {
                      if (status.value is Connected) {
                        context.goNamed('proxies');
                      } else {
                        ref.read(bottomSheetsNotifierProvider.notifier).showProfilesOverview();
                      }
                    },
                  ),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    feature(Icons.bolt_rounded, 'سرعت بالا'),
                    feature(Icons.shield_outlined, 'امن و پایدار'),
                    feature(Icons.all_inclusive_rounded, 'بدون محدودیت'),
                  ],
                ),
                const SizedBox(height: 16),
                FilledButton.icon(
                  style: FilledButton.styleFrom(
                    backgroundColor: _purple,
                    foregroundColor: const Color(0xFF03130C),
                    minimumSize: const Size.fromHeight(56),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                  ),
                  icon: const Icon(Icons.add_rounded),
                  label: const Text('افزودن کانفیگ'),
                  onPressed: () => Navigator.of(context, rootNavigator: true).push(
                    MaterialPageRoute<void>(builder: (_) => const NexoraAddPage()),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
