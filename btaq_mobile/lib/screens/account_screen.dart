import '../widgets/referral_promo_card.dart';
import '../widgets/institutional_footer.dart';
import '../services/telemetry_service.dart';
import 'admin_telemetry_screen.dart';
import 'messaging_hub_screen.dart';
import 'broker_orders_screen.dart';
import 'package:flutter/services.dart';
import '../services/local_lock_service.dart';
import 'dart:convert';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import '../services/api_client.dart';
import '../services/app_lock_service.dart';
import 'app_lock_screen.dart';
import '../widgets/pro_widgets.dart';
import 'login_screen.dart';

class AccountScreen extends StatefulWidget {
  const AccountScreen({super.key});
  @override State<AccountScreen> createState() => _AccountScreenState();
}

class _AccountScreenState extends State<AccountScreen> {
  Map<String, dynamic> _u = {}, _pay = {};
  List<Map<String, dynamic>> _adminUsers = []; List<Map<String, dynamic>> _srvNotifs = [];
  int _admPage = 1, _admPages = 1, _admTotal = 0, _notifCount = 0;
  String _admQ = '', _admRole = '', _admStatus = '', _admEx = '';
  Future<void> _loadAdminUsers() async {
    final q = Uri.encodeQueryComponent(_admQ);
    final au = await ApiClient.getAny('/admin/users?page=$_admPage&limit=25&q=$q&role=$_admRole&status=$_admStatus&exchange=$_admEx');
    if (au is Map && au['users'] is List && mounted) {
      setState(() {
        _adminUsers = (au['users'] as List).map((e) => Map<String, dynamic>.from(e)).toList();
        _admTotal = (au['total'] is num) ? (au['total'] as num).toInt() : _adminUsers.length;
        _admPages = (au['pages'] is num) ? (au['pages'] as num).toInt() : 1;
      });
    }
  }
  final _name = TextEditingController(), _email = TextEditingController(), _phone = TextEditingController(), _addr = TextEditingController(), _comp = TextEditingController(), _tax = TextEditingController(), _hq = TextEditingController(), _ref = TextEditingController(); final _pwd = TextEditingController(), _pinCtrl = TextEditingController(); bool _bioLock = false;
  String _accType = 'Particulier', _plan = 'Mensuel Pro (49 TND / 30j)', _method = 'Flouci (Portefeuille Mobile / CIB)', _fileName = '', _fileB64 = '';
  bool _isMig = false, _loading = false;
  static const _plans = {'Pass Flash 48h (7.9 TND)': 7.9, 'Pass Semaine Active 7j (19.9 TND)': 19.9, 'Pass Mois D\u00e9couverte 30j (34.9 TND)': 34.9, 'Pack \u00c9tudiant -50 % (24.5 TND / 30j)': 24.5, 'Mensuel Pro (49 TND / 30j)': 49.0, 'Annuel Pro (450 TND / 365j)': 450.0, 'Pack Institutionnel / Trimestriel (390 TND / 90j)': 390.0};
  static const _methods = ['Flouci (Portefeuille Mobile / CIB)', 'D17 (La Poste Tunisienne / e-Dinar)', 'Virement Bancaire RIB'];

