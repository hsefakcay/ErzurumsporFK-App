/// Kulüp sitesinin WordPress REST API yanıtını taklit eden test verisi.
library;

Map<String, dynamic> wordPressPost({
  int id = 44869,
  String dateGmt = '2026-11-24T12:38:35',
  String title = 'SAĞLIK BİLGİLENDİRMESİ',
  String content = '<p>Birinci paragraf.</p>\n<p>İkinci paragraf.</p>',
  List<String> categories = const ['Basın Açıklamaları', 'Kulüp haberleri', 'Sağlık Raporu'],
  Map<String, dynamic>? media = const {
    'source_url': 'https://erzurumsporfk.org/wp-content/uploads/2026/11/full.png',
    'media_details': {
      'sizes': {
        'large': {'source_url': 'https://erzurumsporfk.org/wp-content/uploads/2026/11/large.png'},
      },
    },
  },
}) => {
  'id': id,
  'date_gmt': dateGmt,
  'link': 'https://erzurumsporfk.org/2026/11/24/saglik-bilgilendirmesi/',
  'title': {'rendered': title},
  'content': {'rendered': content},
  '_embedded': {
    'wp:term': [
      [
        for (final name in categories) {'name': name, 'taxonomy': 'category'},
      ],
      <Map<String, dynamic>>[],
    ],
    if (media != null) 'wp:featuredmedia': [media],
  },
};
