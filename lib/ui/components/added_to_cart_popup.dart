import 'package:flutter/material.dart';
import 'package:top_snackbar_flutter/safe_area_values.dart';
import 'package:top_snackbar_flutter/top_snack_bar.dart';

import 'title_bar.dart';

/// How long the popup stays on screen.
const addedToCartPopupDuration = Duration(seconds: 3);

/// Gap between the top of the page content and the popup.
const _gap = 8.0;

/// Shows `assets/added_to_cart_popup.png` for [addedToCartPopupDuration],
/// just below the top of the page content (the bottom of the [TitleBar]).
///
/// It's drawn on the root overlay, so it stays up across a page change
/// (e.g. seat selection going back home). Tapping it dismisses it early.
void showAddedToCartPopup(BuildContext context) {
  showTopSnackBar(
    Overlay.of(context, rootOverlay: true),
    // The snackbar stretches its child across the window; Center keeps
    // the image at its own size, in the middle.
    Center(
      child: Semantics(
        liveRegion: true,
        label: 'Item added to cart',
        child: Image.asset(
          'assets/added_to_cart_popup.png',
          // The image is 694 px wide, drawn at 2x.
          width: 347,
          excludeFromSemantics: true,
        ),
      ),
    ),
    displayDuration: addedToCartPopupDuration,
    padding: EdgeInsets.fromLTRB(16, _contentTop(context) + _gap, 16, 16),
    // The page sets its own top offset; don't add the safe area on top.
    safeAreaValues: const SafeAreaValues(top: false),
  );
}

/// Where the page content starts on screen: the bottom of the page's
/// [TitleBar]. Pages scroll the title bar away with the content, so once
/// it's off screen this is 0 and the popup sits at the top of the window.
double _contentTop(BuildContext context) {
  RenderBox? titleBar;
  void visit(Element element) {
    if (titleBar != null) return;
    if (element.widget is TitleBar) {
      titleBar = element.findRenderObject() as RenderBox?;
      return;
    }
    element.visitChildElements(visit);
  }

  context.visitChildElements(visit);

  final box = titleBar;
  if (box == null || !box.hasSize) return 0;
  final bottom = box.localToGlobal(Offset(0, box.size.height)).dy;
  return bottom.clamp(0, double.infinity);
}
