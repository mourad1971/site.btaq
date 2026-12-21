import 'package:flutter/material.dart';
import '../data/quant_glossary_data.dart';
import '../services/api_client.dart';

class QuantDictionaryScreen extends StatefulWidget {
  const QuantDictionaryScreen({super.key});
  @override
  State<QuantDictionaryScreen> createState() => _QuantDictionaryScreenState();
}

class _QuantDictionaryScreenState extends State<QuantDictionaryScreen> {
  String _q = '', _cat = 'ALL';

  @override
  Widget build(BuildContext context) {
    final isEn = ApiClient.selectedLang == 'en';
    final items = QuantGlossaryData.terms.where((e) {
      if (_cat != 'ALL' && e['cat'] != _cat) return false;
      final blob = (isEn ? '${e['t_en']} ${e['d_en']} ${e['ex_en']}' : '${e['t_fr']} ${e['d_fr']} ${e['ex_fr']}').toLowerCase();
      return _q.isEmpty || blob.contains(_q);
    }).toList();

    return Scaffold(
      backgroundColor: const Color(0xFFF1F5F9),
      appBar: AppBar(
        backgroundColor: const Color(0xFF0A192F), foregroundColor: Colors.white,
        title: Text(isEn ? 'Masterclass Quant & Markets' : 'Masterclass Bourse & Quant', style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold)),
        actions: [TextButton(onPressed: () async { await ApiClient.setLang(isEn ? 'fr' : 'en'); setState(() {}); }, child: Text(isEn ? 'FR' : 'EN', style: const TextStyle(color: Color(0xFFD4AF37), fontWeight: FontWeight.bold)))],
      ),
      body: Column(children: [
        Padding(padding: const EdgeInsets.fromLTRB(14, 12, 14, 6), child: TextField(
          onChanged: (v) => setState(() => _q = v.trim().toLowerCase()),
          decoration: InputDecoration(prefixIcon: const Icon(Icons.search, color: Color(0xFF0A192F)), hintText: isEn ? 'Search CMA 1-2-2026, CEA, Sharpe, ADV...' : 'Rechercher CMA 1-2-2026, CEA, Sharpe, ADV...', filled: true, fillColor: Colors.white, border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none)),
        )),
        Padding(padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4), child: Wrap(spacing: 6, runSpacing: 6, children: [
          for (final c in [['ALL', isEn ? 'All' : 'Tout'], ['LAWS', isEn ? 'Laws & Rules (11)' : 'Lois & R\u00e8gles (11)'], ['BVMT', 'BVMT / CMF'], ['GULF', isEn ? 'Gulf (CMA/SCA)' : 'Golfe (CMA/SCA)'], ['QUANT', 'Quant & Liquidit\u00e9'], ['TECH', 'Technique']])
            Padding(padding: const EdgeInsets.only(right: 6), child: ChoiceChip(
              label: Text(c[1], style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: _cat == c[0] ? const Color(0xFFD4AF37) : const Color(0xFF0A192F))),
              selected: _cat == c[0], selectedColor: const Color(0xFF0A192F), backgroundColor: Colors.white, onSelected: (_) => setState(() => _cat = c[0]),
            )),
        ])),
        Expanded(child: ListView.builder(
          padding: const EdgeInsets.all(14), itemCount: items.length,
          itemBuilder: (_, i) {
            final e = items[i];
            return Container(
              margin: const EdgeInsets.only(bottom: 12), padding: const EdgeInsets.all(15),
              decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(14), border: Border.all(color: const Color(0xFFE2E8F0))),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Row(children: [
                  Expanded(child: Text((isEn ? e['t_en'] : e['t_fr'])!, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14.5, color: Color(0xFF0A192F)))),
                  Container(padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2), decoration: BoxDecoration(color: const Color(0xFF0A192F), borderRadius: BorderRadius.circular(8)), child: Text(e['cat']!, style: const TextStyle(color: Color(0xFFD4AF37), fontSize: 10, fontWeight: FontWeight.bold))),
                ]),
                const SizedBox(height: 8),
                Text((isEn ? e['d_en'] : e['d_fr'])!, style: const TextStyle(fontSize: 12.5, height: 1.45, color: Color(0xFF1E293B))),
                const SizedBox(height: 8),
                Container(width: double.infinity, padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7), decoration: BoxDecoration(color: const Color(0xFF0A192F), borderRadius: BorderRadius.circular(8)), child: Text((isEn ? e['f_en'] : e['f_fr']) ?? '', style: const TextStyle(color: Color(0xFFD4AF37), fontSize: 11.5, fontWeight: FontWeight.w600))),
                const SizedBox(height: 8),
                Text((isEn ? e['ex_en'] : e['ex_fr']) ?? '', style: const TextStyle(fontSize: 12, height: 1.4, color: Color(0xFF0F766E), fontWeight: FontWeight.w500)),
                const SizedBox(height: 6),
                Text((isEn ? e['tip_en'] : e['tip_fr']) ?? '', style: const TextStyle(fontSize: 11.5, height: 1.35, color: Color(0xFF475569), fontStyle: FontStyle.italic)),
              ]),
            );
          },
        )) ]),
    );
  }
}
