import 'dart:async';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import '../services/api_client.dart';

class GlobalAlertBell extends StatefulWidget {
  const GlobalAlertBell({super.key});
  @override
  State<GlobalAlertBell> createState() => _GlobalAlertBellState();
}

class _GlobalAlertBellState extends State<GlobalAlertBell> {
  static const String currentAppVersion = '1.0.2';
  List<Map<String, dynamic>> _alerts = [];
  int _unread = 0;
  String _apkUrl = 'https://github.com/mourad1971/CantaTun/releases/latest';
  Timer? _timer;
  bool _popupShown = false;

  @override
  void initState() { super.initState(); _fetch(initial: true); _timer = Timer.periodic(const Duration(seconds: 45), (_) => _fetch()); }

  @override
  void dispose() { _timer?.cancel(); super.dispose(); }

  Future<void> _fetch({bool initial = false}) async {
    try {
      final tok = await ApiClient.getToken();
      final res = await http.get(Uri.parse('${ApiClient.baseUrl}/alerts/global'), headers: {if (tok != null && tok.isNotEmpty) 'Authorization': 'Bearer $tok'}).timeout(const Duration(seconds: 10));
      if (res.statusCode != 200 || !mounted) return;
      final data = jsonDecode(res.body) as Map<String, dynamic>;
      final list = List<Map<String, dynamic>>.from(data['alerts'] ?? []);
      final prefs = await SharedPreferences.getInstance();
      final lastSeen = prefs.getInt('last_seen_alert_id') ?? 0;
      final maxId = list.fold<int>(0, (m, e) => ((e['id'] ?? 0) as int) > m ? (e['id'] as int) : m);
      setState(() {
        _alerts = list;
        _unread = list.where((e) => ((e['id'] ?? 0) as int) > lastSeen).length;
        if ((data['apk_url'] ?? '').toString().isNotEmpty) _apkUrl = data['apk_url'].toString();
      });
      if (initial && !_popupShown && mounted && ((data['latest_version'] ?? currentAppVersion) != currentAppVersion || list.any((e) => ((e['id'] ?? 0) as int) > lastSeen && e['priority'] == 'HIGH'))) {
        _popupShown = true;
        final item = list.firstWhere((e) => e['priority'] == 'HIGH', orElse: () => list.first);
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (!mounted) return;
          showDialog(context: context, builder: (ctx) => AlertDialog(
            backgroundColor: const Color(0xFF112240),
            title: Text(item['title'] ?? 'Alerte BTAQ.AI', style: const TextStyle(color: Color(0xFFFFD700), fontSize: 15, fontWeight: FontWeight.bold)),
            content: Text(item['body'] ?? '', style: const TextStyle(color: Colors.white70, fontSize: 13)),
            actions: [
              TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Plus tard', style: TextStyle(color: Colors.white60))),
              ElevatedButton(style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFFFFD700), foregroundColor: const Color(0xFF0A192F)), onPressed: () { Navigator.pop(ctx); _openCenter(maxId); }, child: const Text('Ouvrir', style: TextStyle(fontWeight: FontWeight.bold))),
            ],
          ));
        });
      }
    } catch (_) {}
  }
  Future<void> _openCenter(int maxId) async {
    final prefs = await SharedPreferences.getInstance();
    if (maxId > 0) await prefs.setInt('last_seen_alert_id', maxId);
    if (!mounted) return;
    setState(() => _unread = 0);
    String filter = 'ALL';
    await showModalBottomSheet(
      context: context, isScrollControlled: true, backgroundColor: const Color(0xFF0A192F),
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(18))),
      builder: (ctx) => StatefulBuilder(builder: (ctx, setS) {
        const cats = [('ALL', 'Tout'), ('UPDATE', 'Mises a jour'), ('MARKET', 'Marche & Prix'), ('WEEKLY', 'Hebdo'), ('ADMIN', 'Admin'), ('MAIL', 'Mails')];
        final list = filter == 'ALL' ? _alerts : _alerts.where((e) => e['category'] == filter).toList();
        return SizedBox(height: MediaQuery.of(ctx).size.height * 0.78, child: Column(children: [
          Padding(padding: const EdgeInsets.fromLTRB(16, 12, 8, 6), child: Row(children: [
            const Icon(Icons.notifications_active, color: Color(0xFFFFD700), size: 20), const SizedBox(width: 8),
            const Expanded(child: Text('Centre d Alertes Globales', style: TextStyle(color: Colors.white, fontSize: 15, fontWeight: FontWeight.bold))),
            IconButton(icon: const Icon(Icons.refresh, color: Colors.white70), onPressed: () async { await _fetch(); setS(() {}); }),
          ])),
          SizedBox(height: 34, child: ListView(scrollDirection: Axis.horizontal, padding: const EdgeInsets.symmetric(horizontal: 12), children: cats.map((c) {
            final sel = filter == c.$1;
            return Padding(padding: const EdgeInsets.only(right: 6), child: ChoiceChip(
              visualDensity: VisualDensity.compact, selectedColor: const Color(0xFFFFD700), backgroundColor: const Color(0xFF112240),
              label: Text(c.$2, style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: sel ? const Color(0xFF0A192F) : Colors.white)),
              selected: sel, onSelected: (_) => setS(() => filter = c.$1),
            ));
          }).toList())),
          const SizedBox(height: 6),
          Expanded(child: list.isEmpty ? const Center(child: Text('Aucune alerte', style: TextStyle(color: Colors.white60))) : ListView.builder(
            padding: const EdgeInsets.all(12), itemCount: list.length, itemBuilder: (_, i) {
              final a = list[i]; final cat = (a['category'] ?? 'ADMIN').toString(); final url = (a['action_url'] ?? '').toString();
              final ic = cat == 'UPDATE' ? Icons.system_update : cat == 'MARKET' ? Icons.trending_up : cat == 'WEEKLY' ? Icons.analytics_outlined : cat == 'MAIL' ? Icons.mail_outline : Icons.campaign_outlined;
              return Card(color: const Color(0xFF112240), margin: const EdgeInsets.only(bottom: 8), child: ListTile(
                leading: Icon(ic, color: const Color(0xFFFFD700), size: 22),
                title: Text(a['title'] ?? '', style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 13)),
                subtitle: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(a['body'] ?? '', style: const TextStyle(color: Colors.white70, fontSize: 12)),
                  if (url.isNotEmpty || cat == 'UPDATE') TextButton.icon(
                    icon: const Icon(Icons.download, size: 15, color: Color(0xFFFFD700)),
                    label: const Text('Copier lien APK', style: TextStyle(color: Color(0xFFFFD700), fontSize: 11)),
                    onPressed: () { final t = url.isNotEmpty ? url : _apkUrl; Clipboard.setData(ClipboardData(text: t)); ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Lien copie : $t'))); },
                  ),
                ]),
              ));
            },
          )),
        ]));
      }),
    );
  }

  @override
  Widget build(BuildContext context) {
    final maxId = _alerts.fold<int>(0, (m, e) => ((e['id'] ?? 0) as int) > m ? (e['id'] as int) : m);
    return Stack(alignment: Alignment.center, children: [
      IconButton(tooltip: 'Alertes Globales', icon: const Icon(Icons.notifications_outlined, color: Color(0xFFFFD700), size: 22), onPressed: () => _openCenter(maxId)),
      if (_unread > 0) Positioned(right: 6, top: 8, child: Container(padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1), decoration: BoxDecoration(color: Colors.redAccent, borderRadius: BorderRadius.circular(10)), child: Text('$_unread', style: const TextStyle(color: Colors.white, fontSize: 9.5, fontWeight: FontWeight.bold)))),
    ]);
  }
}