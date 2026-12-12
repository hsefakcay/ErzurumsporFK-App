/// Kulüp sitesindeki kurumsal sayfaların sadeleştirilmiş HTML örnekleri.
library;

String boardMemberHtml({
  required String firstName,
  String lastName = '',
  required String job,
  String photo = 'https://erzurumsporfk.org/wp-content/uploads/uye.jpg',
}) =>
    '<div class="tmm_member" style="border-top:#289dcc solid 5px;">'
    '<div class="tmm_photo" style="background: url($photo); background-size:cover;"></div>'
    '<div class="tmm_textblock"><div class="tmm_names"><span class="tmm_fname">$firstName</span> '
    '<span class="tmm_lname">$lastName</span></div><div class="tmm_job">$job</div>'
    '<div class="tmm_scblock"></div></div></div>';

final String boardPageHtml =
    '<h3>Erzurumspor Futbol Kulübü Yönetim Kurulu</h3>'
    '<p><img src="data:image/png;base64,AAA" /></p>'
    '<div class="tmm tmm_baskan">${boardMemberHtml(firstName: 'AHMET', lastName: 'DAL', job: 'BAŞKAN')}</div>'
    '<div class="tmm tmm_yoneticiler">'
    '${boardMemberHtml(firstName: 'VEYSİ AYHAN', job: 'BAŞKAN VEKİLİ')}'
    '${boardMemberHtml(firstName: 'YAVUZ', lastName: 'TAHTACI', job: 'STK, DERNEKLER VE TEMSİLCİLİKLER SORUMLUSU', photo: 'http://eski.com/x.jpg')}'
    '</div>';

const String campCenterPageHtml =
    '<h2 class="section-header">Erzurum Yüksek İrtifa Kamp Merkezi</h2>'
    '<div><p>Palandöken Dağı&#8217;nın eteklerinde kurulan kamp merkezi.</p>'
    '<p>Toplam 11 saha bulunuyor.</p></div>'
    '<img src="http://www.bberzurumspor.com/a.jpg" srcset="https://erzurumsporfk.org/a.jpg 1024w" />';

const String clubFacilitiesPageHtml =
    '<h3><strong>ERZURUMSPOR FUTBOL KULÜBÜ TESİSLERİ</strong></h3>'
    "<div id='gallery-1' class='gallery'>"
    "<figure class='gallery-item'><a href='x'><img src=\"https://erzurumsporfk.org/t-1.jpg\" /></a></figure>"
    "<figure class='gallery-item'><a href='y'><img src=\"https://erzurumsporfk.org/t-2.jpg\" /></a></figure>"
    '</div>';
