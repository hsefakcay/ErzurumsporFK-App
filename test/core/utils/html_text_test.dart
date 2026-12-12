import 'package:erzurumsporfk/core/utils/html_text.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('HtmlText.decodeEntities', () {
    test('sayısal ve isimli karakter kodlarını çözer', () {
      expect(HtmlText.decodeEntities('Erzurumspor&#8217;umuz'), 'Erzurumspor’umuz');
      expect(HtmlText.decodeEntities('A &amp; B &#x27;C&#x27;'), "A & B 'C'");
      expect(HtmlText.decodeEntities('&hellip;&nbsp;son'), '… son');
    });

    test('bilinmeyen kodları olduğu gibi bırakır', () {
      expect(HtmlText.decodeEntities('&bilinmeyen;'), '&bilinmeyen;');
    });
  });

  group('HtmlText.toPlainText', () {
    test('paragrafları satır sonuyla ayırır, etiketleri siler', () {
      const html = '<p>Birinci <strong>kalın</strong> paragraf.</p>\n<p>İkinci<br />satır</p>';
      expect(HtmlText.toPlainText(html), 'Birinci kalın paragraf.\nİkinci\nsatır');
    });

    test('yalnızca galeri içeren yazıda boş metin döner', () {
      const html = '''
<div id='gallery-1' class='gallery'><figure class='gallery-item'>
  <div class='gallery-icon'><a href='x'><img src="a.jpg" alt="" /></a></div></figure>
  <figure class='gallery-item'><img src="b.jpg" /></figure>
</div>''';
      expect(HtmlText.toPlainText(html), isEmpty);
    });

    test('fazla boşlukları tek boşluğa indirir', () {
      expect(HtmlText.toPlainText('<p>  çok   boşluk\t var </p>'), 'çok boşluk var');
    });
  });

  group('HtmlText.imageUrls', () {
    test('srcset içindeki en geniş HTTPS görseli seçer', () {
      const html =
          '<img src="http://eski.com/a.jpg" srcset="https://site/a.jpg 1024w, '
          'https://site/a-300.jpg 300w, https://site/a-768.jpg 768w" />';
      expect(HtmlText.imageUrls(html), ['https://site/a.jpg']);
    });

    test('srcset yoksa src kullanır; data: ve HTTP adreslerini atlar, tekrarları birleştirir', () {
      const html =
          '<img src="data:image/png;base64,AAA" /><img src="https://site/1.jpg" />'
          '<img src="http://eski.com/2.jpg" /><img class="x" src="https://site/1.jpg" />';
      expect(HtmlText.imageUrls(html), ['https://site/1.jpg']);
    });
  });
}
