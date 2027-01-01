import 'package:hiddify/features/home/widget/nexora_background.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:hiddify/core/router/bottom_sheets/bottom_sheets_notifier.dart';
import 'package:hiddify/features/profile/notifier/profile_notifier.dart';
import 'package:hiddify/features/proxy/overview/proxies_overview_notifier.dart';
import 'package:hiddify/features/proxy/overview/proxies_overview_page.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:material_ui/material_ui.dart';

const _purple = Color(0xFF00D9FF);
const _light = Color(0xFF8CEEFF);
const _card = Color(0xFF080D14);

ButtonStyle _primary() => FilledButton.styleFrom(
  backgroundColor: _purple,
  foregroundColor: const Color(0xFF001018),
  minimumSize: const Size.fromHeight(54),
  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
);

String _flag(String code) => code.length == 2
    ? String.fromCharCodes(code.toUpperCase().codeUnits.map((c) => c + 127397))
    : '🌐';

class NexoraServersPage extends HookConsumerWidget {
  const NexoraServersPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final group = ref.watch(proxiesOverviewNotifierProvider).value;
    final query = useState('');
    final fastOnly = useState(false);
    final notifier = ref.read(proxiesOverviewNotifierProvider.notifier);
    final items = (group?.items ?? []).where((p) {
      if (p.resting) return false;
      if (fastOnly.value && !(p.urlTestDelay > 0 && p.urlTestDelay < 500)) return false;
      return p.tagDisplay.toLowerCase().contains(query.value.toLowerCase());
    }).toList();

    return Directionality(
      textDirection: TextDirection.rtl,
      child: NexoraScaffold(
        appBar: AppBar(
          title: const Text('لیست سرورها'),
          actions: [
            IconButton(
              tooltip: 'حالت پیشرفته',
              icon: const Icon(Icons.tune_rounded),
              onPressed: () => Navigator.of(context).push(
                MaterialPageRoute<void>(builder: (_) => const ProxiesOverviewPage()),
              ),
            ),
          ],
        ),
        body: Column(
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: TextField(
                onChanged: (v) => query.value = v,
                decoration: InputDecoration(
                  hintText: 'جستجو در سرورها...',
                  prefixIcon: const Icon(Icons.search_rounded),
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(16)),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(12),
              child: Row(
                children: [
                  for (final fast in [false, true]) ...[
                    ChoiceChip(
                      label: Text(fast ? 'پرسرعت' : 'همه'),
                      selected: fastOnly.value == fast,
                      selectedColor: _purple,
                      onSelected: (_) => fastOnly.value = fast,
                    ),
                    const SizedBox(width: 8),
                  ],
                ],
              ),
            ),
            Expanded(
              child: group == null
                  ? const Center(child: Text('برای دیدن سرورها ابتدا متصل شوید'))
                  : ListView.builder(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      itemCount: items.length,
                      itemBuilder: (context, i) {
                        final p = items[i];
                        final selected = group.selected == p.tag;
                        final delay = p.urlTestDelay;
                        final ok = delay > 0 && delay < 65000;
                        return Card(
                          color: _card,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16),
                            side: BorderSide(color: selected ? _light : const Color(0x3300D9FF), width: selected ? 2 : 1),
                          ),
                          child: ListTile(
                            leading: Text(_flag(p.ipinfo.countryCode), style: const TextStyle(fontSize: 28)),
                            title: Text(p.tagDisplay, maxLines: 1, overflow: TextOverflow.ellipsis),
                            subtitle: Text(ok ? '$delay ms' : '—', textDirection: TextDirection.ltr),
                            trailing: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  Icons.signal_cellular_alt_rounded,
                                  color: !ok ? Colors.grey : delay < 800 ? Colors.greenAccent : Colors.amber,
                                ),
                                if (selected) const Icon(Icons.check_rounded, color: _light),
                              ],
                            ),
                            onTap: () => notifier.changeProxy(group.tag, p.tag),
                          ),
                        );
                      },
                    ),
            ),
            if (group != null)
              Padding(
                padding: const EdgeInsets.all(16),
                child: FilledButton.icon(
                  style: _primary(),
                  icon: const Icon(Icons.bolt_rounded),
                  label: const Text('تست سرعت سرورها'),
                  onPressed: () => notifier.urlTest(group.tag),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class NexoraAddPage extends HookConsumerWidget {
  const NexoraAddPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final link = useTextEditingController();
    final loading = ref.watch(addProfileNotifierProvider).isLoading;
    ref.listen(addProfileNotifierProvider, (_, next) {
      if (next case AsyncData(value: final _?)) {
        if (ModalRoute.of(context)?.isCurrent ?? false) Navigator.of(context).pop();
      }
    });
    void more() => ref.read(bottomSheetsNotifierProvider.notifier).showAddProfile();

    return Directionality(
      textDirection: TextDirection.rtl,
      child: NexoraScaffold(
        appBar: AppBar(title: const Text('افزودن کانفیگ')),
        body: ListView(
          padding: const EdgeInsets.all(24),
          children: [
            const Icon(Icons.note_add_rounded, size: 110, color: _purple),
            const SizedBox(height: 20),
            const Text('لینک یا کانفیگ خود را وارد کنید', textAlign: TextAlign.center),
            const SizedBox(height: 20),
            TextField(
              controller: link,
              textDirection: TextDirection.ltr,
              decoration: InputDecoration(
                hintText: 'لینک کانفیگ...',
                prefixIcon: const Icon(Icons.link_rounded),
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(16)),
              ),
            ),
            const SizedBox(height: 16),
            FilledButton.icon(
              style: _primary(),
              icon: const Icon(Icons.download_rounded),
              label: Text(loading ? 'در حال افزودن...' : 'افزودن'),
              onPressed: loading
                  ? null
                  : () {
                      final text = link.text.trim();
                      if (text.isNotEmpty) ref.read(addProfileNotifierProvider.notifier).addClipboard(text);
                    },
            ),
            const SizedBox(height: 24),
            OutlinedButton.icon(
              icon: const Icon(Icons.qr_code_scanner_rounded),
              label: const Text('اسکن QR و کانفیگ رایگان'),
              style: OutlinedButton.styleFrom(minimumSize: const Size.fromHeight(54)),
              onPressed: more,
            ),
          ],
        ),
      ),
    );
  }
}
