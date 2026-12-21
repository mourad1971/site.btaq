import '../services/api_client.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';

class ReferralPromoCard extends StatelessWidget {
  final Map<String, dynamic> user;
  final List<Map<String, dynamic>> notifications;
  const ReferralPromoCard({super.key, required this.user, required this.notifications});

  @override
  Widget build(BuildContext context) {
    final code = '${user['referral_code'] ?? 'BTAQ-0001'}';
    final link = 'https://btaq.ai';
    final plan = '${user['plan'] ?? ''}';
    final end = '${user['subscription_end'] ?? 'Actif'}';
    final cnt = '${user['referral_count'] ?? 0}';
    void copyTxt(String val, String lbl) {
      Clipboard.setData(ClipboardData(text: val));
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('$lbl copié : $val')));
    }
    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(color: const Color(0xFF0A192F), borderRadius: BorderRadius.circular(14), border: Border.all(color: const Color(0xFFD4AF37), width: 1.2)),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          const Icon(Icons.card_giftcard, color: Color(0xFFD4AF37), size: 20),
          const SizedBox(width: 8),
          Expanded(child: Text(plan == 'promo_7d' ? 'Promo-Pass 7j Actif • Jusqu\'au $end' : 'Parrainage Pro • Expiration : $end', style: const TextStyle(color: Color(0xFFD4AF37), fontWeight: FontWeight.bold, fontSize: 13))),
        ]),
        const SizedBox(height: 8),
        const Text('• +48h offertes automatiquement par filleul abonné (1 mois)\n• +30 jours offerts automatiquement par filleul abonné (Annuel)', style: TextStyle(color: Colors.white70, fontSize: 11.5, height: 1.35)),
        const SizedBox(height: 10),
        Row(children: [
          Container(width: 74, height: 74, padding: const EdgeInsets.all(5), decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(8)), child: Image.network('${ApiClient.baseUrl}/qr.png?data=${Uri.encodeComponent(link)}', fit: BoxFit.contain)),
          const SizedBox(width: 12),
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text('Code : $code  ($cnt filleul(s))', style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 13)),
            const SizedBox(height: 4),
            Text(link, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(color: Color(0xFFD4AF37), fontSize: 11.5)),
            const SizedBox(height: 6),
            Wrap(spacing: 8, children: [
              OutlinedButton.icon(onPressed: () => copyTxt(code, 'Code'), icon: const Icon(Icons.copy, size: 14), label: const Text('Code', style: TextStyle(fontSize: 11.5)), style: OutlinedButton.styleFrom(foregroundColor: const Color(0xFFD4AF37), side: const BorderSide(color: Color(0xFFD4AF37)), visualDensity: VisualDensity.compact)),
              ElevatedButton.icon(onPressed: () => copyTxt(link, 'Lien QR'), icon: const Icon(Icons.share, size: 14), label: const Text('Lien', style: TextStyle(fontSize: 11.5)), style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFFD4AF37), foregroundColor: const Color(0xFF0A192F), visualDensity: VisualDensity.compact)),
            ]),
          ])),
        ]),
        if (notifications.isNotEmpty) ...[
          const Divider(color: Colors.white24, height: 18),
          const Text('Notifications de service :', style: TextStyle(color: Color(0xFFD4AF37), fontWeight: FontWeight.bold, fontSize: 12)),
          ...notifications.take(3).map((n) => Padding(padding: const EdgeInsets.only(top: 4), child: Text('🔔 ${n['title']} — ${n['body']}', style: const TextStyle(color: Colors.white, fontSize: 11)))),
        ],
      ]),
    );
  }
}
