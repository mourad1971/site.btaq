import 'package:flutter/material.dart';
import '../services/api_client.dart';
import '../services/app_lock_service.dart';

class AppLockScreen extends StatefulWidget {
  final bool setupMode;
  const AppLockScreen({super.key, this.setupMode = false});
  @override
  State<AppLockScreen> createState() => _AppLockScreenState();
}

class _AppLockScreenState extends State<AppLockScreen> {
  String _pin = '', _firstPin = '', _msg = '';
  bool _bio = true;

  @override
  void initState() {
    super.initState();
    if (!widget.setupMode) _tryBio();
  }

  Future<void> _tryBio() async {
    if (!await AppLockService.isBioEnabled()) return;
    final ok = await AppLockService.authenticateBio(ApiClient.selectedLang == 'en' ? 'Unlock BTAQ.AI' : 'Déverrouiller BTAQ.AI');
    if (ok && mounted) Navigator.pop(context, true);
  }

  Future<void> _onDigit(String d) async {
    if (_pin.length >= 4) return;
    setState(() { _pin += d; _msg = ''; });
    if (_pin.length < 4) return;
    final isEn = ApiClient.selectedLang == 'en';
    if (widget.setupMode) {
      if (_firstPin.isEmpty) { setState(() { _firstPin = _pin; _pin = ''; _msg = isEn ? 'Confirm your 4-digit PIN' : 'Confirmez votre code PIN'; }); return; }
      if (_pin == _firstPin) { await AppLockService.setPin(_pin, bio: _bio); if (mounted) Navigator.pop(context, true); }
      else { setState(() { _firstPin = ''; _pin = ''; _msg = isEn ? 'PIN mismatch, try again' : 'Codes différents, recommencez'; }); }
      return;
    }
    final cd = await AppLockService.remainingCooldownSec();
    if (cd > 0) { setState(() { _pin = ''; _msg = isEn ? 'Locked for ${cd}s' : 'Bloqué pendant ${cd}s'; }); return; }
    if (await AppLockService.verifyPin(_pin)) { if (mounted) Navigator.pop(context, true); }
    else { setState(() { _pin = ''; _msg = isEn ? 'Incorrect PIN' : 'Code PIN incorrect'; }); }
  }
  @override
  Widget build(BuildContext context) {
    final isEn = ApiClient.selectedLang == 'en';
    final title = widget.setupMode ? (_firstPin.isEmpty ? (isEn ? 'Create 4-Digit PIN' : 'Créer un code PIN (4 chiffres)') : (isEn ? 'Confirm PIN' : 'Confirmer le code PIN')) : (isEn ? 'BTAQ.AI Security Lock' : 'Verrouillage Sécurisé BTAQ.AI');
    return Scaffold(
      backgroundColor: const Color(0xFF0A192F),
      appBar: AppBar(backgroundColor: Colors.transparent, elevation: 0, leading: IconButton(icon: const Icon(Icons.close, color: Colors.white), onPressed: () => Navigator.pop(context, false))),
      body: Center(child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
        const Icon(Icons.lock_outline, color: Color(0xFFD4AF37), size: 44),
        const SizedBox(height: 12),
        Text(title, style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)),
        const SizedBox(height: 16),
        Row(mainAxisAlignment: MainAxisAlignment.center, children: List.generate(4, (i) => Container(margin: const EdgeInsets.symmetric(horizontal: 8), width: 16, height: 16, decoration: BoxDecoration(shape: BoxShape.circle, color: i < _pin.length ? const Color(0xFFD4AF37) : Colors.white24)))),
        if (_msg.isNotEmpty) Padding(padding: const EdgeInsets.only(top: 10), child: Text(_msg, style: const TextStyle(color: Colors.amberAccent, fontSize: 13))),
        if (widget.setupMode) SwitchListTile(value: _bio, onChanged: (v) => setState(() => _bio = v), title: Text(isEn ? 'Enable Face ID / Biometrics' : 'Activer Face ID / Biométrie', style: const TextStyle(color: Colors.white70, fontSize: 13))),
        const SizedBox(height: 16),
        ...[['1', '2', '3'], ['4', '5', '6'], ['7', '8', '9'], ['BIO', '0', 'DEL']].map((row) => Row(mainAxisAlignment: MainAxisAlignment.center, children: row.map((k) => Padding(
          padding: const EdgeInsets.all(8),
          child: SizedBox(width: 68, height: 56, child: ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF1E3A5F), foregroundColor: Colors.white, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14))),
            onPressed: () { if (k == 'DEL') { if (_pin.isNotEmpty) setState(() => _pin = _pin.substring(0, _pin.length - 1)); } else if (k == 'BIO') { _tryBio(); } else { _onDigit(k); } },
            child: k == 'DEL' ? const Icon(Icons.backspace_outlined, size: 20) : (k == 'BIO' ? const Icon(Icons.fingerprint, color: Color(0xFFD4AF37)) : Text(k, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold))),
          )),
        )).toList())),
      ])),
    );
  }
}
