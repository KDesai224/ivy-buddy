/// Build-time configuration, supplied by `--dart-define-from-file`:
///
/// ```sh
/// flutter run --dart-define-from-file=config/local.json
/// ```
///
/// `String.fromEnvironment` is const-folded at compile time, so these are
/// baked into the binary — no runtime file reads, and no risk of shipping a
/// debug build that quietly points at production.
library;

enum Flavor { local, staging, prod }

abstract final class AppConfig {
  static const String _flavor = String.fromEnvironment('FLAVOR', defaultValue: 'local');

  /// Origin of the .NET Web API, no trailing slash.
  ///
  /// The default suits a desktop or iOS-simulator run. An Android emulator
  /// reaches the host at 10.0.2.2, and a physical device needs the machine's
  /// LAN address — use `config/local.json` rather than editing this.
  static const String apiBaseUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: 'http://localhost:5080',
  );

  /// Object-storage / CDN origin serving voice files and lesson images.
  /// Content payloads carry absolute URLs, so this is only needed for
  /// diagnostics and for rewriting hosts in local development.
  static const String assetBaseUrl = String.fromEnvironment(
    'ASSET_BASE_URL',
    defaultValue: 'http://localhost:9000/ivybuddy-assets',
  );

  static Flavor get flavor => switch (_flavor) {
        'prod' => Flavor.prod,
        'staging' => Flavor.staging,
        _ => Flavor.local,
      };

  static bool get isProd => flavor == Flavor.prod;
}
