import 'package:hiddify/features/proxy/model/proxy_entity.dart';
import 'package:hiddify/features/proxy/overview/proxies_overview_notifier.dart';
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

const _purple = Color(0xFFE93560);
const _light = Color(0xFFFF8FAB);
const _card = Color(0xCC17171D);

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
      _ => ('محافظت نشده', 'اتصال', Colors.orange),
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
              opacity: .25,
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
                        width: 220,
                        height: 220,
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: const Color(0xFF17171D),
                          border: Border.all(color: _purple.withValues(alpha: .35 + .35 * wave), width: 3),
                          boxShadow: [
                            BoxShadow(color: _purple.withValues(alpha: .35), blurRadius: 30 + 30 * wave),
                          ],
                        ),
                        child: child,
                      );
                    },
                    child: Material(
                      color: status.value is Connected ? const Color(0xFF1F9D74) : _purple,
                      shape: const CircleBorder(),
                      clipBehavior: Clip.antiAlias,
                      child: InkWell(
                        onTap: status.value is Disconnecting ? null : tap,
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const Icon(Icons.power_settings_new_rounded, size: 70, color: Colors.white),
                            Text(action, style: const TextStyle(fontSize: 18, color: Colors.white)),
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
                const _QuickServers(),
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
                    foregroundColor: const Color(0xFFFFFFFF),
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

/// Quick picks from the core's main group; shown only while the core runs.
class _QuickServers extends ConsumerWidget {
  const _QuickServers();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (!ref.watch(serviceRunningProvider)) return const SizedBox.shrink();
    final group = ref.watch(proxiesOverviewNotifierProvider).value;
    if (group == null) return const SizedBox.shrink();

    final auto = group.items.where((e) => e.tag == lowestGroupTag);
    final servers = group.items.where((e) => !e.isGroup && e.urlTestDelay > 0 && e.urlTestDelay < 65000).toList()
      ..sort((a, b) => a.urlTestDelay.compareTo(b.urlTestDelay));

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: [
          for (final item in [...auto, ...servers.take(6)])
            Padding(
              padding: const EdgeInsetsDirectional.only(end: 8),
              child: ChoiceChip(
                selected: group.selected == item.tag,
                label: Text(item.tag == lowestGroupTag ? 'بهترین' : '${item.name}  ${item.urlTestDelay} ms'),
                onSelected: (_) =>
                    ref.read(proxiesOverviewNotifierProvider.notifier).changeProxy(group.tag, item.tag),
              ),
            ),
        ],
      ),
    );
  }
}
