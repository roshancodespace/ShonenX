import 'package:html/dom.dart' as dom;
import 'package:html/parser.dart' as html;

List<String> parseNovelParagraphs(String content) {
  final fragment = html.parseFragment(content);
  final buffer = StringBuffer();
  const blocks = {
    'p', 'div', 'section', 'article', 'blockquote', 'li', 'pre',
    'h1', 'h2', 'h3', 'h4', 'h5', 'h6',
  };
  const ignored = {'script', 'style', 'iframe', 'noscript', 'head'};

  void visit(dom.Node node) {
    if (node is dom.Text) {
      buffer.write(node.data);
      return;
    }
    final tag = node is dom.Element ? node.localName : null;
    if (ignored.contains(tag)) return;
    if (tag == 'br' || blocks.contains(tag)) buffer.writeln();
    for (final child in node.nodes) {
      visit(child);
    }
    if (blocks.contains(tag)) buffer.writeln();
  }

  visit(fragment);
  return buffer.toString()
      .split(RegExp(r'[\r\n]+'))
      .map((line) => line.trim())
      .where((line) => line.isNotEmpty)
      .toList();
}
