# Build configuration

One JSON file per target, passed to Flutter at build time:

```sh
flutter run   --dart-define-from-file=config/local.json
flutter build apk --dart-define-from-file=config/prod.json
```

Values land in `lib/config/app_config.dart` via `String.fromEnvironment`, which
is const-folded — the URLs are compiled into the binary.

`staging` and `prod` point at `.invalid` hostnames on purpose. No hosting
provider has been chosen yet (CLAUDE.md), so there is nothing real to point at;
a build that reaches the network with these values fails loudly instead of
silently talking to the wrong host. Fill them in once the provider is picked.

These files hold hostnames only. Never put secrets here — `--dart-define`
values are readable in the shipped binary.
