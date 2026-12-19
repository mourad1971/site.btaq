class MarketStaticData {
  static const Map<String, double> fxToUsd = {'USD': 1.0, 'TND': 0.318, 'SAR': 0.2666, 'AED': 0.2723};

  static const Map<String, Map<String, dynamic>> hub = {
    'BVMT': {'name_fr': 'Bourse de Tunis', 'name_en': 'Tunis Stock Exchange', 'index': 'TUNINDEX', 'currency': 'TND', 'last': 9845.12, 'change_pct': 0.42, 'status': 'OPEN'},
    'TADAWUL': {'name_fr': 'Saudi Exchange (Tadawul)', 'name_en': 'Saudi Exchange (Tadawul)', 'index': 'TASI', 'currency': 'SAR', 'last': 11920.45, 'change_pct': -0.18, 'status': 'CLOSED'},
    'ADX': {'name_fr': 'Bourse d’Abou Dabi (ADX)', 'name_en': 'Abu Dhabi Securities (ADX)', 'index': 'FADX 15', 'currency': 'AED', 'last': 9412.80, 'change_pct': 0.65, 'status': 'OPEN'},
    'DFM': {'name_fr': 'Bourse de Dubaï (DFM)', 'name_en': 'Dubai Financial Market (DFM)', 'index': 'DFMGI', 'currency': 'AED', 'last': 4785.30, 'change_pct': 0.31, 'status': 'OPEN'},
  };
  static const Map<String, Map<String, dynamic>> details = {
    'TADAWUL': {
      'banner_fr': 'Intelligence Financière Tadawul • CMA',
      'banner_en': 'Tadawul Financial Intelligence • CMA',
      'hours_fr': 'Dim–Jeu (10h00 – 15h00 UTC+3) • Règlement T+2',
      'hours_en': 'Sun–Thu (10:00 – 15:00 UTC+3) • Settlement T+2',
      'idx1': ['TASI', '11 920,45', '-0,18 %'], 'idx2': ['NomuC', '25 410,12', '+0,64 %'],
      'kpi1': ['Variation Max', '±10 % (Main) / ±30 % (Nomu)'], 'kpi2': ['Devise & Pas', 'SAR (2 déc.) • Edaa'],
      'macro': [
        ['SAMA Repo Rate', 'Riyadh', '5,25 %'], ['USD / SAR (Peg)', 'SAMA', '3,7500 SAR'], ['Brent Crude', 'ICE', '74,20 USD'],
      ],
      'stocks': [
        ['2222.SR', 'Saudi Aramco', '27,85 SAR', '+0,54 %'],
        ['1120.SR', 'Al Rajhi Bank', '94,10 SAR', '+1,18 %'],
        ['7010.SR', 'stc (Saudi Telecom)', '41,65 SAR', '-0,36 %'],
      ],
    },
    'ADX': {
      'banner_fr': 'Intelligence Financière ADX • SCA / UAE CMA',
      'banner_en': 'ADX Financial Intelligence • SCA / UAE CMA',
      'hours_fr': 'Lun–Ven (10h00 – 15h00 UTC+4) • NIN & T+2',
      'hours_en': 'Mon–Fri (10:00 – 15:00 UTC+4) • NIN & T+2',
      'idx1': ['FADX 15', '9 412,80', '+0,65 %'], 'idx2': ['ADX General', '9 345,10', '+0,41 %'],
      'kpi1': ['Variation Max', '+15 % / -10 %'], 'kpi2': ['Devise & CSD', 'AED (2 déc.) • AD CSD'],
      'macro': [
        ['CBUAE Base Rate', 'Abu Dhabi', '4,65 %'], ['USD / AED (Peg)', 'CBUAE', '3,6725 AED'], ['Murban Crude', 'IFAD', '73,90 USD'],
      ],
      'stocks': [
        ['IHC.AD', 'International Holding Co.', '405,20 AED', '+0,45 %'],
        ['FAB.AD', 'First Abu Dhabi Bank', '13,84 AED', '+0,87 %'],
        ['ADNOCDIST.AD', 'ADNOC Distribution', '3,62 AED', '+0,28 %'],
      ],
    },
    'DFM': {
      'banner_fr': 'Intelligence Financière DFM • SCA / UAE CMA',
      'banner_en': 'DFM Financial Intelligence • SCA / UAE CMA',
      'hours_fr': 'Lun–Ven (10h00 – 15h00 UTC+4) • Frais fixes 10,50 AED',
      'hours_en': 'Mon–Fri (10:00 – 15:00 UTC+4) • Fixed fee 10.50 AED',
      'idx1': ['DFMGI', '4 785,30', '+0,31 %'], 'idx2': ['DFM Real Estate', '6 120,40', '+0,92 %'],
      'kpi1': ['Variation Max', '+15 % / -10 %'], 'kpi2': ['Devise & CSD', 'AED (2 déc.) • Dubai CSD'],
      'macro': [
        ['CBUAE Base Rate', 'Dubai', '4,65 %'], ['USD / AED (Peg)', 'CBUAE', '3,6725 AED'], ['Frais DFM / Ordre', 'Dubai Clear', '10,50 AED'],
      ],
      'stocks': [
        ['EMAAR.AE', 'Emaar Properties', '9,85 AED', '+1,34 %'],
        ['EMIRATESNBD.AE', 'Emirates NBD', '20,40 AED', '+0,49 %'],
        ['DEWA.AE', 'Dubai Electricity & Water', '2,54 AED', '0,00 %'],
      ],
    },
  };
}
