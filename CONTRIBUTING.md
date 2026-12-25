# Contributing

1. Read [AGENTS.md](AGENTS.md) and [CONTEXT.md](CONTEXT.md). They are short, and hold for people and coding agents alike.
2. Branch from the default branch, `template/layered-clean-architecture`.
3. Write the test first, then the change. Update the page in `docs/` it affects.
4. Run the checks CI runs:

   ```bash
   dart format .
   ```

   ```bash
   dart run tool/check.dart
   ```

5. Commit as `<type>(<scope>): <summary>`, for example `fix(ledger): keep the date when a sale is edited`. Types: `feat`, `fix`, `refactor`, `perf`, `test`, `docs`, `build`, `ci`, `chore`.
6. Open a pull request with screenshots for any change to a screen.

Generated files (`*.g.dart`, `*.mapper.dart`, `*.freezed.dart`, `lib/src/core/gen/`) are not committed.
