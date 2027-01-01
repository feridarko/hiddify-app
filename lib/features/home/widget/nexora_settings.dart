import 'package:hiddify/features/home/widget/nexora_background.dart';
import 'package:go_router/go_router.dart';
import 'package:hiddify/core/model/constants.dart';
import 'package:hiddify/core/router/bottom_sheets/bottom_sheets_notifier.dart';
import 'package:hiddify/utils/utils.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:material_ui/material_ui.dart';

const _purple = Color(0xFF22C8FF);
const _light = Color(0xFF8CEEFF);

class NexoraSettingsPage extends ConsumerWidget {
  const NexoraSettingsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    Widget frame(Widget child) => Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0x6622C8FF)),
        gradient: const LinearGradient(colors: [Color(0xFF07142A), Color(0xFF020813)]),
        boxShadow: const [BoxShadow(color: Color(0x3322C8FF), blurRadius: 16)],
      ),
      child: Material(type: MaterialType.transparency, child: child),
    );

    Widget item(IconData icon, String title, VoidCallback onTap, [String? sub]) => frame(
      ListTile(
        minTileHeight: 68,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
        leading: Icon(icon, color: _light, size: 30),
        title: Text(title, style: const TextStyle(fontWeight: FontWeight.w700)),
        subtitle: sub == null ? null : Text(sub, textDirection: TextDirection.ltr, textAlign: TextAlign.right, style: const TextStyle(color: _light)),
        trailing: const Icon(Icons.chevron_right_rounded),
        onTap: onTap,
      ),
    );

    Widget sub(String title, String route) => ListTile(
      title: Text(title),
      trailing: const Icon(Icons.chevron_right_rounded, size: 20),
      onTap: () => context.goNamed(route),
    );

    return Directionality(
      textDirection: TextDirection.rtl,
      child: NexoraScaffold(
        appBar: AppBar(title: const Text('تنظیمات')),
        body: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            frame(
              ExpansionTile(
                shape: const Border(),
                collapsedShape: const Border(),
                minTileHeight: 68,
                leading: const Icon(Icons.wifi_rounded, color: _light, size: 30),
                title: const Text('تنظیمات اتصال', style: TextStyle(fontWeight: FontWeight.w700)),
                iconColor: _purple,
                children: [
                  sub('انتخاب خودکار سرور', 'autoSelect'),
                  sub('مسیریابی', 'routingOptions'),
                  sub('DNS', 'dnsOptions'),
                  sub('ورودی', 'inboundOptions'),
                  sub('ترفندهای TLS', 'tlsTricks'),
                  sub('کیل سوییچ', 'killSwitchOptions'),
                  sub('اطلاعات دستگاه', 'subscriptionOptions'),
                  sub('پیشرفته', 'advanced'),
                ],
              ),
            ),
            item(Icons.layers_rounded, 'مدیریت پروفایل‌ها', () => ref.read(bottomSheetsNotifierProvider.notifier).showProfilesOverview()),
            item(Icons.palette_rounded, 'تنظیمات ظاهری و عمومی', () => context.goNamed('general')),
            item(Icons.description_rounded, 'گزارش‌ها', () => context.goNamed('logs')),
            item(Icons.info_rounded, 'درباره برنامه', () => context.goNamed('about')),
            item(
              Icons.send_rounded,
              'پشتیبانی تلگرام',
              () => UriUtils.tryLaunchAppOrWeb(
                Uri.parse(Constants.telegramChannelAppUrl),
                Uri.parse(Constants.telegramChannelUrl),
              ),
              '@iferioi',
            ),
          ],
        ),
      ),
    );
  }
}