  final _curPwd = TextEditingController();
  final _pwdConfirm = TextEditingController();
  bool _obscurePwd = true;
  final _otpCtrl = TextEditingController();
  String _otpChannel = 'email', _otpTarget = '', _otpInfo = '';
  @override void initState() { super.initState(); _load(); }
  Future<void> _load() async {
    setState(() => _loading = true);
    try {
      final d = await ApiClient.getAuthMe();
      _u = Map<String, dynamic>.from(d['user'] ?? {}); _srvNotifs = (d['service_notifications'] is List) ? (d['service_notifications'] as List).map((e) => Map<String, dynamic>.from(e)).toList() : []; _pay = Map<String, dynamic>.from(d['payment_details'] ?? {});
      _name.text = '${_u['full_name'] ?? ''}'; _email.text = '${_u['email'] ?? ''}'; _phone.text = '${_u['phone'] ?? ''}'; _addr.text = '${_u['address'] ?? ''}';
      _comp.text = '${_u['company_name'] ?? ''}'; _tax.text = '${_u['tax_id'] ?? ''}'; _hq.text = '${_u['hq_address'] ?? ''}';
      final t = '${_u['account_type'] ?? 'Particulier'}';
      _accType = (t == 'Societe' || t == 'Soci\u00e9t\u00e9') ? 'Societe' : 'Particulier';
      TelemetryService.startHeartbeat(username: '${_u['full_name'] ?? _u['email'] ?? 'Membre'}', role: '${_u['role'] ?? 'pro'}', page: '/account');
      if ('${_u['role'] ?? ''}'.toLowerCase() == 'admin') await _loadAdminUsers();
    } catch (_) {}
    try {
      final rA = await ApiClient.getAlertes({'action': 'list'});
      final ovR = await ApiClient.getRaw('/messaging/overview?exchange=${ApiClient.selectedExchange}');
      final ovD = ovR.statusCode < 300 ? jsonDecode(ovR.body) : {};
      final alL = (rA['alertes'] ?? rA['items'] ?? rA['data']) is List ? (rA['alertes'] ?? rA['items'] ?? rA['data']) as List : [];
      final brkL = (ovD is Map && ovD['broker_threads'] is List) ? (ovD['broker_threads'] as List).where((b) => (b['messages'] is List) && (b['messages'] as List).any((m) => (m['sender_role'] ?? '').toString().toUpperCase() == 'COURTIER' && !(m['message'] ?? '').toString().contains('[RAPPEL PRIORITAIRE]') && m['is_archived'] != 1 && m['is_archived'] != true && m['is_confirmed'] != 1)).toList() : [];
      _notifCount = alL.length + brkL.where((b) => (b['status'] ?? '').toString() != 'CONFIRME_CLIENT').length;
    } catch (_) {}
    final sp = await LocalLockService.getPin(); final sb = await LocalLockService.isBioEnabled(); _pinCtrl.text = ''; _bioLock = sb; if (mounted) setState(() => _loading = false);
  }

