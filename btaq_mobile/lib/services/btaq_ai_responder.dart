import 'api_client.dart';

class BtaqAiResponder {
  static const String whatsappGroupUrl = 'https://chat.whatsapp.com/GqLS8oM9v8TKrXEB8isvJt?s=cl&p=a&iam=2';

  static String _lang(String s) {
    if (RegExp(r'[\u0600-\u06FF]').hasMatch(s)) return 'ar';
    if (RegExp(r'\b(how|what|why|price|stock|bank|banks|market|slow|error|help|benefits|share|invest|quote|hello|hi|pay|student|safe|broker|buy|install)\b', caseSensitive: false).hasMatch(s)) return 'en';
    return 'fr';
  }

  static Future<String> reply({required String category, required String question, bool isForum = true, String? serverReply}) async {
    if (serverReply != null && serverReply.trim().isNotEmpty) return serverReply.trim();
    final lang = _lang(question), low = question.toLowerCase(), now = DateTime.now();
    final closed = now.weekday >= 6 || now.hour < 9 || now.hour >= 15;
    const banks = {'BIAT', 'BT', 'ATB', 'AB', 'ATTIJARI', 'BH', 'AMEN', 'STB', 'BNA', 'UBCI', 'UIB', 'WIFAK'};
    String quote = ''; List<String> bankList = [], topList = [];
    try {
      final ob = await ApiClient.getOrderbook(), mv = await ApiClient.getAny('/market/movers-signals');
      final items = <dynamic>[...(ob['items'] is List ? ob['items'] as List : []), ...(mv is Map ? [...(mv['gainers'] is List ? mv['gainers'] as List : []), ...(mv['losers'] is List ? mv['losers'] as List : [])] : [])];
      final seen = <String>{};
      for (final it in items) {
        if (it is! Map) continue;
        final tk = '${it['marketMnemo'] ?? it['ticker'] ?? it['symbol'] ?? ''}'.toUpperCase().trim();
        if (tk.length < 2 || !seen.add(tk)) continue;
        final numPx = num.tryParse('${it['marketLastTradePrice'] ?? it['marketPrevClose'] ?? it['last_price'] ?? it['cours'] ?? it['price']}');
        if (numPx == null || numPx <= 0) continue;
        final numChg = num.tryParse('${it['marketVarPrevClose'] ?? it['change_pct'] ?? it['variation'] ?? 0}') ?? 0;
        final txt = '$tk : ${numPx.toStringAsFixed(3)} TND (${numChg >= 0 ? '+' : ''}${numChg.toStringAsFixed(2)} %)';
        if (RegExp('\\b${RegExp.escape(tk.toLowerCase())}\\b').hasMatch(low)) { quote = txt; break; }
        if (banks.contains(tk) && bankList.length < 5) bankList.add(txt);
        if (topList.length < 4) topList.add(txt);
      }
    } catch (_) {}
    final ctaFr = "\n👉 Besoin d'un accompagnement ? Contactez un Conseiller Privé (ticket ci-dessous) ou rejoignez notre Groupe WhatsApp.\nPour mieux profiter de nos services, veuillez vous abonner à notre plateforme. (Outil d'aide à la décision, non-conseil en investissement.)";
    final ctaEn = "\n👉 Need tailored guidance? Reach a Private Advisor (ticket below) or join our WhatsApp Community.\nTo get the most out of our services, please subscribe to our platform. (Decision-support tool only, not investment advice.)";
    final ctaAr = "\n👉 هل ترغب في مرافقة شخصية؟ تواصل مع مستشار خاص (عبر التذكرة أدناه) أو انضم إلى مجموعة واتساب.\nللاستفادة بشكل أفضل من خدماتنا، يرجى الاشتراك في منصتنا. (أداة مساعدة على اتخاذ القرار وليست استشارة استثمارية.)";
    final stFr = closed ? " (Marché fermé — dernière clôture)" : " (Séance en cours)";
    final stEn = closed ? " (Market closed — last close)" : " (Live session)";
    final stAr = closed ? " (السوق مغلق — آخر سعر إغلاق)" : " (جلسة التداول جارية)";

    if (RegExp(r'install|télécharg|telecharg|apk|android|iphone|ios|download|تثبيت|تحميل').hasMatch(low)) {
      return lang == 'ar' ? '📲 طريقة تثبيت βTAQ.AI:\n• على أندرويد: قم بتحميل ملف التثبيت الرسمي (APK) وفعّل خيار "تثبيت التطبيقات من مصادر غير معروفة" في إعدادات الهاتف.\n• على الويب / iOS: افتح المنصة في المتصفح واضغط على "إضافة إلى الشاشة الرئيسية".\nتواصل مع مستشار خاص أدناه لأي مساعدة.' : (lang == 'en' ? '📲 How to install βTAQ.AI:\n• Android: Download the official APK package and enable "Install from unknown sources" in your settings.\n• Web / iOS: Open the platform in your browser and tap "Add to Home Screen".\nOpen a Private Advisor ticket below if needed.' : '📲 Comment installer βTAQ.AI :\n• Sur Android : Téléchargez le fichier officiel (APK) et autorisez « Sources inconnues » dans les paramètres de votre téléphone.\n• Sur Web / iOS : Ouvrez la plateforme dans votre navigateur puis sélectionnez « Ajouter à l\'écran d\'accueil ».\nBesoin d\'aide ? Ouvrez un ticket Conseiller Privé ci-dessous.');
    }
    if (RegExp(r'merde|nul|arnaque|bad|scam|useless|سيئ|فاشل').hasMatch(low)) {
      return lang == 'ar' ? 'شكراً لصراحتك. كل ملاحظة تساعدنا على التطور. جرب محاكي CEA أو الحساب الافتراضي مجاناً وبدون مخاطرة، أو تواصل مع مستشار خاص أدناه.' : (lang == 'en' ? 'Thank you for your candid feedback. Every comment helps us improve. Test our free CEA Simulator or Virtual Account with zero risk, or contact a Private Advisor below.' : 'Merci pour votre franchise. Chaque retour nous aide à progresser. Testez gratuitement le Simulateur CEA ou le Compte Virtuel sans risque, ou échangez avec un Conseiller Privé ci-dessous.');
    }
    if (RegExp(r'lent|bug|erreur|panne|slow|error|load|بطيء|خطأ|مشكلة').hasMatch(low)) {
      return lang == 'ar' ? 'نعتذر عن هذا التأخير. عند التشغيل الأول، يحتاج الخادم السحابي إلى 30–60 ثانية للتهيئة: اضغط على تحديث. يمكنك فتح تذكرة مستشار خاص أدناه.' : (lang == 'en' ? 'We apologize for the delay. On first launch, our secure cloud server takes 30–60s to wake up: please tap Refresh. You can also open a Private Advisor ticket below.' : 'Toutes nos excuses pour ce délai. Au premier démarrage, notre serveur sécurisé nécessite 30 à 60 s d\'initialisation : cliquez sur Actualiser. Vous pouvez aussi ouvrir un ticket Conseiller Privé ci-dessous.');
    }
    if (RegExp(r'quelle action acheter|quel titre acheter|gagner vite|tuyau|conseil d.achat|what stock to buy|buy now|ماذا أشتري|ربح سريع').hasMatch(low)) {
      return lang == 'ar' ? 'التزاماً بقواعد السوق، لا تقدم βTAQ.AI توصيات شراء أو بيع. استخدم رادار التنبيهات، التحليل الفني وتوقعات مونت كارلو لتبني قرارك باستقلالية.$ctaAr' : (lang == 'en' ? 'In compliance with market rules, βTAQ.AI never issues buy/sell instructions. Use our Alert Radar, Technical Analysis, and Monte Carlo projections to decide independently.$ctaEn' : 'Conformément aux règles de marché, βTAQ.AI ne donne jamais d\'ordre d\'achat ou de vente. Utilisez notre Radar d\'Alertes, l\'Analyse Technique et les projections Monte Carlo pour décider en toute autonomie.$ctaFr');
    }
    if (RegExp(r'securit|sécurit|argent|courtier|intermediaire|intermédiaire|inpdp|confiance|safe|broker|custody|أمان|أموال|وسيط').hasMatch(low)) {
      return lang == 'ar' ? 'βTAQ.AI منصة ذكاء مالي وليست وسيطاً بالبورصة: أموالك تبقى دائماً لدى وسيطك المعتمد من CMF. بياناتك محمية وفق قانون حماية المعطيات (INPDP) ورمز PIN محلي.$ctaAr' : (lang == 'en' ? 'βTAQ.AI is an AI analytics platform, not a broker: your funds always stay with your CMF-licensed intermediary. Your data is secured under INPDP law and local PIN protection.$ctaEn' : 'βTAQ.AI est une plateforme d\'intelligence financière et non un courtier : vos fonds restent toujours chez votre intermédiaire agréé CMF. Vos données sont protégées (loi INPDP, code PIN local).$ctaFr');
    }
    if (RegExp(r'gratuit ailleurs|pourquoi payer|site bvmt|déjà gratuit|free elsewhere|why pay|مجاني').hasMatch(low)) {
      return lang == 'ar' ? 'الأسعار الخام لا تكفي لاتخاذ القرار: βTAQ.AI تمنحك القيمة المضافة عبر حساب الوفورات الضريبية (CEA)، صافي الأرباح (RAS 10%)، وتوقعات مونت كارلو ومخاطر VaR 95%.$ctaAr' : (lang == 'en' ? 'Raw quotes alone are not enough: βTAQ.AI delivers real value through CEA tax optimization, net dividend calculations (10% WHT), Monte Carlo cones, and 95% VaR metrics.$ctaEn' : 'Les cours bruts ne suffisent pas : βTAQ.AI apporte l\'intelligence décisionnelle (économie d\'impôt CEA, dividende net après RAS 10 %, cônes Monte Carlo et alertes VaR 95 %).$ctaFr');
    }
    if (RegExp(r'payer|paiement|carte|tnd|dinar|moyen|payment|card|دفع|بطاقة|دينار|etudiant|étudiant|student|طالب|institution|entreprise|مؤسسة').hasMatch(low)) {
      return lang == 'ar' ? 'جميع الباقات متاحة بالدينار التونسي (TND) في حسابي: مجاني (0 TND)، Pass Pro (من 7.9 TND)، باقة الطالب (24.5 TND/سنة)، Pro الشهري (49 TND)، السنوي (450 TND) والمؤسساتي (149 TND).$ctaAr' : (lang == 'en' ? 'All plans are priced in TND in My Account: Free (0 TND), Pass Pro (from 7.9 TND), Student Pack (24.5 TND/yr), Pro Monthly (49 TND), Annual (450 TND), Institutional (149 TND/mo).$ctaEn' : 'Toutes nos formules sont en TND dans Mon Compte : Découverte (0 TND), Pass Pro (dès 7,9 TND déductible), Étudiant (24,5 TND/an), Pro (49 TND/mois), Annuel (450 TND) et Institutionnel (149 TND/mois).$ctaFr');
    }
    if (RegExp(r'golfe|tadawul|saoudi|dubai|dubaï|adx|dfm|emirats|gulf|saudi|الخليج|السعودية|دبي').hasMatch(low)) {
      return lang == 'ar' ? 'تغطي βTAQ.AI بورصة تونس (BVMT) وأسواق الخليج (تداول السعودية، أبوظبي ADX، ودبي DFM) مع محول عملات مدمج وقواعد الاستثمار الأجنبي.$ctaAr' : (lang == 'en' ? 'βTAQ.AI covers both BVMT and Gulf markets (Saudi Tadawul, Abu Dhabi ADX, Dubai DFM) with built-in currency conversion and foreign access rules.$ctaEn' : 'βTAQ.AI couvre la BVMT ainsi que les marchés du Golfe (Tadawul Arabie Saoudite, ADX Abou Dhabi, DFM Dubaï) avec conversion de devises intégrée.$ctaFr');
    }
    if (RegExp(r'opcvm|fcp|sicav|charia|islamique|halal|wifak|zitouna|fund|islamic|صناديق|إسلامي|شرعي').hasMatch(low)) {
      return lang == 'ar' ? 'يمكنك متابعة صناديق الاستثمار (OPCVM/FCP) المعتمدة من CMF وكذلك الأسهم والصناديق المتوافقة مع الشريعة (مثل بنك الوفاق) مباشرة في واجهة السوق.$ctaAr' : (lang == 'en' ? 'Track CMF-licensed mutual funds (OPCVM/FCP) as well as Sharia-compliant equities and funds (such as Wifak) directly in the Market Showcase.$ctaEn' : 'Suivez l\'univers des OPCVM / FCP agréés CMF ainsi que les valeurs et fonds conformes à la Charia (ex. Wifak) directement depuis la Vitrine.$ctaFr');
    }
    if (quote.isNotEmpty) {
      return lang == 'ar' ? 'السعر$stAr — $quote. استعرض مؤشرات بولينجر ومخاطر VaR وتوقعات مونت كارلو في التحليل الفني.$ctaAr' : (lang == 'en' ? 'Quote$stEn — $quote. Explore Bollinger Bands (20,2), 95% VaR, and Monte Carlo cones in Technical Analysis.$ctaEn' : 'Cotation$stFr — $quote. Retrouvez ses bandes de Bollinger (20,2), sa VaR 95 % et son cône Monte Carlo dans Analyse Technique.$ctaFr');
    }
    if (RegExp(r'banque|bancaire|bank|banks|بنك|بنوك|البنوك').hasMatch(low)) {
      final s = bankList.isNotEmpty ? bankList.join(' | ') : 'BIAT, BT, ATB, BH, STB, AB, UIB, BNA';
      return lang == 'ar' ? 'أسعار أسهم البنوك التونسية$stAr : $s. افتح Spot BVMT أو التحليل الفني للمقارنة.$ctaAr' : (lang == 'en' ? 'Tunisian banking stocks$stEn: $s. Open Spot BVMT or Technical Analysis to compare ratios.$ctaEn' : 'Cotations des banques tunisiennes$stFr : $s. Ouvrez Spot BVMT ou Analyse Technique pour comparer leurs indicateurs.$ctaFr');
    }
    if (topList.isNotEmpty && RegExp(r'cours|prix|action|bourse|indice|price|stock|market|سعر|اسهم|أسهم|بورصة').hasMatch(low)) {
      final s = topList.join(' | ');
      return lang == 'ar' ? 'أسعار السوق$stAr : $s. افتح Spot BVMT للتفاصيل.$ctaAr' : (lang == 'en' ? 'Market quotes$stEn: $s. Open Spot BVMT for full details.$ctaEn' : 'Cotations du marché$stFr : $s. Ouvrez Spot BVMT pour le détail complet.$ctaFr');
    }
    if (RegExp(r'cea|impot|impôt|fiscal|tax|dividende|ضريبة|ادخار').hasMatch(low)) {
      return lang == 'ar' ? 'يتيح حساب الادخار في الأسهم (CEA) تخفيضاً ضريبياً (تجميد 5 سنوات) وتخضع الأرباح لاقتطاع بـ 10%. احسب وفوراتك في محاكي CEA.$ctaAr' : (lang == 'en' ? 'The CEA Equity Savings Account offers tax deductions (5-year lock-in) and Tunisian dividends carry a 10% withholding tax. Estimate your savings in the CEA Simulator.$ctaEn' : 'Le Compte Épargne en Actions (CEA) offre une déduction fiscale (blocage 5 ans) et les dividendes supportent une RAS de 10 %. Chiffrez votre gain sur le Simulateur CEA.$ctaFr');
    }
    if (RegExp(r'^\s*(bonjour|bonsoir|salut|coucou|hello|hi|salam|مرحبا|السلام)\s*[!?.]*$').hasMatch(low)) {
      return lang == 'ar' ? 'مرحباً بك في مجتمع βTAQ.AI! يسعدني مساعدتك في متابعة أسعار البورصة، محاكاة التوفير الضريبي (CEA)، أو ربطك بمستشار خاص ومجموعة واتساب أدناه.' : (lang == 'en' ? 'Welcome to the βTAQ.AI community! I am here to help you track market quotes, simulate CEA tax savings, or connect you with a Private Advisor and our WhatsApp group below.' : 'Bonjour et bienvenue sur βTAQ.AI ! Je suis à votre disposition pour consulter les cotations, simuler vos économies d\'impôt (CEA) ou vous mettre en relation avec un Conseiller Privé et notre groupe WhatsApp ci-dessous.');
    }
    return lang == 'ar'
        ? '🚀 لماذا تختار βTAQ.AI؟ منصتك الذكية للبورصة (BVMT وأسواق الخليج) تجمع 4 فرص ملموسة:\n• 1) ربح ضريبي فوري عبر محاكي CEA واحتساب صافي الأرباح (RAS 10%).\n• 2) قرارات مدعومة بالذكاء الاصطناعي (مونت كارلو، بولينجر، شارب، VaR 95%).\n• 3) تدريب بدون مخاطرة في الحساب الافتراضي.\n• 4) باقات مرنة للجميع: مجاني (0 TND)، Pass Pro (من 7.9 TND)، الطالب (24.5 TND/سنة)، Pro الشهري (49 TND) والسنوي (450 TND).$ctaAr'
        : (lang == 'en'
            ? '🚀 Why adopt βTAQ.AI? Your AI financial cockpit (BVMT & Gulf markets) unlocks 4 concrete opportunities:\n• 1) Immediate Tax Savings via the CEA Simulator & net dividend calculator (10% WHT).\n• 2) Institutional-Grade AI (Monte Carlo cones, Bollinger Bands, Sharpe, 95% VaR & UCITS 10% caps).\n• 3) Zero-Risk Training on the Virtual Account.\n• 4) Accessible Plans: Free (0 TND), Pass Pro (from 7.9 TND), Student (24.5 TND/yr), Pro Monthly (49 TND), Annual (450 TND).$ctaEn'
            : '🚀 Pourquoi adopter βTAQ.AI ? Votre cockpit financier IA (BVMT & marchés du Golfe) vous offre 4 opportunités concrètes :\n• 1) Gain fiscal immédiat via le Simulateur CEA et le calcul de dividende net (RAS 10 %).\n• 2) Puissance IA institutionnelle (cônes Monte Carlo, Bollinger, Sharpe, VaR 95 % et plafonds UCITS 10 %).\n• 3) Apprentissage sans risque sur le Compte Virtuel.\n• 4) Formules accessibles : Découverte (0 TND), Pass Pro (dès 7,9 TND), Étudiant (24,5 TND/an), Pro Mensuel (49 TND), Annuel (450 TND).$ctaFr');
  }
}
