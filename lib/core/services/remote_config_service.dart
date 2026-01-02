import 'package:firebase_remote_config/firebase_remote_config.dart';

class RemoteConfigService {
  static final RemoteConfigService _instance = RemoteConfigService._internal();
  factory RemoteConfigService() => _instance;
  RemoteConfigService._internal();

  final FirebaseRemoteConfig _remoteConfig = FirebaseRemoteConfig.instance;

  Future<void> initialize() async {
    await _remoteConfig.setConfigSettings(RemoteConfigSettings(
      fetchTimeout: const Duration(seconds: 10),
      minimumFetchInterval: const Duration(hours: 1),
    ));

    await _remoteConfig.setDefaults({
      'app_version': '1.0.0',
      'maintenance_mode': false,
      'force_update': false,
      'min_version': '1.0.0',
      'features_enabled': true,
    });

    await fetchAndActivate();
  }

  Future<bool> fetchAndActivate() async {
    try {
      final updated = await _remoteConfig.fetchAndActivate();
      return updated;
    } catch (e) {
      return false;
    }
  }

  String getString(String key) {
    return _remoteConfig.getString(key);
  }

  bool getBool(String key) {
    return _remoteConfig.getBool(key);
  }

  int getInt(String key) {
    return _remoteConfig.getInt(key);
  }

  double getDouble(String key) {
    return _remoteConfig.getDouble(key);
  }

  Map<String, dynamic> getAll() {
    return _remoteConfig.getAll();
  }

  // Feature flags
  bool get isMaintenanceMode => getBool('maintenance_mode');
  bool get isForceUpdateRequired => getBool('force_update');
  String get minVersion => getString('min_version');
  String get appVersion => getString('app_version');
  bool get areFeaturesEnabled => getBool('features_enabled');
}