# Router

How navigation works: one route enum, one derived gate, and a redirect policy that is pure and unit-tested. The router reads a single provider and enforces its decision; nothing else navigates on app-state changes.

## The gate

`routerStateProvider` gives one destination: **splash** while startup is pending or failed, then **home**. The splash route hosts the startup widget, so a failed startup shows its retry button.

`RedirectGate.redirect(path, gate)` enforces it. At splash every path goes to `/splash`; after that only `/splash` and `/` go to `/home`, and every other route is left alone. It never returns the path being visited, which is what prevents redirect loops.

Pages never push a route because startup finished; the gate does that. A new gate, such as a sign-in or a forced update, is another early return in `routerState`.

## Moving between party screens

Use the methods on `context` in `party_navigation.dart` (`context.openLedger(id)`, `context.openTrade(id)`), so ids are put in the path in one place. After saving a new record the form is *replaced*, so Back never returns to a filled form.

## Adding a route

1. Add a member to the `Routes` enum in `presentation/core/router/routes.dart`. Top-level routes carry an absolute path (leading `/`); sub-routes carry a relative segment and nest under their parent.
2. Register it in the matching `parts/<feature>_routes.dart` file:

```dart
GoRoute(
  path: Routes.newFeature.path,
  name: Routes.newFeature.name,
  pageBuilder: (context, state) =>
      const MaterialPage(child: NewFeaturePage()),
),
```

3. Nothing else: the gate allows every route once startup is done.

Route paths and names exist only on the enum. Never declare a path string anywhere else; `GoRoute.path`, `GoRoute.name`, and every navigation call read the same member, so the two cannot drift.

## Testing

`test/presentation/core/router/` holds the patterns:

- `redirect_gate_test.dart` — the policy matrix: what each gate pins, allows, and redirects, including idempotency. Pure function in, expectation out; no widgets, no router.
