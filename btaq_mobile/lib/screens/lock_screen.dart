import 'package:flutter/material.dart';
import '../services/local_lock_service.dart';

class LockScreen extends StatefulWidget {
  final Widget next;
  const LockScreen({super.key, required this.next});
  @override
  State<LockScreen> createState() => _LockScreenState();
}

class _LockScreenState extends State<LockScreen> {
  final _ctrl = TextEditingController();
  String _err = '';
  bool _bio = false;
  @override
  void initState() { super.initState(); LocalLockService.isBioEnabled().then((v) { if (mounted) setState(() => _bio = v); }); }
  void _unlock() => Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => widget.next));
  Future<void> _check() async {
    final rem = await LocalLockService.remainingLockSeconds();
    if (rem > 0) { setState(() => _err = 'Trop d\'essais. Réessayez dans ${rem}s'); return; }
    if (await LocalLockService.verifyPin(_ctrl.text)) { _unlock(); }
    else { final r = await LocalLockService.remainingLockSeconds(); setState(() => _err = r > 0 ? 'Bloqué ${r}s (5 échecs)' : 'Code PIN incorrect'); }
  }
  @override
  Widget build(BuildContext context) => Scaffold(backgroundColor: const Color(0xFF0A192F), body: Center(child: Container(width: 330, padding: const EdgeInsets.all(24), decoration: BoxDecoration(color: const Color(0xFF0A192F), borderRadius: BorderRadius.circular(18)), child: Column(mainAxisSize: MainAxisSize.min, children: [const Icon(Icons.lock_outline, color: Color(0xFFD4AF37), size: 42), const SizedBox(height: 10), const Text('Terminal Verrouillé βTAQ.AI', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 17)), const SizedBox(height: 14), TextField(controller: _ctrl, obscureText: true, keyboardType: TextInputType.number, style: const TextStyle(color: Colors.white), decoration: const InputDecoration(labelText: 'Code PIN (4-6 chiffres)', labelStyle: TextStyle(color: Colors.white70))), if (_err.isNotEmpty) Padding(padding: const EdgeInsets.only(top: 6), child: Text(_err, style: const TextStyle(color: Colors.redAccent, fontSize: 12))), const SizedBox(height: 14), SizedBox(width: double.infinity, child: ElevatedButton(style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFFD4AF37), foregroundColor: const Color(0xFF0A192F)), onPressed: _check, child: const Text('Déverrouiller par PIN', style: TextStyle(fontWeight: FontWeight.bold)))), if (_bio) TextButton.icon(onPressed: _unlock, icon: const Icon(Icons.fingerprint, color: Colors.cyanAccent), label: const Text('Face ID / Biométrie', style: TextStyle(color: Colors.cyanAccent)))]))));
}