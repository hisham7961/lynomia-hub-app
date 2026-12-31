/// العملة كما يكتبها الخادم ومنازلها — نظير `Money\CurrencyCode` عنده. كتابات
/// تُقابَل ولا تُعرض.
library;

const _named = {
  ...{'دك': 'KWD', 'ديناركويتي': 'KWD', 'الدينارالكويتي': 'KWD', 'KD': 'KWD'},
  ...{'دولار': 'USD', 'دولارأمريكي': 'USD', r'$': 'USD'},
  ...{'درهم': 'AED', 'درهمإماراتي': 'AED', 'دإ': 'AED'},
  ...{'يورو': 'EUR', '€': 'EUR', 'رس': 'SAR', 'ريالسعودي': 'SAR'},
  ...{'رق': 'QAR', 'ريالقطري': 'QAR', 'رع': 'OMR', 'ريالعماني': 'OMR'},
  ...{'دب': 'BHD', 'ديناربحريني': 'BHD', 'دأ': 'JOD', 'دينارأردني': 'JOD'},
  ...{'جم': 'EGP', 'جنيهمصري': 'EGP'},
};
const _places = {
  ...{'KWD': 3, 'BHD': 3, 'OMR': 3, 'JOD': 3, 'TND': 3, 'LYD': 3, 'IQD': 3},
  ...{'JPY': 0, 'KRW': 0, 'VND': 0, 'CLP': 0, 'ISK': 0},
};

/// منازل العملة العشرية، أو null لما لا يُعرف رمزه أو يلتبس («ريال»: أيُّ ريال؟).
int? currencyPlaces(String? written) {
  final w = (written ?? '')
      .replaceAll(RegExp('[\\s.ـ\u200e\u200f]'), '')
      .toUpperCase();
  final iso = _named[w] ?? w;
  return RegExp(r'^[A-Z]{3}$').hasMatch(iso) ? _places[iso] ?? 2 : null;
}
