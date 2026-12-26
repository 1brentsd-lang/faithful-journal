import 'package:flutter/foundation.dart';
import 'package:web/web.dart' as web;

void removeDeploymentLoadingOverlayImpl() {
  try {
    final selectors = <String>[
      '.loading-container',
      '.loading-overlay',
      '.loading',
      '#loading',
      '#loader',
      '#splash',
      '#flutter_loading',
    ];
    for (final selector in selectors) {
      final nodes = web.document.querySelectorAll(selector);
      for (var i = 0; i < nodes.length; i++) {
        final node = nodes.item(i);
        if (node == null) continue;
        try {
          if (node is web.HTMLElement) {
            node.style.pointerEvents = 'none';
            node.style.opacity = '0';
            node.style.visibility = 'hidden';
          }
          if (node is web.Element) {
            node.remove();
          } else {
            node.parentNode?.removeChild(node);
          }
        } catch (_) {
          // ignore
        }
      }
    }

    // If any deployment CSS accidentally locked scrolling/gestures, undo that.
    final de = web.document.documentElement;
    if (de is web.HTMLElement) {
      if (de.style.overflow == 'hidden') de.style.overflow = '';
      if (de.style.touchAction == 'none') de.style.touchAction = '';
    }
    final body = web.document.body;
    if (body != null) {
      if (body.style.overflow == 'hidden') body.style.overflow = '';
      if (body.style.touchAction == 'none') body.style.touchAction = '';
      if (body.style.position == 'fixed') body.style.position = '';
      if (body.style.width == '100%') body.style.width = '';
    }
  } catch (e) {
    debugPrint('Web overlay remover error: $e');
  }
}
