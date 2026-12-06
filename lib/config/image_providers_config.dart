import 'env_config.dart';

class ImageProvidersConfig {
  static const _assetsVersion = 2;
  static const _cloudName = String.fromEnvironment(
    'CLOUDINARY_CLOUD_NAME',
    defaultValue: 'code16',
  );
  static const _devFolder = String.fromEnvironment(
    'CLOUDINARY_DEV_FOLDER',
    defaultValue: 'elzefir/' 'assets' '/dev',
  );
  static const _prodFolder = String.fromEnvironment(
    'CLOUDINARY_PROD_FOLDER',
    defaultValue: 'elzefir/' 'assets' '/prod',
  );

  static String get publicUrl {
    if (_cloudName.isEmpty) return EnvConfig.config.publicUrl;
    final isProd = const String.fromEnvironment('ENV') == 'prod';
    final folder = isProd ? _prodFolder : _devFolder;
    return 'https://res.cloudinary.com/$_cloudName/image/upload/f_auto,q_auto/$folder/';
  }

  static String resolveImageUrl(String? path) {
    final value = path?.trim() ?? '';
    if (value.isEmpty) return '';
    if (value.startsWith('http://') || value.startsWith('https://')) {
      return value;
    }

    final base = publicUrl.endsWith('/')
        ? publicUrl.substring(0, publicUrl.length - 1)
        : publicUrl;
    final relative = value.startsWith('/') ? value.substring(1) : value;
    final uri = Uri.parse('$base/$relative');
    if (_cloudName.isEmpty) {
      final queryParameters = Map<String, String>.from(uri.queryParameters);
      queryParameters['v'] = '$_assetsVersion';
      return uri.replace(queryParameters: queryParameters).toString();
    }
    return uri.toString();
  }
}
