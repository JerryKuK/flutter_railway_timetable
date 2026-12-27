import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';
import 'package:flutter_railway_timetable/core/enums/railway_type.dart';
import 'package:flutter_railway_timetable/core/theme/railway_theme.dart';
import 'package:flutter_railway_timetable/features/timetable/domain/entity/station.dart';
import 'package:flutter_railway_timetable/features/timetable/domain/station_list.dart';

const _textColor = Color(0xFF1F2937);
const _mutedColor = Color(0xFF6B7280);
const _faintColor = Color(0xFF9CA3AF);
const _surfaceColor = Color(0xFFF3F4F6);
const _dotColor = Color(0xFFD1D5DB);

/// 同一個縣市的車站，是清單裡的一段。
class _CitySection {
  final String city;
  final List<Station> stations;

  const _CitySection(this.city, this.stations);
}

class StationPickerModal extends StatefulWidget {
  /// 左側的縣市索引。
  static const cityRailKey = Key('stationPickerCityRail');

  /// 右側的車站清單。
  static const stationListKey = Key('stationPickerStationList');

  final String title;
  final List<Station> stations;
  final RailwayType railwayType;

  /// 底部視窗的捲動控制器；接在把手與標題列上，拖它們就能調整視窗高度。
  final ScrollController sheetScrollController;
  final String? selectedStationId;
  final bool isLoading;
  final String? errorMessage;
  final VoidCallback? onRetry;

  const StationPickerModal({
    super.key,
    required this.title,
    required this.stations,
    required this.railwayType,
    required this.sheetScrollController,
    this.selectedStationId,
    this.isLoading = false,
    this.errorMessage,
    this.onRetry,
  });

  @override
  State<StationPickerModal> createState() => _StationPickerModalState();
}

class _StationPickerModalState extends State<StationPickerModal> {
  // 段落標題與車站列用固定高度，每一段的捲動位置才能直接算出來。
  static const _sectionHeaderHeight = 28.0;
  static const _stationRowHeight = 48.0;
  static const _railItemHeight = 42.0;
  static const _railTopPadding = 4.0;

  /// 後端取不出縣市的車站歸在這一段。
  static const _otherCity = '其他';

  // 台灣縣市由北到南的地理順序
  static const _geoOrder = [
    '基隆市', '臺北市', '台北市', '新北市', '桃園市',
    '新竹市', '新竹縣', '苗栗縣', '臺中市', '台中市',
    '彰化縣', '南投縣', '雲林縣', '嘉義市', '嘉義縣',
    '臺南市', '台南市', '高雄市', '屏東縣',
    '宜蘭縣', '花蓮縣', '臺東縣', '台東縣',
  ];

  final _searchController = TextEditingController();
  String _searchQuery = '';

  late final List<_CitySection> _sections = _groupByCity(widget.stations);

  /// 每一段在清單裡的起點。
  late final List<double> _sectionOffsets = _startOffsets(_sections);

  /// 左側標示的那一段：開啟時是已選車站的縣市，之後跟著清單捲到的位置。
  late int _activeSection = math.max(
    0,
    _sections.indexWhere((section) => section.stations
        .any((station) => station.stationId == widget.selectedStationId)),
  );

  late final ScrollController _listController = ScrollController(
    initialScrollOffset: _initialListOffset(),
  )..addListener(_onListScroll);
  final _railController = ScrollController();

