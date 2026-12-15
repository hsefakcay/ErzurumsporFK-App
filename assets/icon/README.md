# Uygulama ikonu

İkonlar `flutter_launcher_icons` ile üretilir (ayarlar `pubspec.yaml` içinde):

```bash
dart run flutter_launcher_icons
```

- `app_icon.png`: 1024×1024, koyu zemin (`#131313`, `AppColors.background`) üzerinde kulüp logosu. iOS ikonları ve Android'in eski tip ikonu buradan.
- `app_icon_foreground.png`: Android 8+ adaptive ikonun şeffaf ön planı. Logo, telefonun maskesiyle kırpılmasın diye küçük (yükseklik %46).

Logo değişirse bu iki görseli aynı oranlarla yeniden hazırlayıp komutu tekrar çalıştır.
