import 'package:flutter_secure_storage/flutter_secure_storage.dart';

/// Centralized wrapper around [FlutterSecureStorage].
///
/// Backed by the iOS Keychain and Android Keystore. Use this for
/// authentication tokens and other sensitive credentials only —
/// non-sensitive app data (preferences, cached UI state, flags) should
/// continue to use Hive via [DataStore]/`box`.
class SecureStorageService {
  SecureStorageService._();

  static final SecureStorageService instance = SecureStorageService._();

  static const AndroidOptions _androidOptions = AndroidOptions(
    encryptedSharedPreferences: true,
  );

  static const IOSOptions _iosOptions = IOSOptions(
    accessibility: KeychainAccessibility.first_unlock,
  );

  final FlutterSecureStorage _storage = const FlutterSecureStorage(
    aOptions: _androidOptions,
    iOptions: _iosOptions,
  );

  Future<void> write({required String key, required String? value}) async {
    if (value == null || value.isEmpty) {
      await _storage.delete(key: key);
      return;
    }
    await _storage.write(key: key, value: value);
  }

  Future<String?> read({required String key}) {
    return _storage.read(key: key);
  }

  Future<bool> containsKey({required String key}) {
    return _storage.containsKey(key: key);
  }

  Future<void> delete({required String key}) {
    return _storage.delete(key: key);
  }

  Future<void> deleteAll() {
    return _storage.deleteAll();
  }
}

/// Keys used for sensitive values in [SecureStorageService].
///
/// Kept identical to the historical Hive key names so existing
/// integrations and expectations around key naming are preserved.
class SecureStorageKeys {
  SecureStorageKeys._();

  static const String token = 'token';
  static const String bearerToken = 'bearerToken';
}
