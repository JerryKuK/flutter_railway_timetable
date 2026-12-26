import '../../../../core/enums/railway_type.dart';

/// 轉乘的方向，決定第一段與第二段各是哪個鐵路系統。
enum TransferDirection {
  traToHsr(firstLeg: RailwayType.tra, secondLeg: RailwayType.hsr),
  hsrToTra(firstLeg: RailwayType.hsr, secondLeg: RailwayType.tra);

  const TransferDirection({required this.firstLeg, required this.secondLeg});

  final RailwayType firstLeg;
  final RailwayType secondLeg;

  String get label => '${firstLeg.label}轉乘${secondLeg.label}';
}
