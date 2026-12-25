/// The app's named routes. [path] is the URL segment handed to
/// `GoRoute.path`; `name` (the enum member name) is what `GoRoute.name`
/// and named navigation (`context.pushNamed`) use. Keeping both on one
/// enum means path and name cannot drift, and switches over routes are
/// exhaustive.
///
/// Top-level routes carry absolute paths (leading `/`). A sub-route
/// carries a relative segment and nests under its parent in the route
/// tree, so its full location is the joined path: the [payment] segment
/// under [ledger] is reached at `/parties/<partyId>/payment`.
enum Routes {
  splash('/splash'),

  home('/home'),
  dukans('/dukans'),
  farms('/farms'),
  settings('/settings'),

  /// [typeParameter] says whether to add a dukan or a farm.
  partyCreate('/new-party/:$typeParameter'),

  ledger('/parties/:$partyIdParameter'),
  partyEdit('edit'),
  trade('trade'),
  payment('payment'),
  statement('entries/:$entryIdParameter'),
  entryEdit('change');

  const Routes(this.path);

  static const String typeParameter = 'type';
  static const String partyIdParameter = 'partyId';
  static const String entryIdParameter = 'entryId';

  /// On [statement]: set right after saving, to say that it worked.
  static const String savedQuery = 'saved';

  final String path;
}
