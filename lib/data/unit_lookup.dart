import '../app/services.dart';
import '../domain/loan_rules.dart';

/// The ONE place that turns what was scanned or typed ("LABAI:dell-xps-15-05",
/// "DELL-XPS-15-05", " dell-xps-15-05 ") into the id of a unit in the catalog,
/// exactly as stored (unit ids may be lower or upper case). Null when no
/// unit has that code. Used by the single and the group handover and by the
/// sticker scan; the comparison ignores case and the `LABAI:` prefix.
Future<String?> resolveUnitId(String raw) async {
  final catalog =
      Services.catalog.latest ?? await Services.catalog.watch().first;
  return LoanRules.matchUnitId(raw, catalog.units.map((u) => u.id));
}
