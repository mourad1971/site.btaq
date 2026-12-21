import 'package:flutter/services.dart';
import 'package:flutter/material.dart';
import '../services/api_client.dart';
import 'main_shell.dart';

class LoginScreen extends StatefulWidget {
  final bool initialRegister;
  final String? selectedPlan;
  const LoginScreen({super.key, this.initialRegister = false, this.selectedPlan});
  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _refCtrl = TextEditingController();
  bool _isReg = false, _obscure = true, _busy = false;
  @override void initState() { super.initState(); _isReg = widget.initialRegister; }
  String _accType = 'Particulier';
  String? _err;
  final _userCtrl = TextEditingController(), _passCtrl = TextEditingController(), _passConfirmCtrl = TextEditingController(), _otpCtrl = TextEditingController();
  String _otpChannel = 'email', _otpTarget = '', _otpInfo = '';
  final _nameCtrl = TextEditingController(), _mailCtrl = TextEditingController();
  final _phoneCtrl = TextEditingController(), _addrCtrl = TextEditingController(text: 'Tunis, Tunisie');
  final _compCtrl = TextEditingController(), _taxCtrl = TextEditingController(), _hqCtrl = TextEditingController();

  Future<void> _submit() async {
    setState(() { _busy = true; _err = null; });
    try {
      if (!_isReg) {
        final res = await ApiClient.login(_userCtrl.text.trim(), _passCtrl.text);
        if (res.ok && mounted) { Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => const MainShell())); return; }
        setState(() => _err = res.error ?? 'Identifiant ou mot de passe incorrect');
      } else {
        if (_passCtrl.text != _passConfirmCtrl.text) {
          setState(() => _err = 'Les deux mots de passe ne correspondent pas.');
          return;
        }
        final msg = await ApiClient.register({'username': _userCtrl.text.trim().isEmpty ? _mailCtrl.text.trim() : _userCtrl.text.trim(), 'full_name': _nameCtrl.text.trim(), 'email': _mailCtrl.text.trim(), 'phone': _phoneCtrl.text.trim(), 'address': _addrCtrl.text.trim(), 'otp_code': _otpCtrl.text.trim(), 'otp_target': _otpTarget.isNotEmpty ? _otpTarget : _mailCtrl.text.trim(), 'account_type': _accType, 'company_name': _compCtrl.text.trim(), 'tax_id': _taxCtrl.text.trim(), 'hq_address': _hqCtrl.text.trim(), 'password': _passCtrl.text, 'referral_code': _refCtrl.text.trim().toUpperCase()});
        if (msg == null && mounted) { Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => const MainShell())); return; }
        setState(() => _err = msg);
      }
    } catch (e) { setState(() => _err = 'Serveur inaccessible ($e)'); }
    finally { if (mounted) setState(() => _busy = false); }
  }

    Future<void> _sendRegOtp() async {
    final r = await ApiClient.sendOtp({'scope': 'register', 'channel': _otpChannel, 'email': _mailCtrl.text.trim(), 'phone': _phoneCtrl.text.trim()});
    if (r['whatsapp_url'] != null && r['whatsapp_url'].toString().isNotEmpty) {
      await Clipboard.setData(ClipboardData(text: r['whatsapp_url'].toString()));
    }
    setState(() { _otpTarget = (r['target'] ?? '').toString(); _otpInfo = (r['message'] ?? '').toString(); });
  }

  void _openForgot() {
    final idC = TextEditingController(text: _userCtrl.text);
    final npC = TextEditingController(), np2C = TextEditingController(), otpC = TextEditingController();
    String ch = 'email', tgt = '', info = '';
    bool obs = true;
    showDialog(context: context, builder: (ctx) => StatefulBuilder(builder: (ctx, setD) => AlertDialog(
      title: const Text('R\u00e9initialiser le mot de passe'),
      content: SingleChildScrollView(child: Column(mainAxisSize: MainAxisSize.min, children: [
        TextField(controller: idC, decoration: const InputDecoration(labelText: 'Identifiant ou e-mail')),
        const SizedBox(height: 8),
        Row(children: [
          Expanded(child: DropdownButtonFormField<String>(value: ch, items: const [DropdownMenuItem(value: 'email', child: Text('V\u00e9rif. E-mail')), DropdownMenuItem(value: 'whatsapp', child: Text('V\u00e9rif. WhatsApp'))], onChanged: (v) => setD(() => ch = v ?? 'email'))),
          const SizedBox(width: 8),
          ElevatedButton(onPressed: () async {
            final r = await ApiClient.sendOtp({'scope': 'forgot_password', 'channel': ch, 'identifier': idC.text.trim()});
            if (r['whatsapp_url'] != null && r['whatsapp_url'].toString().isNotEmpty) {
              await Clipboard.setData(ClipboardData(text: r['whatsapp_url'].toString()));
            }
            setD(() { tgt = (r['target'] ?? '').toString(); info = (r['message'] ?? '').toString(); });
          }, child: const Text('Envoyer OTP')),
        ]),
        if (info.isNotEmpty) Padding(padding: const EdgeInsets.only(top: 6), child: Text(info, style: const TextStyle(fontSize: 12, color: Colors.teal))),
        TextField(controller: otpC, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'Code OTP (6 chiffres)')),
        TextField(controller: npC, obscureText: obs, decoration: InputDecoration(labelText: 'Nouveau mot de passe (10+ car., maj., chiffre, sp\u00e9cial)', suffixIcon: IconButton(icon: Icon(obs ? Icons.visibility_outlined : Icons.visibility_off_outlined), onPressed: () => setD(() => obs = !obs)))),
        TextField(controller: np2C, obscureText: obs, decoration: InputDecoration(labelText: 'Confirmer le mot de passe', suffixIcon: IconButton(icon: Icon(obs ? Icons.visibility_outlined : Icons.visibility_off_outlined), onPressed: () => setD(() => obs = !obs)))),
      ])),
      actions: [
        TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Annuler')),
        ElevatedButton(onPressed: () async {
          if (npC.text != np2C.text) {
            if (mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(backgroundColor: Colors.red, content: Text('Les deux mots de passe ne correspondent pas.')));
            return;
          }
          final err = await ApiClient.resetPassword(idC.text.trim(), npC.text, otpCode: otpC.text.trim(), otpTarget: tgt);
          if (err != null) {
            if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(backgroundColor: Colors.red, content: Text(err)));
            return;
          }
          if (ctx.mounted) Navigator.pop(ctx);
          if (mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(backgroundColor: Colors.green, content: Text('Mot de passe mis \u00e0 jour apr\u00e8s v\u00e9rification OTP.')));
        }, child: const Text('Valider')),
      ],
    )));
  }

  Widget _field(TextEditingController ctrl, String label, IconData icon, {bool pass = false, TextInputType? kb}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: TextField(
        controller: ctrl, keyboardType: kb,
        obscureText: pass ? _obscure : false,
        decoration: InputDecoration(
          labelText: label,
          prefixIcon: Icon(icon),
          suffixIcon: pass ? IconButton(
            icon: Icon(_obscure ? Icons.visibility_outlined : Icons.visibility_off_outlined),
            onPressed: () => setState(() => _obscure = !_obscure),
          ) : null,
        ),
      ),
    );
  }

  Widget _tabBtn(String label, bool active) {
    return Expanded(child: GestureDetector(onTap: () => setState(() { _isReg = label == 'Inscription'; _err = null; }), child: Container(padding: const EdgeInsets.symmetric(vertical: 10), decoration: BoxDecoration(color: active ? const Color(0xFF0A192F) : Colors.transparent, borderRadius: BorderRadius.circular(20)), child: Text(label, textAlign: TextAlign.center, style: TextStyle(fontWeight: FontWeight.bold, color: active ? const Color(0xFFD4AF37) : const Color(0xFF94A3B8))))));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(backgroundColor: const Color(0xFF0A192F), body: SafeArea(child: Column(children: [
      Padding(padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 16), child: Column(children: [
        ClipRRect(borderRadius: BorderRadius.circular(14), child: Image.asset('assets/icon/app_icon.png', width: 52, height: 52)),
        const SizedBox(height: 6),
        RichText(text: const TextSpan(style: TextStyle(fontSize: 28, fontWeight: FontWeight.w900), children: [TextSpan(text: '\u03b2TAQ', style: TextStyle(color: Color(0xFFD4AF37))), TextSpan(text: '.AI', style: TextStyle(color: Color(0xFF10B981)))])),
        const Text('GLOBAL WEALTH & QUANTITATIVE ANALYTICS', style: TextStyle(color: Color(0xFFD4AF37), fontSize: 9.5, fontWeight: FontWeight.bold)),
      ])),
      Expanded(child: Container(width: double.infinity, decoration: const BoxDecoration(color: const Color(0xFF112240), borderRadius: BorderRadius.vertical(top: Radius.circular(26))),
        child: ListView(padding: const EdgeInsets.fromLTRB(20, 18, 20, 16), children: [
          Container(padding: const EdgeInsets.all(4), decoration: BoxDecoration(color: const Color(0xFF0A192F), borderRadius: BorderRadius.circular(25)), child: Row(children: [_tabBtn('Connexion', false), _tabBtn('Inscription', true)])),
          const SizedBox(height: 14),
          Text(_isReg ? 'Creer votre compte' : 'Bienvenue sur \u03b2TAQ.AI', style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Color(0xFFD4AF37))),
          Text(_isReg ? 'Ouvrez votre cockpit patrimonial BVMT' : 'Accedez a votre cockpit patrimonial', style: const TextStyle(fontSize: 12, color: Colors.white70)),
          const SizedBox(height: 12),
          if (_isReg) ...[
            _field(_nameCtrl, 'Nom complet', Icons.person_outline),
            _field(_userCtrl, 'Identifiant', Icons.alternate_email),
            _field(_mailCtrl, 'Adresse e-mail', Icons.mail_outline, kb: TextInputType.emailAddress),
            _field(_phoneCtrl, 'Telephone (+216...)', Icons.phone_outlined, kb: TextInputType.phone),
            _field(_addrCtrl, 'Adresse', Icons.location_on_outlined),
            DropdownButtonFormField<String>(value: _accType, decoration: InputDecoration(labelText: 'Profil du compte', isDense: true, border: OutlineInputBorder(borderRadius: BorderRadius.circular(10))),
              items: ['Particulier', 'Societe'].map((t) => DropdownMenuItem(value: t == 'Societe' ? 'Soci\u00e9t\u00e9' : t, child: Text(t))).toList(),
              onChanged: (v) => setState(() => _accType = v ?? 'Particulier')),
            const SizedBox(height: 10),
            if (_accType != 'Particulier') ...[_field(_compCtrl, 'Raison sociale', Icons.business), _field(_taxCtrl, 'Matricule Fiscal / RNE', Icons.badge_outlined), _field(_hqCtrl, 'Adresse du siege social', Icons.location_city)],
          ] else _field(_userCtrl, 'Identifiant ou Adresse e-mail', Icons.mail_outline, kb: TextInputType.emailAddress),
          _field(_passCtrl, _isReg ? 'Mot de passe (10+ car., maj., min., chiffre, sp\u00e9cial)' : 'Mot de passe', Icons.lock_outline, pass: true),
                  if (_isReg) _field(_passConfirmCtrl, 'Confirmer le mot de passe', Icons.lock_outline, pass: true),
                  if (_isReg) ...[
                    Row(children: [
                      Expanded(child: DropdownButtonFormField<String>(value: _otpChannel, items: const [DropdownMenuItem(value: 'email', child: Text('V\u00e9rif. E-mail')), DropdownMenuItem(value: 'whatsapp', child: Text('V\u00e9rif. WhatsApp'))], onChanged: (v) => setState(() => _otpChannel = v ?? 'email'))),
                      const SizedBox(width: 8),
                      ElevatedButton(style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF0A192F), foregroundColor: const Color(0xFFD4AF37), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)), padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14)), onPressed: _sendRegOtp, child: const Text('Envoyer OTP')),
                    ]),
                    if (_otpInfo.isNotEmpty) Padding(padding: const EdgeInsets.only(top: 6), child: Text(_otpInfo, style: const TextStyle(fontSize: 12, color: Colors.teal))),
                    _field(_otpCtrl, 'Code OTP (6 chiffres)', Icons.verified_user_outlined),
        _field(_refCtrl, 'Code parrain (optionnel, ex: BTAQ-0001)', Icons.card_giftcard_outlined),
        const Padding(padding: EdgeInsets.only(top: 4), child: Text('Promo-Pass 7 jours Pro offert automatiquement à l\u0027inscription', style: TextStyle(fontSize: 11.5, color: Color(0xFFD4AF37), fontWeight: FontWeight.w600))),
                  ],
          if (!_isReg) Align(alignment: Alignment.centerRight, child: TextButton(onPressed: _openForgot, child: const Text('Mot de passe oubli\u00e9 ?', style: TextStyle(fontSize: 12, color: Color(0xFFD4AF37))))),
          if (_err != null) Padding(padding: const EdgeInsets.only(bottom: 8), child: Text(_err!, style: const TextStyle(color: Colors.red, fontSize: 12))),
          SizedBox(height: 46, child: ElevatedButton(style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF10B981), foregroundColor: Colors.white, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12))),
            onPressed: _busy ? null : _submit, child: _busy ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(color: const Color(0xFF112240), strokeWidth: 2)) : Text(_isReg ? 'Creer mon compte  >' : 'Se connecter  >', style: const TextStyle(fontSize: 14.5, fontWeight: FontWeight.bold)))),
          if (!_isReg) ...[const SizedBox(height: 10), OutlinedButton(style: OutlinedButton.styleFrom(shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12))), onPressed: () => setState(() { _isReg = true; _err = null; }), child: const Text('Creer un compte gratuitement', style: TextStyle(color: Color(0xFFD4AF37), fontWeight: FontWeight.bold)))],
          const SizedBox(height: 14),
          TextButton.icon(
  onPressed: () => Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => const MainShell())),
  icon: const Icon(Icons.explore, color: Color(0xFFD4AF37), size: 18),
  label: const Text('Accès Direct Vitrines (11 Marchés • 0 ms)', style: TextStyle(color: Color(0xFFD4AF37), fontWeight: FontWeight.bold, fontSize: 12)),
),
const SizedBox(height: 6),
const Text('Connexion sécurisée SSL \u2022 11 MENA & African Exchanges \u2022 www.btaq.ai', textAlign: TextAlign.center, style: TextStyle(fontSize: 10.5, color: Colors.white54)),
        ]))),
    ])));
  }
}

