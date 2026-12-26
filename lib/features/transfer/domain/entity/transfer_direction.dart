import '../../../../core/enums/railway_type.dart';

/// 轉乘的方向，決定第一段與第二段各是哪個鐵路系統。
enum TransferDirection {
  traToHsr(
    firstRailwayType: RailwayType.tra,
    secondRailwayType: RailwayType.hsr,
  ),
  hsrToTra(
    firstRailwayType: RailwayType.hsr,
    secondRailwayType: RailwayType.tra,
  );

  const TransferDirection({
    required this.firstRailwayType,
    required this.secondRailwayType,
  });

  /// 第一段的鐵路系統。
  final RailwayType firstRailwayType;

  /// 第二段的鐵路系統。
  final RailwayType secondRailwayType;

  String get label => '${firstRailwayType.label}轉乘${secondRailwayType.label}';
}
