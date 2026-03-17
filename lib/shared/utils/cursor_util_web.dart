// ignore: avoid_web_libraries_in_flutter
import 'dart:html' as html;

void setWebCursorState(bool enabled) {
  final html.Element? flutterView = html.document.querySelector('flutter-view');
  final html.ShadowRoot? shadowRoot = flutterView?.shadowRoot;

  if (enabled) {
    html.document.body?.classes.add('hide-cursor');
    if (shadowRoot != null) {
      if (shadowRoot.querySelector('#hide-cursor-style') == null) {
        final html.StyleElement style = html.StyleElement()
          ..id = 'hide-cursor-style'
          ..text = '* { cursor: none !important; }';
        shadowRoot.append(style);
      }
    }
  } else {
    html.document.body?.classes.remove('hide-cursor');
    shadowRoot?.querySelector('#hide-cursor-style')?.remove();
  }
}
