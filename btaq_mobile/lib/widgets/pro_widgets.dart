import 'package:flutter/material.dart';

const Color kNavy = Color(0xFF0A192F);
const Color kGold = Color(0xFFD4AF37);
const Color kBg = Color(0xFFF1F5F9);
const Color kPos = Color(0xFF10B981);
const Color kNeg = Color(0xFFEF4444);

Color signedColor(String s, {Color fallback = kNavy}) {
  final t = s.trim();
  if (t.startsWith('+') || t.contains(' +')) return kPos;
  if (t.startsWith('-') || t.contains(' -')) return kNeg;
  return fallback;
}

String fmtDt(dynamic v) {
  final n = (v is num) ? v.toDouble() : double.tryParse('$v') ?? 0.0;
  final neg = n < 0;
  final parts = n.abs().toStringAsFixed(3).split('.');
  final intPart = parts[0].replaceAllMapped(RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'), (m) => '${m[1]},');
  return '${neg ? '-' : ''}$intPart.${parts[1]}';
}

Widget proBanner(String title, String sub) => Container(
  margin: const EdgeInsets.only(bottom: 12),
  padding: const EdgeInsets.all(15),
  decoration: BoxDecoration(gradient: const LinearGradient(colors: [Color(0xFF0A192F), Color(0xFF1E3A5F)], begin: Alignment.topLeft, end: Alignment.bottomRight), borderRadius: BorderRadius.circular(18), boxShadow: const [BoxShadow(color: Color(0x220A192F), blurRadius: 10, offset: Offset(0, 4))]),
  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
    Text(title, style: const TextStyle(color: kGold, fontWeight: FontWeight.bold, fontSize: 15)),
    const SizedBox(height: 4),
    Text(sub, style: const TextStyle(color: Colors.white, fontSize: 12)),
  ]),
);

Widget proSectionHeader(IconData ic, String title, {Color color = kNavy, Widget? trailing}) => Padding(
  padding: const EdgeInsets.only(top: 10, bottom: 8),
  child: Row(children: [
    Container(padding: const EdgeInsets.all(6), decoration: BoxDecoration(color: color.withValues(alpha: 0.12), borderRadius: BorderRadius.circular(10)), child: Icon(ic, size: 16, color: color)),
    const SizedBox(width: 8),
    Expanded(child: Text(title, style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13.5, color: color))),
    if (trailing != null) trailing,
  ]),
);

Widget proKpiCard(String label, String value, String sub, {Color badgeColor = kNavy, Color? valColor}) {
  final valCol = valColor ?? signedColor(value, fallback: kNavy);
  final subCol = signedColor(sub, fallback: badgeColor);
  return Expanded(child: Container(
    padding: const EdgeInsets.all(12),
    decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16), border: Border.all(color: badgeColor.withValues(alpha: 0.18)), boxShadow: const [BoxShadow(color: Color(0x0D0F172A), blurRadius: 8, offset: Offset(0, 3))]),
    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text(label, style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: Color(0xFFD4AF37))),
      const SizedBox(height: 4),
      Text(value, style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15, color: valCol)),
      const SizedBox(height: 4),
      Container(padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2), decoration: BoxDecoration(color: subCol.withValues(alpha: 0.12), borderRadius: BorderRadius.circular(20)), child: Text(sub, style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: subCol), maxLines: 1, overflow: TextOverflow.ellipsis)),
    ]),
  ));
}

Widget proCard(Widget child, {Color? tint}) => Material(type: MaterialType.transparency, child: Container(
  margin: const EdgeInsets.only(bottom: 10),
  padding: const EdgeInsets.all(13),
  decoration: BoxDecoration(color: tint ?? Colors.white, borderRadius: BorderRadius.circular(16), border: Border.all(color: const Color(0x55D4AF37)), boxShadow: const [BoxShadow(color: Color(0x0A0F172A), blurRadius: 6, offset: Offset(0, 2))]),
  child: child,
));

double numD(dynamic v, [double fb = 0.0]) => v is num ? v.toDouble() : (double.tryParse('${v ?? ''}') ?? fb);
int numI(dynamic v, [int fb = 0]) => v is num ? v.toInt() : (int.tryParse('${v ?? ''}') ?? fb);



