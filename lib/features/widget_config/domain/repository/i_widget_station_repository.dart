abstract interface class IWidgetStationRepository {
  /// 把兩站排到 [system] 清單的最前面，其餘照原本的順序，超出上限的從後面擠掉。
  /// 清單不足上限時不動。
  Future<void> setFront({
    required String fromName,
    required String fromId,
    required String toName,
    required String toId,
    required String system,
  });
  Future<void> initDefaultsIfNeeded();
}
