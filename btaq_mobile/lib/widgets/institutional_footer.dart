import '../services/api_client.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class InstitutionalFooter extends StatelessWidget {
  final String? exchangeCode;
  const InstitutionalFooter({super.key, this.exchangeCode});
  static const _regulators = {'BVMT': 'CMF / BVMT (Tunisie)', 'CSE': 'AMMC / Bourse de Casablanca (Maroc)', 'EGX': 'FRA / EGX (Égypte)', 'ASE': 'JSC / ASE (Jordanie)', 'TADAWUL': 'CMA / Tadawul (Arabie Saoudite)', 'ADX': 'SCA / ADX (EAU)', 'DFM': 'SCA / DFM (EAU)', 'QSE': 'QFMA / QSE (Qatar)', 'KWX': 'CMA / Boursa Kuwait (Koweït)', 'JSE': 'FSCA / JSE (Afrique du Sud)', 'BRVM': 'AMF-UMOA / BRVM (UEMOA)'};
  static const _socials = [['WhatsApp', 'https://whatsapp.com', Icons.chat], ['LinkedIn', 'https://linkedin.com', Icons.business_center], ['X', 'https://x.com', Icons.alternate_email], ['Telegram', 'https://t.me', Icons.send], ['YouTube', 'https://youtube.com', Icons.play_circle_fill], ['Facebook', 'https://facebook.com', Icons.facebook]];

  void _copy(BuildContext ctx, String name, String url) {
    Clipboard.setData(ClipboardData(text: url));
    ScaffoldMessenger.of(ctx).showSnackBar(SnackBar(duration: const Duration(seconds: 2), backgroundColor: const Color(0xFF0A192F), content: Text('$name copié : $url', style: const TextStyle(color: Color(0xFFD4AF37), fontSize: 11.5))));
  }

  void _legal(BuildContext ctx, String t, String b) => showDialog(context: ctx, builder: (_) => AlertDialog(backgroundColor: const Color(0xFF0A192F), title: Text(t, style: const TextStyle(color: Color(0xFFD4AF37), fontSize: 14, fontWeight: FontWeight.bold)), content: Text(b, style: const TextStyle(color: Colors.white, fontSize: 12.5, height: 1.35)), actions: [TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Fermer', style: TextStyle(color: Color(0xFFD4AF37))))]));

  @override
  Widget build(BuildContext context) {
    final code = exchangeCode ?? ApiClient.selectedExchange; final reg = _regulators[code];
    final disclaimer = reg != null ? 'βTAQ.AI • Outil quantitatif d’aide à la décision. Non-membre et non agréé auprès de $reg.' : 'βTAQ.AI • Outil quantitatif d’aide à la décision. Non-membre et non agréé auprès d’aucune bourse.';
    final regShort = reg != null ? reg.split(' ').first : 'Régulation';
    return Container(
      margin: const EdgeInsets.only(top: 10), padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(color: const Color(0xFF0A192F), borderRadius: BorderRadius.circular(10), border: Border.all(color: const Color(0x55D4AF37), width: 0.8)),
      child: Column(children: [
        Row(mainAxisAlignment: MainAxisAlignment.center, children: _socials.map((s) => Padding(padding: const EdgeInsets.symmetric(horizontal: 4), child: InkWell(onTap: () => _copy(context, s[0] as String, s[1] as String), child: Container(width: 30, height: 30, decoration: BoxDecoration(color: const Color(0xFF162B4D), shape: BoxShape.circle, border: Border.all(color: const Color(0x88D4AF37), width: 0.8)), child: Icon(s[2] as IconData, size: 14, color: const Color(0xFFD4AF37)))))).toList()),
        const SizedBox(height: 8),
        Text(disclaimer, textAlign: TextAlign.center, style: const TextStyle(color: Colors.white70, fontSize: 10)),
        const SizedBox(height: 5),
        Wrap(alignment: WrapAlignment.center, spacing: 10, children: [
          InkWell(onTap: () => _legal(context, 'CGU', 'Analyses statistiques et cotations à titre informatif. L’utilisateur reste seul responsable de ses décisions.'), child: const Text('CGU', style: TextStyle(color: Color(0xFFD4AF37), fontSize: 10.5, decoration: TextDecoration.underline))),
          const Text('•', style: TextStyle(color: Colors.white38, fontSize: 10)),
          InkWell(onTap: () => _legal(context, 'Protection des Données (INPDP / RGPD)', 'Vos données personnelles sont chiffrées et jamais cédées à des tiers.'), child: const Text('Données INPDP', style: TextStyle(color: Color(0xFFD4AF37), fontSize: 10.5, decoration: TextDecoration.underline))),
          const Text('•', style: TextStyle(color: Colors.white38, fontSize: 10)),
          InkWell(onTap: () => _legal(context, 'Risques & Statut ($regShort)', 'βTAQ.AI n’est membre ni intermédiaire agréé sur aucune place boursière${reg != null ? ' ($reg)' : ''}.'), child: Text('Risques ($regShort)', style: const TextStyle(color: Color(0xFFD4AF37), fontSize: 10.5, decoration: TextDecoration.underline))),
        ]),
      ]),
    );
  }
}