class ExchangeProfilesData {
  static Map<String, dynamic> forCode(String code) => profiles[code] ?? profiles['BVMT']!;
  static const Map<String, Map<String, dynamic>> profiles = {
    'BVMT': {
      'country': 'Tunisie', 'currency': 'TND', 'dec': 3, 'days': 'Lun–Ven (09h00 – 14h10)', 'idxName': 'TUNINDEX', 'idxVal': 19373.720, 'idxChg': -0.28,
      'statVal': '~26,4 Md TND de capitalisation', 'statSub': 'Taux directeur BCT : 8,00 % • Règlement T+3 • Seuil ±6,09 %',
      'laws': ['Loi n° 94-117 : Réorganisation du marché financier sous contrôle du CMF.', 'Loi n° 96-112 (CEA) : Déduction fiscale jusqu’à 100 000 TND/an (blocage 5 ans).', 'Étrangers : Participation libre jusqu’à 49,99 % sans agrément et libre rapatriement.'],
      'stocks': [['BIAT', 'Banque Int. Arabe de Tunisie', 98.500, 0.82], ['SFBT', 'SFBT Tunisie', 12.800, -0.39], ['TJARI', 'Attijari Bank Tunisie', 54.200, 1.12]],
    },
    'CSE': {
      'country': 'Maroc', 'currency': 'MAD', 'dec': 2, 'days': 'Lun–Ven (09h30 – 15h30)', 'idxName': 'MASI', 'idxVal': 16153.36, 'idxChg': -0.08,
      'statVal': '942,6 Md MAD (~104,5 Md USD)', 'statSub': '3e place financière d’Afrique • Règlement T+3 • Variation ±10 %',
      'laws': ['Dahir portant loi n° 1-93-211 : Cadre légal de la Bourse et supervision AMMC.', 'Instruction des Changes : Compte en dirhams convertibles avec rapatriement garanti.', 'Fiscalité étrangers : 0 % d’impôt sur les plus-values de cession cotées.'],
      'stocks': [['ATW', 'Attijariwafa Bank', 585.00, 1.21], ['MNG', 'Managem', 2890.00, 2.05], ['IAM', 'Maroc Telecom', 96.40, -0.21]],
    },
    'EGX': {
      'country': 'Égypte', 'currency': 'EGP', 'dec': 2, 'days': 'Dim–Jeu (10h00 – 14h30)', 'idxName': 'EGX 30', 'idxVal': 50302.90, 'idxChg': 2.65,
      'statVal': '~2 250 Md EGP (~73,8 Md USD)', 'statSub': '250+ sociétés cotées • Règlement T+2 • Variation ±20 %',
      'laws': ['Loi n° 95/1992 (Capital Market Law) : Régulation par la FRA.', 'Loi Investissement n° 72/2017 : Accès 100 % libre via dépositaire MCDR et rapatriement garanti.', 'Fiscalité non-résidents : Retenue à la source plafonnée à 5 % sur les dividendes.'],
      'stocks': [['COMI', 'Commercial Int. Bank (CIB)', 84.50, 1.44], ['TMGH', 'Talaat Moustafa Group', 58.20, 0.95], ['EAST', 'Eastern Company', 29.10, -0.34]],
    },
    'ASE': {
      'country': 'Jordanie', 'currency': 'JOD', 'dec': 3, 'days': 'Dim–Jeu (10h00 – 12h45)', 'idxName': 'ASEGI', 'idxVal': 4101.840, 'idxChg': -0.25,
      'statVal': '~18,1 Md JOD (~25,5 Md USD)', 'statSub': 'Ancrage fixe 1 JOD = 1,4104 USD • Règlement T+2 • Variation ±5 %',
      'laws': ['Loi sur les valeurs mobilières n° 18/2017 : Supervision par la JSC.', 'Loi Investissement n° 21/2022 : Libre transfert des capitaux et bénéfices en devises.', 'Fiscalité non-résidents : 0 % de retenue à la source sur les dividendes.'],
      'stocks': [['ARBK', 'Arab Bank PLC', 4.420, 0.45], ['JOPH', 'Jordan Phosphate Mines', 13.850, 1.61], ['APOT', 'Arab Potash Co.', 28.900, 0.28]],
    },
    'TADAWUL': {
      'country': 'Arabie Saoudite', 'currency': 'SAR', 'dec': 2, 'days': 'Dim–Jeu (10h00 – 15h00)', 'idxName': 'TASI', 'idxVal': 9750.13, 'idxChg': -1.58,
      'statVal': '~9 125 Md SAR (~2 433 Md USD)', 'statSub': '#1 bourse du Moyen-Orient • Peg 3,75 SAR/USD • Variation ±10 %',
      'laws': ['Capital Market Law : Supervision par la CMA et dépositaire Edaa.', 'Résolution CMA 2026 : Ouverture élargie aux investisseurs étrangers directs.', 'Règlement & Fiscalité : Cycle T+2 ; 5 % retenue dividendes (0 % plus-values).'],
      'stocks': [['2222', 'Saudi Aramco', 27.85, 0.54], ['1120', 'Al Rajhi Bank', 94.60, 1.18], ['2010', 'SABIC', 68.40, -0.29]],
    },    'ADX': {
      'country': 'Émirats Arabes Unis', 'currency': 'AED', 'dec': 2, 'days': 'Lun–Ven (10h00 – 15h00)', 'idxName': 'FADGI', 'idxVal': 10160.01, 'idxChg': -0.68,
      'statVal': '~2 659 Md AED (~724 Md USD)', 'statSub': '2e place financière MENA • Peg 3,6725 AED/USD • Var. +15 % / -10 %',
      'laws': ['Loi Fédérale EAU n° 4/2000 : Régulation par la SCA.', 'Accès Étranger : Participation autorisée jusqu’à 100 % avec numéro NIN.', 'Fiscalité : 0 % d’impôt sur le revenu, les dividendes et les plus-values.'],
      'stocks': [['IHC', 'International Holding Co.', 404.50, 0.37], ['FAB', 'First Abu Dhabi Bank', 13.90, 0.87], ['EAND', 'e& (Etisalat Group)', 17.45, -0.17]],
    },
    'DFM': {
      'country': 'Émirats Arabes Unis', 'currency': 'AED', 'dec': 2, 'days': 'Lun–Ven (10h00 – 15h00)', 'idxName': 'DFMGI', 'idxVal': 6863.30, 'idxChg': -0.01,
      'statVal': '~905 Md AED (~246 Md USD)', 'statSub': 'Semaine internationale Lun–Ven • Règlement T+2 • Var. +15 % / -10 %',
      'laws': ['Réglementation SCA & DFM : Standards internationaux et finance islamique.', 'Rapatriement : Libre transfert intégral des capitaux et dividendes en AED/USD.', 'Fiscalité : 0 % d’impôt personnel sur les plus-values et distributions cotées.'],
      'stocks': [['EMAAR', 'Emaar Properties', 12.60, 1.45], ['EMIRATESNBD', 'Emirates NBD Bank', 21.30, 0.71], ['DEWA', 'Dubai Electricity & Water', 2.78, 0.36]],
    },
    'QSE': {
      'country': 'Qatar', 'currency': 'QAR', 'dec': 2, 'days': 'Dim–Jeu (09h30 – 13h15)', 'idxName': 'QE Index', 'idxVal': 10436.54, 'idxChg': -0.42,
      'statVal': '~637,7 Md QAR (~175 Md USD)', 'statSub': 'Indice MSCI Emerging Markets • Peg 3,64 QAR/USD • Variation ±10 %',
      'laws': ['Loi n° 8/2012 : Supervision par la QFMA et dépositaire EDAA.', 'Loi Investissement Étranger n° 1/2019 : Plafonds relevés jusqu’à 100 %.', 'Fiscalité : 0 % d’impôt sur le revenu et les dividendes pour les particuliers.'],
      'stocks': [['QNBK', 'QNB Group', 17.20, 0.70], ['IQCD', 'Industries Qatar', 13.45, 0.90], ['MARK', 'Masraf Al Rayan', 2.48, -0.40]],
    },
    'KWX': {
      'country': 'Koweït', 'currency': 'KWD', 'dec': 3, 'days': 'Dim–Jeu (09h00 – 12h40)', 'idxName': 'Premier Market', 'idxVal': 9106.400, 'idxChg': -0.45,
      'statVal': '~44,2 Md KWD (~143 Md USD)', 'statSub': 'Devise la plus forte au monde (1 KWD ≈ 3,25 USD) • Variation ±10 %',
      'laws': ['Loi n° 7/2010 : Régulation par la CMA Kuwait et Kuwait Clearing Co.', 'Accès Étranger Direct : Ouverture jusqu’à 100 % sans agrément préalable.', 'Rapatriement & Fiscalité : Libre transfert des fonds ; 0 % d’impôt sur plus-values.'],
      'stocks': [['NBK', 'National Bank of Kuwait', 0.895, 0.56], ['KFH', 'Kuwait Finance House', 0.742, 0.81], ['ZAIN', 'Zain Telecom Group', 0.468, -0.21]],
    },
    'JSE': {
      'country': 'Afrique du Sud', 'currency': 'ZAR', 'dec': 2, 'days': 'Lun–Ven (09h00 – 17h00)', 'idxName': 'FTSE/JSE Top 40', 'idxVal': 100047.81, 'idxChg': 0.80,
      'statVal': '~26 500 Md ZAR (~1 459 Md USD)', 'statSub': '#1 bourse du continent africain • Règlement T+3 • Liquidité profonde',
      'laws': ['Financial Markets Act n° 19/2012 : Supervision par la FSCA.', 'Contrôle SARB : Mention « Non-Resident » garantissant le libre rapatriement.', 'Fiscalité non-résidents : Retenue de 20 % sur dividendes (selon convention).'],
      'stocks': [['NPN', 'Naspers Ltd', 4180.00, 1.35], ['FSR', 'FirstRand Ltd', 76.40, 0.66], ['SBK', 'Standard Bank Group', 228.50, 0.48]],
    },
    'BRVM': {
      'country': 'UEMOA (8 Pays)', 'currency': 'XOF', 'dec': 2, 'days': 'Lun–Ven (09h45 – 14h30)', 'idxName': 'BRVM Composite', 'idxVal': 476.88, 'idxChg': 0.25,
      'statVal': '~18 701 Md XOF (~30 Md USD)', 'statSub': 'Franc CFA arrimé à l’Euro (1 EUR = 655,957 XOF) • Variation ±7,5 %',
      'laws': ['Actes Uniformes OHADA & AMF-UMOA : Marché commun à 8 pays.', 'Intermédiation SGI : Ouverture directe aux étrangers via une SGI agréée.', 'Rapatriement : Libre transfert garanti au sein et hors zone UEMOA.'],
      'stocks': [['SNTS', 'Sonatel Sénégal', 24500.00, 1.03], ['SGBC', 'Société Générale Côte d’Ivoire', 20800.00, 0.72], ['CBIBF', 'Coris Bank International', 10250.00, 0.49]],
    },
  };
}