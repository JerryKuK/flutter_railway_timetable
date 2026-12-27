/// 整個 App 唯一回答「後端網址是什麼」的地方。
///
/// 值來自建置時 `--dart-define-from-file` 指定的 `config/dev.json` 或
/// `config/release.json`。
class ApiConfig {
  const ApiConfig(this.baseUrl);

  final String baseUrl;

  /// 在 Android 上執行且 [androidBaseUrl] 不是空的時用它，其餘情況用 [baseUrl]。
  /// 結果是空的時丟出 [StateError]，不提供預設值。
  ///
  /// 正式版只接受 https：Dart 的連線不受 Android 與 iOS 的明文 HTTP 限制管轄，
  /// 要在這裡自己擋。
  factory ApiConfig.resolve({
    required bool isAndroid,
    required String baseUrl,
    required String androidBaseUrl,
    required bool isRelease,
  }) {
    final resolved =
        isAndroid && androidBaseUrl.isNotEmpty ? androidBaseUrl : baseUrl;
    if (resolved.isEmpty) {
      throw StateError(
        '後端網址未設定：請以 --dart-define-from-file=config/dev.json'
        '（或 config/release.json）建置與執行 App。',
      );
    }
    if (isRelease && !resolved.startsWith('https://')) {
      throw StateError('正式版的後端網址必須以 https:// 開頭：$resolved');
    }
    return ApiConfig(resolved);
  }
}