  RailwayTheme get _theme => RailwayTheme.of(widget.railwayType);

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance
        .addPostFrameCallback((_) => _revealRailItem(_activeSection));
  }

  @override
  void dispose() {
    _searchController.dispose();
    _listController.dispose();
    _railController.dispose();
    super.dispose();
  }

  /// 開啟時清單捲到的位置：已選車站的上方留一站，旅客看得到它前後的車站；
  /// 沒有已選車站時停在第一個縣市的開頭。
  double _initialListOffset() {
    if (_sections.isEmpty) return 0;
    final index = _sections[_activeSection].stations.indexWhere(
        (station) => station.stationId == widget.selectedStationId);
    return _sectionOffsets[_activeSection] +
        math.max(0, index - 1) * _stationRowHeight;
  }

  static List<double> _startOffsets(List<_CitySection> sections) {
    final offsets = <double>[];
    var offset = 0.0;
    for (final section in sections) {
      offsets.add(offset);
      offset += _sectionExtent(section);
    }
    return offsets;
  }

  void _onListScroll() {
    // 捲過頭回彈時位置是負的，仍算第一段；加 0.5 是容許浮點誤差，
    // 剛好跳到某一段的起點時要算那一段。
    final section = math.max(
      0,
      _sectionOffsets
          .lastIndexWhere((start) => start <= _listController.offset + 0.5),
    );
    if (section == _activeSection) return;
    setState(() => _activeSection = section);
    _revealRailItem(section);
  }

  /// 標示的縣市在左側畫面外時，捲到看得見。
  void _revealRailItem(int index) {
    if (!_railController.hasClients) return;
    final position = _railController.position;
    final top = _railTopPadding + index * _railItemHeight;
    final bottom = top + _railItemHeight;
    if (top < position.pixels) {
      position.jumpTo(top);
    } else if (bottom > position.pixels + position.viewportDimension) {
      position.jumpTo(bottom - position.viewportDimension);
    }
  }

  static List<_CitySection> _groupByCity(List<Station> stations) {
    final byCity = <String, List<Station>>{};
    for (final station in stations) {
      final city = station.city.isEmpty ? _otherCity : station.city;
      byCity.putIfAbsent(city, () => []).add(station);
    }
    final cities = byCity.keys.toList()
      ..sort((a, b) {
        final byRank = _cityRank(a).compareTo(_cityRank(b));
        return byRank != 0 ? byRank : a.compareTo(b);
      });
    return [for (final city in cities) _CitySection(city, byCity[city]!)];
  }

  /// 地理順序裡的縣市照順序排，其餘縣市排在後面，「其他」排最後。
  static int _cityRank(String city) {
    if (city == _otherCity) return _geoOrder.length + 1;
    final index = _geoOrder.indexOf(city);
    return index == -1 ? _geoOrder.length : index;
  }

  static double _sectionExtent(_CitySection section) =>
      _sectionHeaderHeight + section.stations.length * _stationRowHeight;

  /// 站名含關鍵字的車站，跨縣市，順序與清單相同。
  List<({String city, Station station})> get _searchResults => [
        for (final section in _sections)
          for (final station in section.stations.matching(_searchQuery))
            (city: section.city, station: station),
      ];

  @override
  Widget build(BuildContext context) {
    return Container(
      clipBehavior: Clip.antiAlias,
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(26)),
        boxShadow: [
          BoxShadow(
            color: Color(0x2E0F172A),
            blurRadius: 40,
            offset: Offset(0, -10),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          SingleChildScrollView(
            controller: widget.sheetScrollController,
            physics: const ClampingScrollPhysics(),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [_buildHandle(), _buildHeader(context)],
            ),
          ),
          _buildSearchBox(),
          const Divider(height: 1, thickness: 1, color: _surfaceColor),
          Expanded(child: _buildContent()),
        ],
      ),
    );
  }

  Widget _buildHandle() {
    return Container(
      margin: const EdgeInsets.only(top: 10, bottom: 2),
      width: 42,
      height: 5,
      decoration: BoxDecoration(
        color: _dotColor,
        borderRadius: BorderRadius.circular(3),
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 10),
      child: Row(
        children: [
          Text(
            widget.title,
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w700,
              color: _textColor,
            ),
          ),
          const Spacer(),
          GestureDetector(
            onTap: () => Navigator.of(context).pop(),
            child: Container(
              width: 32,
              height: 32,
              decoration: BoxDecoration(
                color: _surfaceColor,
                borderRadius: BorderRadius.circular(16),
              ),
              child: const Icon(Icons.close, color: _mutedColor, size: 18),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSearchBox() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 4, 20, 10),
      child: Container(
        height: 42,
        decoration: BoxDecoration(
          color: _surfaceColor,
          borderRadius: BorderRadius.circular(12),
        ),
        padding: const EdgeInsets.symmetric(horizontal: 14),
        child: Row(
          children: [
            const Icon(Icons.search, color: _faintColor, size: 16),
            const SizedBox(width: 8),
            Expanded(
              child: TextField(
                controller: _searchController,
                onChanged: (v) => setState(() => _searchQuery = v.trim()),
                style: const TextStyle(fontSize: 14, color: _textColor),
                decoration: const InputDecoration(
                  hintText: '搜尋站名…',
                  hintStyle: TextStyle(color: _faintColor, fontSize: 14),
                  border: InputBorder.none,
                  isDense: true,
                  contentPadding: EdgeInsets.zero,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildContent() {
    if (widget.isLoading) {
      return Center(child: CircularProgressIndicator(color: _theme.accent));
    }

    if (widget.errorMessage != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.error_outline,
                  color: Color(0xFFE74C3C), size: 48),
              const SizedBox(height: 12),
              Text(
                widget.errorMessage!,
                style: const TextStyle(color: _textColor, fontSize: 14),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 16),
              if (widget.onRetry != null)
                TextButton(
                  onPressed: widget.onRetry,
                  style: TextButton.styleFrom(
                    backgroundColor: _theme.accent,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(20),
                    ),
                    padding: const EdgeInsets.symmetric(
                        horizontal: 24, vertical: 10),
                  ),
                  child: const Text('重試'),
                ),
            ],
          ),
        ),
      );
    }

    // 搜尋時清單留在原地不拆掉，清空搜尋後回到原本捲到的位置。
    return IndexedStack(
      index: _searchQuery.isEmpty ? 0 : 1,
      children: [_buildBrowser(), _buildSearchResults()],
    );
  }

  /// 左側縣市索引加右側依縣市分段的車站清單。
  Widget _buildBrowser() {
    if (_sections.isEmpty) {
      return const Center(
        child: Text(
          '沒有車站資料',
          style: TextStyle(color: _faintColor, fontSize: 13),
        ),
      );
    }
    return Row(
      children: [
        _buildCityRail(),
        Expanded(child: _buildStationList()),
      ],
    );
  }

  Widget _buildCityRail() {
    return Container(
      key: StationPickerModal.cityRailKey,
      width: 84,
      color: const Color(0xFFF7F8FA),
      child: ListView.builder(
        controller: _railController,
        padding: const EdgeInsets.only(top: _railTopPadding, bottom: 20),
        itemExtent: _railItemHeight,
        itemCount: _sections.length,
        itemBuilder: (context, index) {
          final isActive = index == _activeSection;
          return Semantics(
            button: true,
            selected: isActive,
            child: InkWell(
              onTap: () => _listController.jumpTo(_sectionOffsets[index]),
              child: Container(
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: isActive ? Colors.white : Colors.transparent,
                  border: Border(
                    left: BorderSide(
                      width: 3,
                      color: isActive ? _theme.accent : Colors.transparent,
                    ),
                  ),
                ),
                child: Text(
                  _sections[index].city,
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: isActive ? FontWeight.w700 : FontWeight.w500,
                    color: isActive ? _textColor : const Color(0xFF4B5563),
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildStationList() {
    return LayoutBuilder(
      builder: (context, constraints) {
        // 清單底下留白，最後一個縣市才捲得到最上面。
        final bottomSpace = math.max(
          20.0,
          constraints.maxHeight - _sectionExtent(_sections.last),
        );
        return CustomScrollView(
          key: StationPickerModal.stationListKey,
          controller: _listController,
          slivers: [
            for (final section in _sections)
              SliverMainAxisGroup(
                slivers: [
                  PinnedHeaderSliver(child: _buildSectionHeader(section.city)),
                  SliverFixedExtentList(
                    itemExtent: _stationRowHeight,
                    delegate: SliverChildBuilderDelegate(
                      (context, index) => _buildPickableRow(
                        context,
                        section.stations[index],
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                      ),
                      childCount: section.stations.length,
                    ),
                  ),
                ],
              ),
            SliverPadding(padding: EdgeInsets.only(bottom: bottomSpace)),
          ],
        );
      },
    );
  }

  Widget _buildSectionHeader(String city) {
    return Container(
      height: _sectionHeaderHeight,
      color: Colors.white,
      padding: const EdgeInsets.fromLTRB(16, 6, 16, 2),
      alignment: Alignment.centerLeft,
      child: Text(
        city,
        style: const TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w600,
          color: _mutedColor,
        ),
      ),
    );
  }

  Widget _buildSearchResults() {
    final results = _searchResults;
    if (results.isEmpty) {
      return Center(
        child: Text(
          '找不到「$_searchQuery」的車站',
          style: const TextStyle(color: _faintColor, fontSize: 13),
        ),
      );
    }
    return ListView.builder(
      padding: const EdgeInsets.only(bottom: 20),
      itemCount: results.length,
      itemBuilder: (context, index) => _buildPickableRow(
        context,
        results[index].station,
        city: results[index].city,
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
      ),
    );
  }

  /// 一列可以點選的車站；有 [city] 時在站名下方顯示縣市。
  Widget _buildPickableRow(
    BuildContext context,
    Station station, {
    required EdgeInsets padding,
    String? city,
  }) {
    final theme = _theme;
    final isSelected = station.stationId == widget.selectedStationId;
    return Semantics(
      selected: isSelected,
      child: InkWell(
        onTap: () => Navigator.of(context).pop(station),
        child: Container(
          padding: padding,
          decoration: BoxDecoration(
            color: isSelected ? theme.accentSoft : Colors.white,
            border: const Border(bottom: BorderSide(color: _surfaceColor)),
          ),
          child: Row(
            children: [
              Container(
                width: 8,
                height: 8,
                decoration: BoxDecoration(
                  color: isSelected ? theme.accent : _dotColor,
                  shape: BoxShape.circle,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      station.stationName,
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight:
                            isSelected ? FontWeight.w600 : FontWeight.w500,
                        color: isSelected ? theme.accent : _textColor,
                      ),
                    ),
                    if (city != null) ...[
                      const SizedBox(height: 2),
                      Text(
                        city,
                        style:
                            const TextStyle(fontSize: 11, color: _mutedColor),
                      ),
                    ],
                  ],
                ),
              ),
              if (isSelected) Icon(Icons.check, color: theme.accent, size: 18),
            ],
          ),
        ),
      ),
    );
  }
}

/// 顯示車站選擇 Modal，回傳使用者選擇的 [Station]，取消則回傳 null
Future<Station?> showStationPickerModal(
  BuildContext context, {
  required String title,
  required List<Station> stations,
  required RailwayType railwayType,
  String? selectedStationId,
  bool isLoading = false,
  String? errorMessage,
  VoidCallback? onRetry,
}) {
  return showModalBottomSheet<Station>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (_) => DraggableScrollableSheet(
      initialChildSize: 0.75,
      minChildSize: 0.5,
      maxChildSize: 0.95,
      expand: false,
      builder: (_, scrollController) => StationPickerModal(
        title: title,
        stations: stations,
        railwayType: railwayType,
        sheetScrollController: scrollController,
        selectedStationId: selectedStationId,
        isLoading: isLoading,
        errorMessage: errorMessage,
        onRetry: onRetry,
      ),
    ),
  );
}
