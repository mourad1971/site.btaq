class ExchangeCalibLocal {
  static const Map<String, Map<String, dynamic>> profiles = {
    'BVMT': {'regime': 'Étroit / Fixing', 'down': -6.09, 'up': 6.09, 'divTax': 10.0, 'fee': 0.80, 'exec': 'DCA Multi-Séances Fixing', 'dec': 3},
    'CSE': {'regime': 'Mixte Continu/Fixing', 'down': -6.0, 'up': 6.0, 'divTax': 15.0, 'fee': 0.60, 'exec': 'Limite / Fixing', 'dec': 2},
    'EGX': {'regime': 'Mixte Haute Vol.', 'down': -20.0, 'up': 20.0, 'divTax': 5.0, 'fee': 0.30, 'exec': 'Limite / Fixing', 'dec': 2},
    'ASE': {'regime': 'Étroit Régional', 'down': -5.0, 'up': 5.0, 'divTax': 0.0, 'fee': 0.54, 'exec': 'DCA Multi-Séances Fixing', 'dec': 3},
    'TADAWUL': {'regime': 'Institutionnel Profond', 'down': -10.0, 'up': 10.0, 'divTax': 5.0, 'fee': 0.155, 'exec': 'TWAP Intraday', 'dec': 2},
    'ADX': {'regime': 'Institutionnel Profond', 'down': -10.0, 'up': 15.0, 'divTax': 0.0, 'fee': 0.175, 'exec': 'TWAP Intraday', 'dec': 2},
    'DFM': {'regime': 'Institutionnel Profond', 'down': -10.0, 'up': 15.0, 'divTax': 0.0, 'fee': 0.175, 'exec': 'TWAP Intraday', 'dec': 2},
    'QSE': {'regime': 'Institutionnel Profond', 'down': -10.0, 'up': 10.0, 'divTax': 0.0, 'fee': 0.275, 'exec': 'TWAP Intraday', 'dec': 2},
    'KWX': {'regime': 'Institutionnel Profond', 'down': -5.0, 'up': 10.0, 'divTax': 0.0, 'fee': 0.125, 'exec': 'TWAP Intraday', 'dec': 3},
    'JSE': {'regime': 'Institutionnel Très Profond', 'down': -35.0, 'up': 35.0, 'divTax': 20.0, 'fee': 0.25, 'exec': 'TWAP Intraday', 'dec': 2},
    'BRVM': {'regime': 'Étroit / Fixing', 'down': -7.5, 'up': 7.5, 'divTax': 12.0, 'fee': 0.60, 'exec': 'DCA Multi-Séances Fixing', 'dec': 0},
  };

  static const Map<String, List<Map<String, dynamic>>> seeds = {
    'BVMT': [{'ticker': 'BIAT', 'name': 'Banque Int. Arabe de Tunisie', 'last': 104.500, 'change_pct': 0.48, 'liq': 0.92}, {'ticker': 'SFBT', 'name': 'Soc. Frigorifique & Brasserie', 'last': 12.850, 'change_pct': -0.39, 'liq': 0.89}, {'ticker': 'ATTIJARI', 'name': 'Attijari Bank Tunisie', 'last': 54.200, 'change_pct': 0.74, 'liq': 0.85}, {'ticker': 'PGH', 'name': 'Poulina Group Holding', 'last': 8.450, 'change_pct': 0.12, 'liq': 0.78}, {'ticker': 'DELICE', 'name': 'Délice Holding', 'last': 15.300, 'change_pct': 0.65, 'liq': 0.81}],
    'CSE': [{'ticker': 'ATW', 'name': 'Attijariwafa Bank', 'last': 565.00, 'change_pct': 0.53, 'liq': 0.95}, {'ticker': 'IAM', 'name': 'Itissalat Al-Maghrib', 'last': 98.50, 'change_pct': -0.20, 'liq': 0.91}, {'ticker': 'BCP', 'name': 'Banque Centrale Populaire', 'last': 312.00, 'change_pct': 0.32, 'liq': 0.88}, {'ticker': 'LHM', 'name': 'LafargeHolcim Maroc', 'last': 1980.00, 'change_pct': 0.15, 'liq': 0.84}],
    'EGX': [{'ticker': 'COMI', 'name': 'Commercial Int. Bank', 'last': 84.50, 'change_pct': 1.12, 'liq': 0.96}, {'ticker': 'TMGH', 'name': 'Talaat Moustafa Group', 'last': 58.20, 'change_pct': 0.86, 'liq': 0.93}, {'ticker': 'SWDY', 'name': 'Elsewedy Electric', 'last': 89.00, 'change_pct': -0.45, 'liq': 0.89}],
    'ASE': [{'ticker': 'ARBK', 'name': 'Arab Bank', 'last': 4.680, 'change_pct': 0.43, 'liq': 0.86}, {'ticker': 'JOPH', 'name': 'Jordan Phosphate Mines', 'last': 11.450, 'change_pct': 1.05, 'liq': 0.82}, {'ticker': 'APOT', 'name': 'Arab Potash', 'last': 27.800, 'change_pct': -0.18, 'liq': 0.79}],
    'TADAWUL': [{'ticker': '2222', 'name': 'Saudi Aramco', 'last': 27.85, 'change_pct': 0.36, 'liq': 0.99}, {'ticker': '1120', 'name': 'Al Rajhi Bank', 'last': 94.20, 'change_pct': 0.85, 'liq': 0.99}, {'ticker': '1180', 'name': 'Saudi National Bank', 'last': 35.40, 'change_pct': -0.28, 'liq': 0.98}, {'ticker': '7010', 'name': 'stc (Saudi Telecom)', 'last': 41.30, 'change_pct': 0.49, 'liq': 0.97}],
    'ADX': [{'ticker': 'IHC', 'name': 'International Holding Co.', 'last': 405.00, 'change_pct': 0.25, 'liq': 0.98}, {'ticker': 'FAB', 'name': 'First Abu Dhabi Bank', 'last': 13.80, 'change_pct': 0.73, 'liq': 0.97}, {'ticker': 'EAND', 'name': 'e& (Emirates Telecom)', 'last': 16.90, 'change_pct': -0.12, 'liq': 0.96}],
    'DFM': [{'ticker': 'EMAAR', 'name': 'Emaar Properties', 'last': 12.40, 'change_pct': 1.22, 'liq': 0.98}, {'ticker': 'ENBD', 'name': 'Emirates NBD', 'last': 20.80, 'change_pct': 0.48, 'liq': 0.96}, {'ticker': 'DEWA', 'name': 'Dubai Electricity & Water', 'last': 2.78, 'change_pct': 0.36, 'liq': 0.95}],
    'QSE': [{'ticker': 'QNBK', 'name': 'QNB Group', 'last': 17.20, 'change_pct': 0.58, 'liq': 0.97}, {'ticker': 'IQCD', 'name': 'Industries Qatar', 'last': 13.45, 'change_pct': -0.37, 'liq': 0.95}, {'ticker': 'QIBK', 'name': 'Qatar Islamic Bank', 'last': 21.10, 'change_pct': 0.47, 'liq': 0.94}],
    'KWX': [{'ticker': 'NBK', 'name': 'National Bank of Kuwait', 'last': 0.895, 'change_pct': 0.34, 'liq': 0.96}, {'ticker': 'KFH', 'name': 'Kuwait Finance House', 'last': 0.742, 'change_pct': 0.54, 'liq': 0.97}, {'ticker': 'ZAIN', 'name': 'Mobile Telecom (Zain)', 'last': 0.468, 'change_pct': -0.21, 'liq': 0.91}],
    'JSE': [{'ticker': 'NPN', 'name': 'Naspers Ltd', 'last': 4120.00, 'change_pct': 1.15, 'liq': 0.99}, {'ticker': 'FSR', 'name': 'FirstRand Ltd', 'last': 78.50, 'change_pct': 0.64, 'liq': 0.99}, {'ticker': 'SBK', 'name': 'Standard Bank Group', 'last': 234.00, 'change_pct': -0.34, 'liq': 0.98}],
    'BRVM': [{'ticker': 'SNTS', 'name': 'Sonatel (Sénégal)', 'last': 23500, 'change_pct': 0.43, 'liq': 0.84}, {'ticker': 'SGBC', 'name': 'Soc. Générale Côte d\'Ivoire', 'last': 20400, 'change_pct': 0.25, 'liq': 0.76}, {'ticker': 'ETIT', 'name': 'Ecobank Transnational', 'last': 17, 'change_pct': 0.00, 'liq': 0.72}],
  };
}