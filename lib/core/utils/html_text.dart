/// WordPress gibi kaynaklardan gelen HTML'i düz metne çeviren yardımcılar.
/// Haber içeriği yalnızca paragraflardan oluştuğu için ayrı bir HTML paketi gerekmiyor.
abstract final class HtmlText {
  static const Map<String, String> _namedEntities = {
    'amp': '&',
    'lt': '<',
    'gt': '>',
    'quot': '"',
    'apos': "'",
    'nbsp': ' ',
    'hellip': '…',
    'ndash': '–',
    'mdash': '—',
    'lsquo': '‘',
    'rsquo': '’',
    'ldquo': '“',
    'rdquo': '”',
  };

  static final RegExp _entity = RegExp(r'&(#x[0-9a-fA-F]+|#[0-9]+|[a-zA-Z]+);');
  static final RegExp _blockEnd = RegExp(
    r'<br\s*/?>|</(p|div|h[1-6]|li|blockquote)>',
    caseSensitive: false,
  );
  static final RegExp _hiddenBlocks = RegExp(
    r'<(script|style|figure)[^>]*>.*?</\1>',
    caseSensitive: false,
    dotAll: true,
  );
  static final RegExp _tag = RegExp(r'<[^>]+>');

  /// `&amp;`, `&#8217;`, `&#x27;` gibi HTML karakter kodlarını çözer.
  static String decodeEntities(String input) {
    return input.replaceAllMapped(_entity, (match) {
      final code = match.group(1)!;
      if (code.startsWith('#x') || code.startsWith('#X')) {
        final value = int.tryParse(code.substring(2), radix: 16);
        return value != null ? String.fromCharCode(value) : match.group(0)!;
      }
      if (code.startsWith('#')) {
        final value = int.tryParse(code.substring(1));
        return value != null ? String.fromCharCode(value) : match.group(0)!;
      }
      return _namedEntities[code.toLowerCase()] ?? match.group(0)!;
    });
  }

  /// HTML'i paragrafları satır sonlarıyla ayrılmış düz metne çevirir.
  /// Galeri (`figure`), script ve stil blokları tamamen atlanır.
  static String toPlainText(String html) {
    final withBreaks = html.replaceAll(_hiddenBlocks, '').replaceAll(_blockEnd, '\n');
    final text = decodeEntities(withBreaks.replaceAll(_tag, ''));
    return text
        .split('\n')
        .map((line) => line.replaceAll(RegExp(r'\s+'), ' ').trim())
        .where((line) => line.isNotEmpty)
        .join('\n');
  }
}
