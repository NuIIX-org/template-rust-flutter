# Dart Static Analysis & Formatting Guide (`DART_ANALYZER.md`)

Static verification commands for `app/` governed by [`app/analysis_options.yaml`](app/analysis_options.yaml):

| Purpose | Command |
| :--- | :--- |
| Format check | `dart format --output=none --set-exit-if-changed .` |
| Static analyzer | `flutter analyze --fatal-infos --fatal-warnings` |
| Tests | `flutter test --reporter expanded` |
