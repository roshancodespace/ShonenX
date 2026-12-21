import 'package:flutter_test/flutter_test.dart';
import 'package:shonenx/features/reader/novel/novel_document.dart';

void main() {
  test('extracts paragraphs and line breaks without executing markup', () {
    expect(
      parseNovelParagraphs('<p>First &amp; <b>second</b></p><script>bad()</script><p>Third<br>Fourth</p>'),
      ['First & second', 'Third', 'Fourth'],
    );
  });
  test('supports plain text', () {
    expect(parseNovelParagraphs('One\n\nTwo'), ['One', 'Two']);
  });
  test('ignores non-reading content', () {
    expect(parseNovelParagraphs('<style>body {}</style><script>bad()</script>'), isEmpty);
  });
}
