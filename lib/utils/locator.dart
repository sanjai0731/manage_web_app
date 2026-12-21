import 'package:flutter/material.dart';

/// Gives a widget a fixed, readable name that automated browser tests can use
/// to find it.
///
/// Flutter draws the whole page on a canvas, so a browser has no ordinary
/// HTML buttons or text to look for. When Flutter's accessibility mode is on,
/// each [locator] becomes an HTML element carrying `flt-semantics-identifier`
/// (set to [id]) and, when given, an `aria-label` (set to [label]).
///
/// Naming rules used in this app:
///   `<page>_<thing>_<kind>`   e.g. `login_username_input`, `login_button`,
///   `dashboard_total_sales_value`, `nav_orders`.
///
/// Wrapping a widget in [locator] does not change how it looks or behaves.
Widget locator(
  String id, {
  required Widget child,
  String? label,
  bool button = false,
  bool image = false,
  bool header = false,
  bool container = false,
}) {
  return Semantics(
    identifier: id,
    label: label,
    button: button,
    image: image,
    header: header,
    container: container,
    child: child,
  );
}
