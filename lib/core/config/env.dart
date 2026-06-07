enum Environment { dev, staging, prod }

class Env {
  // Enforce compile-time environment configuration via dart-define (defaulting to dev)
  static const String _envString = String.fromEnvironment('ENV', defaultValue: 'dev');

  static Environment get activeEnv {
    switch (_envString.toLowerCase()) {
      case 'prod':
      case 'production':
        return Environment.prod;
      case 'staging':
        return Environment.staging;
      case 'dev':
      default:
        return Environment.dev;
    }
  }

  static String get baseUrl {
    switch (activeEnv) {
      case Environment.prod:
        return const String.fromEnvironment(
          'API_URL',
          defaultValue: 'https://cliks.softnet.com/api/v1',
        );
      case Environment.staging:
        return const String.fromEnvironment(
          'API_URL',
          defaultValue: 'https://cliks.staging-softnet.com/api/v1',
        );
      case Environment.dev:
        return const String.fromEnvironment(
          'API_URL',
          defaultValue: 'https://cliks.beta-softnet.com/api/v1',
        );
    }
  }

  static bool get enableDetailedLogging => activeEnv != Environment.prod;
}
