import '../services/api_client.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class InstitutionalFooter extends StatelessWidget {
  final String? exchangeCode;
  final bool isGlobal;
  const InstitutionalFooter({super.key, this.exchangeCode, this.isGlobal = false});

  static const _regulators = {
    'BVMT': {'org': 'CMF / BVMT (Tunisie)', 'rules': 'Loi n° 94-117 portant réorganisation du marché financier, Règlement Général de la BVMT, Loi 96-112 (comptabilité) et Loi 2004-63 (INPDP). Ordres exécutés exclusivement via un Intermédiaire en Bourse agréé.'},
    'CSE': {'org': 'AMMC / Bourse de Casablanca (Maroc)', 'rules': 'Loi n° 19-14 relative à la Bourse des Valeurs, Circulaires de l’AMMC et Loi 09-08 (CNDP). Exécution réservée aux Sociétés de Bourse agréées.'},
    'EGX': {'org': 'FRA / EGX (Égypte)', 'rules': 'Loi sur le marché des capitaux n° 95/1992 et règles de cotation et de compensation MCDR sous supervision de la Financial Regulatory Authority (FRA).'},
    'ASE': {'org': 'JSC / ASE (Jordanie)', 'rules': 'Securities Law n° 18/2017, directives de la Jordan Securities Commission (JSC) et règles de dépôt SDC.'},
    'TADAWUL': {'org': 'CMA / Saudi Exchange Tadawul (Arabie Saoudite)', 'rules': 'Capital Market Law (Royal Decree M/30), Règles de conduite de marché CMA et compensation Muqassa.'},
    'ADX': {'org': 'SCA / ADX (Émirats Arabes Unis)', 'rules': 'Loi fédérale EAU n° 4/2000, règlements de la Securities and Commodities Authority (SCA) et règles de marché ADX.'},
    'DFM': {'org': 'SCA / DFM (Émirats Arabes Unis)', 'rules': 'Règlements SCA, règles de négociation Dubai Financial Market (DFM) et compensation Dubai Clear.'},
    'QSE': {'org': 'QFMA / QSE (Qatar)', 'rules': 'Loi n° 8/2012 relative à la Qatar Financial Markets Authority (QFMA) et règles de cotation QSE.'},
    'KWX': {'org': 'CMA / Boursa Kuwait (Koweït)', 'rules': 'Loi n° 7/2010 instituant la Capital Markets Authority (CMA) et règles de marché Boursa Kuwait.'},
    'JSE': {'org': 'FSCA / JSE (Afrique du Sud)', 'rules': 'Financial Markets Act 19 of 2012, supervision FSCA et règles de compensation Strate.'},
    'BRVM': {'org': 'AMF-UMOA / BRVM (Zone UEMOA)', 'rules': 'Règlement Général relatif à l’organisation et au fonctionnement du Marché Financier Régional de l’UMOA et DC/BR.'},
  };

  static const _cguGlobal = 'CONDITIONS GÉNÉRALES D’UTILISATION (CGU) — BTAQ.AI\n\n'
      '1. Objet et statut : BTAQ.AI est une plateforme technologique d’analyse quantitative, d’agrégation de données de marché multi-bourses et d’aide à la décision. BTAQ.AI n’est ni un établissement de crédit, ni un intermédiaire en bourse agréé, ni un conseiller en investissement financier régulé.\n'
      '2. Responsabilité de l’investisseur : Toutes les projections IA, signaux techniques et simulations sont fournis à titre strictement informatif. L’utilisateur conserve l’entière responsabilité de ses ordres et décisions d’investissement.\n'
      '3. Exécution des ordres : Tout ordre réel transite obligatoirement par la convention de courtage signée avec un intermédiaire agréé sur la place concernée.\n'
      '4. Intégrité des données : Les cotations proviennent de notre Centre de Collecte hiérarchisé (flux officiels, flux temps réel vérifiés et clôtures validées).';

  static String _buildInternationalPack(String code, Map<String, String>? reg) {
    final specific = reg != null ? '\n\nIV. RÈGLEMENTATION INSTITUTIONNELLE CIBLE ($code — ${reg['org']})\n${reg['rules']}' : '';
    return 'RECUEIL DES RÈGLES & NORMES INTERNATIONALES — BTAQ.AI\n'
        '========================================================\n\n'
        'I. NORMES FINANCIÈRES INTERNATIONALES (OICV / IOSCO)\n'
        '• Principes d’intégrité, de transparence pré/post-négociation et de prévention des abus de marché.\n'
        '• Traçabilité horodatée des ordres et ségrégation stricte des comptes espèces/titres chez le dépositaire.\n\n'
        'II. LUTTE CONTRE LE BLANCHIMENT & KYC (GAFI / FATF)\n'
        '• Vérification d’identité renforcée (KYC), contrôle de provenance des fonds et surveillance des opérations atypiques.\n\n'
        'III. PROTECTION DES DONNÉES & SÉCURITÉ (RGPD / ISO 27001 / INPDP)\n'
        '• Chiffrement des échanges TLS, cloisonnement des portefeuilles et non-cession des données personnelles.\n\n'
        'IV. CLAUSE GÉNÉRALE D’USAGE\n$_cguGlobal$specific';
  }

  static const _socials = [['WhatsApp', 'https://whatsapp.com', Icons.chat], ['LinkedIn', 'https://linkedin.com', Icons.business_center], ['X', 'https://x.com', Icons.alternate_email], ['Telegram', 'https://t.me', Icons.send], ['YouTube', 'https://youtube.com', Icons.play_circle_fill], ['Facebook', 'https://facebook.com', Icons.facebook]];

  void _copy(BuildContext ctx, String label, String text) {
    Clipboard.setData(ClipboardData(text: text));
    ScaffoldMessenger.of(ctx).showSnackBar(SnackBar(duration: const Duration(seconds: 3), backgroundColor: const Color(0xFF0A192F), content: Text('$label copié / prêt à enregistrer.', style: const TextStyle(color: Color(0xFFD4AF37), fontSize: 11.5))));
  }

  void _legal(BuildContext ctx, String title, String body, {String? downloadText}) => showDialog(
    context: ctx,
    builder: (_) => AlertDialog(
      backgroundColor: const Color(0xFF0A192F),
      title: Text(title, style: const TextStyle(color: Color(0xFFD4AF37), fontSize: 14, fontWeight: FontWeight.bold)),
      content: SizedBox(width: 480, child: SingleChildScrollView(child: Text(body, style: const TextStyle(color: Colors.white, fontSize: 12.2, height: 1.45)))),
      actions: [
        if (downloadText != null)
          TextButton.icon(
            onPressed: () => _copy(ctx, 'Recueil réglementaire complet', downloadText),
            icon: const Icon(Icons.download_rounded, size: 16, color: Color(0xFFD4AF37)),
            label: const Text('Télécharger toutes les règles (Normes Int.)', style: TextStyle(color: Color(0xFFD4AF37), fontSize: 11.5, fontWeight: FontWeight.bold)),
          ),
        TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Fermer', style: TextStyle(color: Colors.white70))),
      ],
    ),
  );

  @override
  Widget build(BuildContext context) {
    final code = (exchangeCode ?? ApiClient.selectedExchange).toUpperCase();
    final reg = _regulators[code];
    final bannerText = isGlobal
        ? 'BTAQ.AI • Plateforme Internationale d’Analyse Quantitative Multi-Bourses. Usage soumis aux Conditions Générales d’Utilisation (CGU) et aux normes internationales OICV/IOSCO, GAFI/FATF et RGPD.'
        : 'Règlementation cible ($code — ${reg?['org'] ?? code}) : ${reg?['rules'] ?? 'Soumis aux règles de l’autorité de marché locale.'}';
    final pack = _buildInternationalPack(code, reg);

    return Container(
      margin: const EdgeInsets.only(top: 10),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(color: const Color(0xFF0A192F), borderRadius: BorderRadius.circular(10), border: Border.all(color: const Color(0x55D4AF37), width: 0.8)),
      child: Column(children: [
        Row(mainAxisAlignment: MainAxisAlignment.center, children: _socials.map((s) => Padding(padding: const EdgeInsets.symmetric(horizontal: 4), child: InkWell(onTap: () => _copy(context, s[0] as String, s[1] as String), child: Container(width: 28, height: 28, decoration: BoxDecoration(color: const Color(0xFF162B4D), shape: BoxShape.circle, border: Border.all(color: const Color(0x88D4AF37), width: 0.8)), child: Icon(s[2] as IconData, size: 13, color: const Color(0xFFD4AF37)))))).toList()),
        const SizedBox(height: 8),
        Text(bannerText, textAlign: TextAlign.center, style: const TextStyle(color: Colors.white70, fontSize: 10, height: 1.35)),
        const SizedBox(height: 6),
        Wrap(alignment: WrapAlignment.center, spacing: 10, runSpacing: 4, children: [
          InkWell(onTap: () => _legal(context, 'Conditions Générales d’Utilisation (CGU)', _cguGlobal, downloadText: pack), child: const Text('CGU Complètes', style: TextStyle(color: Color(0xFFD4AF37), fontSize: 10.5, decoration: TextDecoration.underline))),
          const Text('•', style: TextStyle(color: Colors.white38, fontSize: 10)),
          InkWell(onTap: () => _legal(context, 'Protection des Données (RGPD / INPDP)', 'Vos données personnelles et financières sont chiffrées (TLS/AES), hébergées en conformité avec les normes internationales RGPD et la loi INPDP, et ne sont jamais cédées à des tiers.', downloadText: pack), child: const Text('Données & Confidentialité', style: TextStyle(color: Color(0xFFD4AF37), fontSize: 10.5, decoration: TextDecoration.underline))),
          const Text('•', style: TextStyle(color: Colors.white38, fontSize: 10)),
          InkWell(onTap: () => _legal(context, isGlobal ? 'Règles & Normes Internationales' : 'Règlement Institutionnel ($code)', pack, downloadText: pack), child: Text(isGlobal ? 'Normes Internationales' : 'Règles ${reg?['org'] ?? code}', style: const TextStyle(color: Color(0xFFD4AF37), fontSize: 10.5, decoration: TextDecoration.underline))),
          const Text('•', style: TextStyle(color: Colors.white38, fontSize: 10)),
          InkWell(onTap: () => _copy(context, 'Recueil complet des règles (Normes Internationales)', pack), child: const Row(mainAxisSize: MainAxisSize.min, children: [Icon(Icons.download_rounded, size: 12, color: Color(0xFFD4AF37)), SizedBox(width: 3), Text('Télécharger toutes les règles', style: TextStyle(color: Color(0xFFD4AF37), fontSize: 10.5, fontWeight: FontWeight.bold, decoration: TextDecoration.underline))])),
        ]),
      ]),
    );
  }
}