  Future<void> _pickFile() async {
    final files = await FilePicker.pickFiles(type: FileType.custom, allowedExtensions: ['png', 'jpg', 'jpeg', 'pdf']);
    if (files.isNotEmpty) {
      final bytes = await files.first.readAsBytes();
      if (bytes.length > 5 * 1024 * 1024) {
        if (mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Fichier > 5 Mo refus\u00e9')));
        return;
      }
      setState(() { _fileName = files.first.name; _fileB64 = base64Encode(bytes); });
    }
  }

  Future<void> _save() async {
    final cp = _curPwd.text.trim(), p1 = _pwd.text.trim(), p2 = _pwdConfirm.text.trim();
    if (p1.isNotEmpty && p1 != p2) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(backgroundColor: Colors.red, content: Text('Les deux nouveaux mots de passe ne correspondent pas.')));
      return;
    }
    final r = await ApiClient.updateProfile({'full_name': _name.text, 'account_type': _accType, 'email': _email.text, 'phone': _phone.text, 'address': _addr.text, 'company_name': _comp.text, 'tax_id': _tax.text, 'hq_address': _hq.text, 'target_profile': _u['target_profile'] ?? '', 'current_password': cp, 'new_password': p1, 'otp_code': _otpCtrl.text.trim(), 'otp_target': _otpTarget});
    final res = r.body.isNotEmpty ? jsonDecode(r.body) : {};
    if (r.statusCode >= 300 || res['ok'] == false) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(backgroundColor: Colors.red, content: Text('${res['message'] ?? res['detail'] ?? 'Erreur mise \u00e0 jour'}')));
      return;
    }
    _curPwd.clear(); _pwd.clear(); _pwdConfirm.clear(); _otpCtrl.clear(); _otpInfo = '';
    if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(backgroundColor: Colors.green, content: Text('${res['message'] ?? 'Profil mis \u00e0 jour'}')));
    _load();
  }

  
  static const Map<String, List<dynamic>> _fxMap = {
    'BVMT': ['DT', 1.0], 'TADAWUL': ['SAR', 3.75], 'JSE': ['ZAR', 18.2],
    'EGX': ['EGP', 49.5], 'KWX': ['KWD', 0.307], 'ADX': ['AED', 3.67],
    'CSE': ['MAD', 10.0], 'DFM': ['AED', 3.67], 'QSE': ['QAR', 3.64],
    'BRVM': ['FCFA', 605.0], 'ASE': ['JOD', 0.709],
  };
  String _fmtPlanPrice(double tnd, [String suffix = '']) {
    final ex = ApiClient.selectedExchange.toUpperCase();
    if (ex == 'BVMT' || tnd == 0) return '${tnd == 0 ? "0" : tnd.toStringAsFixed(tnd % 1 == 0 ? 0 : 1)} TND$suffix';
    final usd = (tnd / 3.09) * 1.30;
    final info = _fxMap[ex] ?? ['USD', 1.0];
    final loc = usd * (info[1] as double);
    final locStr = loc >= 100 ? loc.toStringAsFixed(0) : loc.toStringAsFixed(1);
    return '\$${usd.toStringAsFixed(1)} USD$suffix (? $locStr ${info[0]})';
  }

  static const String _trialKey = '1 mois d\'essai gratuit (0 TND / 30j • 1 seule fois)';
  bool get _canSeeTrial => (_u['trial_1m_enabled'] != false) && ((_u['promo_test_used'] ?? 0) == 0);
  Map<String, double> get _activePlans => {
    if (_canSeeTrial) _trialKey: 0.0,'Pass Flash 48h (${_fmtPlanPrice(7.9)})': 7.9, 'Pass Semaine Active 7j (${_fmtPlanPrice(19.9)})': 19.9, 'Pass Mois D?couverte 30j (${_fmtPlanPrice(34.9)})': 34.9, 'Pack ?tudiant -50% (${_fmtPlanPrice(24.5, "/an")})': 24.5, 'Mensuel Pro (${_fmtPlanPrice(49, "/30j")})': 49.0, 'Annuel Pro (${_fmtPlanPrice(450, "/365j")})': 450.0, 'Pack Institutionnel (${_fmtPlanPrice(390, "/90j")})': 390.0};
  List<String> get _activeMethods => ApiClient.selectedExchange.toUpperCase() == 'BVMT' ? _methods : ['Carte Internationale Visa / Mastercard (USD)', 'Virement Bancaire International SWIFT (USD)'];
  Future<void> _upgrade() async {
    if (_plan == _trialKey) {
      final r = await ApiClient.postAny('/auth/activate-trial', {});
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('${r['message'] ?? r['detail'] ?? 'Essai gratuit activ\u00e9'}')));
      await _load();
      return;
    }
    final r = await ApiClient.postAny('/auth/upgrade-proof', {'plan': _plan, 'amount_tnd': _activePlans[_plan] ?? 49.0, 'method': _method, 'reference': _ref.text, 'is_migration': _isMig, 'file_name': _fileName, 'file_b64': _fileB64});
    if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('${r['message'] ?? r['detail'] ?? 'Demande envoy\u00e9e'}')));
  }

  @override Widget build(BuildContext context) {
    if (_loading) return const Center(child: CircularProgressIndicator());
    return ListView(padding: const EdgeInsets.fromLTRB(14, 14, 14, 96), children: [
        Wrap(alignment: WrapAlignment.spaceBetween, crossAxisAlignment: WrapCrossAlignment.center, spacing: 6, runSpacing: 6, children: [
          if ('${_u['role'] ?? ''}'.toLowerCase() == 'admin')
            ActionChip(
              avatar: const Icon(Icons.analytics_outlined, color: kGold, size: 18),
              backgroundColor: kNavy,
              label: const Text('Console Admin', style: TextStyle(color: kGold, fontWeight: FontWeight.bold, fontSize: 12)),
              onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const AdminTelemetryScreen())),
            )
          else const SizedBox.shrink(),
          ActionChip(avatar: const Icon(Icons.notifications_active, color: kGold, size: 18), backgroundColor: kNavy, label: Row(mainAxisSize: MainAxisSize.min, children: [const Text('Notifications & Alertes \u{1F514}', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 12)), if (_notifCount > 0) ...[const SizedBox(width: 6), Container(padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2), decoration: BoxDecoration(color: Colors.redAccent, borderRadius: BorderRadius.circular(10)), child: Text('$_notifCount', style: const TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.bold)))]]), onPressed: () async { final r = await ApiClient.getAlertes({'action': 'list'}); final ovRaw = await ApiClient.getRaw('/messaging/overview?exchange=${ApiClient.selectedExchange}'); final ov = ovRaw.statusCode < 300 ? jsonDecode(ovRaw.body) : {}; final raw = r['alertes'] ?? r['items'] ?? r['data']; final al = raw is List ? raw : []; final brk = (ov is Map && ov['broker_threads'] is List) ? (ov['broker_threads'] as List).where((b) => b['messages'] is List && (b['messages'] as List).any((m) => (m['sender_role'] ?? '').toString().toUpperCase() == 'COURTIER' && !(m['message'] ?? '').toString().contains('[RAPPEL PRIORITAIRE]') && m['is_archived'] != 1 && m['is_archived'] != true && m['is_confirmed'] != 1)).toList() : []; if (mounted) setState(() => _notifCount = al.length + brk.length); if (!context.mounted) return; showDialog(context: context, builder: (ctx) => AlertDialog(title: const Text('Centre de Notifications BVMT'), content: SizedBox(width: 340, child: SingleChildScrollView(child: Column(mainAxisSize: MainAxisSize.min, children: [if (brk.isEmpty && al.isEmpty) const Text('Aucune notification courtier ni alerte seuil.'), ...brk.take(5).map((b) { final m = (b['messages'] as List).where((x) => (x['sender_role'] ?? '').toString().toUpperCase() == 'COURTIER' && !(x['message'] ?? '').toString().contains('[RAPPEL PRIORITAIRE]') && x['is_archived'] != 1 && x['is_archived'] != true).last; return ListTile(dense: true, leading: const Icon(Icons.mark_chat_unread, color: Colors.teal), title: Text('Courtier ${b['ref'] ?? ''} (${b['status'] ?? ''})'), subtitle: Text('${m['message'] ?? ''}${m['executed_amount'] != null ? ' • ${m['executed_amount']} DT' : ''}'), trailing: const Icon(Icons.chevron_right, size: 18), onTap: () { Navigator.pop(ctx); Navigator.push(context, MaterialPageRoute(builder: (_) => const MessagingHubScreen())); }); }), ...al.take(5).map((e) => ListTile(dense: true, leading: const Icon(Icons.notifications, color: kNavy), title: Text('${e['ticker'] ?? ''} (${e['status'] ?? 'ACTIVE'})'), subtitle: Text('Cible: ${e['target_price'] ?? e['seuil'] ?? ''} DT')))]))), actions: [TextButton.icon(onPressed: () async { await ApiClient.postRaw('/messaging/alerts/archive-executed', {}); if (ctx.mounted) Navigator.pop(ctx); await _load(); if (mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Alertes et messages ex\u00e9cut\u00e9s archiv\u00e9s.'))); }, icon: const Icon(Icons.archive_outlined, size: 16), label: const Text('Archiver ex\u00e9cut\u00e9s')), TextButton(onPressed: () { Navigator.pop(ctx); Navigator.push(context, MaterialPageRoute(builder: (_) => const BrokerOrdersScreen())); }, child: const Text('Ordres Courtier')), TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Fermer'))])); })]),
      const SizedBox(height: 6),
      proBanner('${_u['full_name'] ?? _u['username'] ?? 'Client'} (@${_u['username'] ?? ''})', 'Plan: ${(_u['role'] ?? 'free').toString().toUpperCase()} \u2022 Expire: ${_u['subscription_end'] ?? 'Illimit\u00e9'}'),
      proSectionHeader(Icons.person, 'Profil Utilisateur (@${_u['username'] ?? ''})'),
      proCard(Column(children: [
        DropdownButtonFormField<String>(value: _accType, decoration: const InputDecoration(labelText: 'Type de compte'), items: const [DropdownMenuItem(value: 'Particulier', child: Text('Particulier')), DropdownMenuItem(value: 'Societe', child: Text('Soci\u00e9t\u00e9 / Personne Morale'))], onChanged: (v) => setState(() => _accType = v ?? 'Particulier')),
        TextField(controller: _name, decoration: const InputDecoration(labelText: 'Nom Complet')),
        TextField(controller: _email, decoration: const InputDecoration(labelText: 'Email')),
        TextField(controller: _phone, decoration: const InputDecoration(labelText: 'T\u00e9l\u00e9phone')),
        TextField(controller: _addr, decoration: const InputDecoration(labelText: 'Adresse')),
          TextField(controller: _curPwd, obscureText: _obscurePwd, decoration: InputDecoration(labelText: 'Mot de passe actuel (requis si mod. e-mail / mot de passe)', suffixIcon: IconButton(icon: Icon(_obscurePwd ? Icons.visibility_outlined : Icons.visibility_off_outlined), onPressed: () => setState(() => _obscurePwd = !_obscurePwd)))),
          const SizedBox(height: 8),
          TextField(controller: _pwd, obscureText: _obscurePwd, decoration: InputDecoration(labelText: 'Nouveau mot de passe (8+ car., maj., min., chiffre, sp\u00e9cial)', suffixIcon: IconButton(icon: Icon(_obscurePwd ? Icons.visibility_outlined : Icons.visibility_off_outlined), onPressed: () => setState(() => _obscurePwd = !_obscurePwd)))),
          const SizedBox(height: 8),
          TextField(controller: _pwdConfirm, obscureText: _obscurePwd, decoration: InputDecoration(labelText: 'Confirmer le nouveau mot de passe', suffixIcon: IconButton(icon: Icon(_obscurePwd ? Icons.visibility_outlined : Icons.visibility_off_outlined), onPressed: () => setState(() => _obscurePwd = !_obscurePwd)))),
          const SizedBox(height: 10),
          Row(children: [
            Expanded(child: DropdownButtonFormField<String>(value: _otpChannel, items: const [DropdownMenuItem(value: 'email', child: Text('V\u00e9rif. E-mail')), DropdownMenuItem(value: 'whatsapp', child: Text('V\u00e9rif. WhatsApp'))], onChanged: (v) => setState(() => _otpChannel = v ?? 'email'))),
            const SizedBox(width: 8),
            ElevatedButton(onPressed: () async {
              final r = await ApiClient.sendOtp({'scope': 'security_update', 'channel': _otpChannel, 'identifier': (_u['username'] ?? '').toString(), 'email': _email.text.trim(), 'phone': _phone.text.trim()});
              if (r['whatsapp_url'] != null && r['whatsapp_url'].toString().isNotEmpty) {
                await Clipboard.setData(ClipboardData(text: r['whatsapp_url'].toString()));
              }
              setState(() { _otpTarget = (r['target'] ?? '').toString(); _otpInfo = (r['message'] ?? '').toString(); });
            }, child: const Text('Envoyer OTP')),
          ]),
          if (_otpInfo.isNotEmpty) Padding(padding: const EdgeInsets.only(top: 6), child: Text(_otpInfo, style: const TextStyle(fontSize: 12, color: Colors.teal))),
          TextField(controller: _otpCtrl, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'Code OTP (6 chiffres ? requis si mod. e-mail / t\u00e9l. / mdp)')),
        if (_accType == 'Societe') ...[TextField(controller: _comp, decoration: const InputDecoration(labelText: 'Raison Sociale')), TextField(controller: _tax, decoration: const InputDecoration(labelText: 'Matricule Fiscal')), TextField(controller: _hq, decoration: const InputDecoration(labelText: 'Si\u00e8ge Social'))],
        const SizedBox(height: 10),
        SizedBox(width: double.infinity, child: ElevatedButton(style: ElevatedButton.styleFrom(backgroundColor: kNavy, foregroundColor: Colors.white), onPressed: _save, child: const Text('Enregistrer les Modifications'))),
      ])),
      proSectionHeader(Icons.shield_outlined, 'S\u00e9curit\u00e9 & Verrouillage Local (PIN / Face ID)'),
      FutureBuilder<bool>(future: AppLockService.isEnabled(), builder: (_, snap) {
        final on = snap.data ?? false;
        return Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(14), border: Border.all(color: on ? const Color(0xFF10B981) : const Color(0xFFE2E8F0), width: 1.2)),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(children: [
              Container(padding: const EdgeInsets.all(8), decoration: BoxDecoration(color: const Color(0xFF0A192F), borderRadius: BorderRadius.circular(10)), child: Icon(on ? Icons.verified_user : Icons.lock_outline, color: const Color(0xFFD4AF37), size: 18)),
              const SizedBox(width: 10),
              Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(on ? 'Protection Active (PIN / Face ID)' : 'Protection Locale Inactive', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: Color(0xFF0A192F))),
                Text(on ? 'Code PIN hach\u00e9 SHA-256 + biom\u00e9trie' : 'Prot\u00e9gez votre portefeuille par code PIN 4 chiffres', style: const TextStyle(fontSize: 11, color: Color(0xFF64748B))),
              ])),
              Container(padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3), decoration: BoxDecoration(color: on ? const Color(0xFFD1FAE5) : const Color(0xFFF1F5F9), borderRadius: BorderRadius.circular(20)), child: Text(on ? 'ACTIF' : 'OFF', style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: on ? const Color(0xFF065F46) : const Color(0xFF64748B)))),
            ]),
            const SizedBox(height: 12),
            Row(children: [
              Expanded(child: SizedBox(height: 36, child: ElevatedButton.icon(
                style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF0A192F), foregroundColor: const Color(0xFFD4AF37), elevation: 0, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10))),
                icon: const Icon(Icons.dialpad, size: 15),
                label: Text(on ? 'Modifier le PIN' : 'D\u00e9finir PIN & Face ID', style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600)),
                onPressed: () async { await Navigator.push(context, MaterialPageRoute(builder: (_) => const AppLockScreen(setupMode: true))); if (mounted) setState(() {}); },
              ))),
              if (on) ...[
                const SizedBox(width: 8),
                SizedBox(height: 36, child: OutlinedButton(
                  style: OutlinedButton.styleFrom(foregroundColor: const Color(0xFFDC2626), side: const BorderSide(color: Color(0xFFFECACA)), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10))),
                  onPressed: () async { await AppLockService.disable(); if (mounted) setState(() {}); },
                  child: const Text('D\u00e9sactiver', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600)),
                )),
              ],
            ]),
          ]),
        );
      }),
      proSectionHeader(Icons.workspace_premium, 'Abonnements & Justification de Paiement'),
      proCard(Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        DropdownButtonFormField<bool>(value: _isMig, decoration: const InputDecoration(labelText: 'Type d\'op\u00e9ration'), items: const [DropdownMenuItem(value: false, child: Text('Renouveler mon abonnement actuel')), DropdownMenuItem(value: true, child: Text('Migrer vers une autre formule'))], onChanged: (v) => setState(() => _isMig = v ?? false)),
        DropdownButtonFormField<String>(isExpanded: true, value: _activePlans.containsKey(_plan) ? _plan : _activePlans.keys.first, decoration: const InputDecoration(labelText: 'Formule souhait\u00e9e'), items: _activePlans.keys.map((k) => DropdownMenuItem(value: k, child: Text(k, overflow: TextOverflow.ellipsis))).toList(), onChanged: (v) => setState(() => _plan = v ?? _plan)),
        DropdownButtonFormField<String>(isExpanded: true, value: _activeMethods.contains(_method) ? _method : _activeMethods.first, decoration: const InputDecoration(labelText: 'Moyen de r\u00e8glement'), items: _activeMethods.map((m) => DropdownMenuItem(value: m, child: Text(m))).toList(), onChanged: (v) => setState(() => _method = v ?? _method)),
        const SizedBox(height: 4),
        Text('Flouci: ${_pay['flouci_number'] ?? ''} \u2022 D17: ${_pay['d17_number'] ?? ''}', style: const TextStyle(fontSize: 11, color: Colors.black54)),
        TextField(controller: _ref, decoration: const InputDecoration(labelText: 'R\u00e9f\u00e9rence Transaction / Re\u00e7u')),
        const SizedBox(height: 8),
        OutlinedButton.icon(onPressed: _pickFile, icon: const Icon(Icons.upload_file), label: Text(_fileName.isEmpty ? 'Joindre justificatif (PNG/JPG/PDF, max 5 Mo)' : 'Fichier: $_fileName')),
        const SizedBox(height: 10),
        SizedBox(width: double.infinity, child: ElevatedButton(style: ElevatedButton.styleFrom(backgroundColor: kGold, foregroundColor: kNavy), onPressed: _upgrade, child: Text(_plan == _trialKey ? 'Activer 1 mois d\'essai gratuit (1 seule fois)' : 'Valider Abonnement & Justificatif', style: const TextStyle(fontWeight: FontWeight.bold)))),
        const SizedBox(height: 12), ReferralPromoCard(user: _u, notifications: _srvNotifs),
      ])),
      if ('${_u['role'] ?? ''}'.toLowerCase() == 'admin') ...[
          proSectionHeader(Icons.admin_panel_settings, 'Administration des Comptes ($_admTotal)'),
          proCard(Column(children: [
            Row(children: [
              Expanded(child: Text('Offre Essai Gratuit 1 mois : ${_u['trial_1m_enabled'] == false ? 'SUPPRIM\u00c9E' : 'ACTIVE (1x/compte)'}', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12, color: _u['trial_1m_enabled'] == false ? Colors.red.shade700 : Colors.green.shade800))),
              OutlinedButton.icon(
                onPressed: () async { final next = _u['trial_1m_enabled'] == false; await ApiClient.postAny('/admin/trial-offer/toggle', {'enabled': next}); await _load(); },
                icon: Icon(_u['trial_1m_enabled'] == false ? Icons.restore : Icons.delete_outline, size: 16, color: _u['trial_1m_enabled'] == false ? Colors.green : Colors.red),
                label: Text(_u['trial_1m_enabled'] == false ? 'R\u00e9activer l\'offre' : 'Supprimer l\'offre', style: TextStyle(fontSize: 12, color: _u['trial_1m_enabled'] == false ? Colors.green.shade800 : Colors.red.shade700)),
              ),
            ]),
            const Divider(height: 16),
            TextField(decoration: const InputDecoration(prefixIcon: Icon(Icons.search), hintText: 'Rechercher identifiant, nom ou email...', isDense: true, border: OutlineInputBorder()), onChanged: (v) { _admQ = v; _admPage = 1; _loadAdminUsers(); }),
            const SizedBox(height: 8),
            Row(children: [
              Expanded(child: DropdownButton<String>(isExpanded: true, iconEnabledColor: const Color(0xFFD4AF37), value: _admRole, items: const [DropdownMenuItem(value: '', child: Text('Tous r\u00f4les', style: const TextStyle(color: Color(0xFF0A192F), fontWeight: FontWeight.bold, fontSize: 13))), DropdownMenuItem(value: 'pro', child: Text('Pro')), DropdownMenuItem(value: 'moderator', child: Text('Mod\u00e9rateur')), DropdownMenuItem(value: 'admin', child: Text('Admin'))], onChanged: (v) { setState(() { _admRole = v ?? ''; _admPage = 1; }); _loadAdminUsers(); })),
              const SizedBox(width: 10),
              Expanded(child: DropdownButton<String>(isExpanded: true, iconEnabledColor: const Color(0xFFD4AF37), value: _admStatus, items: const [DropdownMenuItem(value: '', child: Text('Tous statuts', style: const TextStyle(color: Color(0xFF0A192F), fontWeight: FontWeight.bold, fontSize: 13))), DropdownMenuItem(value: '1', child: Text('Actifs')), DropdownMenuItem(value: '0', child: Text('Suspendus'))], onChanged: (v) { setState(() { _admStatus = v ?? ''; _admPage = 1; }); _loadAdminUsers(); })),
        const SizedBox(width: 8),
        Expanded(child: DropdownButton<String>(isExpanded: true, iconEnabledColor: const Color(0xFFD4AF37), value: _admEx, items: const [DropdownMenuItem(value: '', child: Text('Bourses', style: const TextStyle(color: Color(0xFF0A192F), fontWeight: FontWeight.bold, fontSize: 13))), DropdownMenuItem(value: 'BVMT', child: Text('BVMT')), DropdownMenuItem(value: 'TADAWUL', child: Text('Tadawul')), DropdownMenuItem(value: 'ADX', child: Text('ADX')), DropdownMenuItem(value: 'DFM', child: Text('DFM'))], onChanged: (v) { setState(() { _admEx = v ?? ''; _admPage = 1; }); _loadAdminUsers(); })),
            ]),
            Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
              TextButton.icon(onPressed: _admPage > 1 ? () { setState(() => _admPage--); _loadAdminUsers(); } : null, icon: const Icon(Icons.chevron_left), label: const Text('Pr\u00e9c.')),
              Text('Page $_admPage / $_admPages (25 / page)', style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600)),
              TextButton.icon(onPressed: _admPage < _admPages ? () { setState(() => _admPage++); _loadAdminUsers(); } : null, icon: const Icon(Icons.chevron_right), label: const Text('Suiv.')),
            ]),
          ])),
          ..._adminUsers.map((usr) => proCard(Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(children: [
              Expanded(child: Text('${usr['username']} (${usr['full_name']})', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13.5))),
              Container(padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2), decoration: BoxDecoration(color: (usr['is_active'] == 1 ? Colors.green : Colors.red).withValues(alpha: 0.12), borderRadius: BorderRadius.circular(8)), child: Text(usr['is_active'] == 1 ? 'Actif' : 'Suspendu', style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: usr['is_active'] == 1 ? Colors.green.shade800 : Colors.red.shade800))),
            ]),
            Text('${usr['email']} | Abo: ${(usr['subscription_end'] ?? '').toString().isEmpty ? 'Illimit\u00e9' : usr['subscription_end']} ? ${usr['exchange'] ?? 'BVMT'}', style: const TextStyle(fontSize: 11.5, color: Colors.black54)),
            const SizedBox(height: 6),
            Wrap(spacing: 8, runSpacing: 6, crossAxisAlignment: WrapCrossAlignment.center, children: [
              DropdownButton<String>(value: ['pro', 'moderator', 'admin'].contains(usr['role']) ? usr['role'] : 'pro', items: const [DropdownMenuItem(value: 'pro', child: Text('Pro')), DropdownMenuItem(value: 'moderator', child: Text('Mod\u00e9rateur')), DropdownMenuItem(value: 'admin', child: Text('Admin'))], onChanged: (v) async { if (v != null) { await ApiClient.postAny('/admin/users/${usr['id']}/update', {'role': v}); _load(); } }),
              OutlinedButton(onPressed: () async { await ApiClient.postAny('/admin/users/${usr['id']}/update', {'is_active': usr['is_active'] == 1 ? 0 : 1}); _load(); }, child: Text(usr['is_active'] == 1 ? 'Suspendre' : 'Activer')),
              OutlinedButton(onPressed: () async { final pc = TextEditingController(); final sc = TextEditingController(text: '${usr['subscription_end'] ?? ''}'); await showDialog(context: context, builder: (ctx) => AlertDialog(title: Text('G\u00e9rer ${usr['username']}'), content: Column(mainAxisSize: MainAxisSize.min, children: [TextField(controller: pc, obscureText: true, decoration: const InputDecoration(labelText: 'Nouveau mot de passe (min 6 car.)')), TextField(controller: sc, decoration: const InputDecoration(labelText: 'Fin abonnement (AAAA-MM-JJ)'))]), actions: [TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Annuler')), ElevatedButton(onPressed: () async { await ApiClient.postAny('/admin/users/${usr['id']}/update', {'new_password': pc.text, 'subscription_end': sc.text}); if (ctx.mounted) Navigator.pop(ctx); _load(); }, child: const Text('Enregistrer'))])); }, child: const Text('MDP / Abo')),
            ]),
          ]))),
        ],
        if ('${_u['role'] ?? ''}'.toLowerCase() == 'admin') ElevatedButton.icon(style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF1B2E4B), foregroundColor: const Color(0xFFD4AF37)), onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const AdminTelemetryScreen())), icon: const Icon(Icons.analytics_outlined), label: const Text('Console Admin • Live & GitHub')),
        const SizedBox(height: 8),
        TextButton.icon(onPressed: () async { await ApiClient.clearToken(); if (mounted) Navigator.pushAndRemoveUntil(context, MaterialPageRoute(builder: (_) => const LoginScreen()), (_) => false); }, icon: const Icon(Icons.logout, color: Colors.red), label: const Text('Se d\u00e9connecter', style: TextStyle(color: Colors.red))),
          const InstitutionalFooter(),
    ]);
  }
}
