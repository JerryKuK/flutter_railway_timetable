import 'package:infinite_scroll_pagination/infinite_scroll_pagination.dart';
import '../../domain/exception/timetable_date_unavailable_exception.dart';
import '../../domain/exception/timetable_query_exception.dart';

/// 一頁的項目，加上符合條件的總筆數。
typedef PageOf<T> = ({List<T> items, int total});

/// 從第一頁查詢的結果。
sealed class FirstPage<T> {
  const FirstPage();
}

/// 有資料；[paging] 是載入第一頁之後的分頁狀態。
class FirstPageLoaded<T> extends FirstPage<T> {
  final PagingState<int, T> paging;

  const FirstPageLoaded(this.paging);
}

/// 查得到，但一筆都沒有。
class FirstPageEmpty<T> extends FirstPage<T> {
  const FirstPageEmpty();
}

/// 這個營運日後端還沒有資料。
class FirstPageUnavailable<T> extends FirstPage<T> {
  const FirstPageUnavailable();
}

/// 查詢失敗；[message] 是給旅客看的錯誤字樣。
class FirstPageError<T> extends FirstPage<T> {
  final String message;

  const FirstPageError(this.message);
}

/// 分頁查詢的流程：從第一頁查、接下一頁、丟掉過期的結果、把失敗換成錯誤字樣。
///
/// 時刻表與轉乘結果的 BLoC 各用一個，再把結果換成自己的 state。
class PagedQuery<Q, T> {
  final Future<PageOf<T>> Function(Q query, int page) _fetchPage;

  Q? _lastQuery;

  /// 每次從第一頁重新查詢就加一；結果回來時代號已變，代表是過期的查詢。
  int _queryId = 0;

  /// 傳入取一頁的方式：給查詢條件與頁碼（從 1 起），回那一頁的項目與總筆數。
  PagedQuery(this._fetchPage);

  /// 上一次從第一頁查的條件；還沒查過時是 null。
  Q? get lastQuery => _lastQuery;

  /// 以 [query] 從第一頁重新查。等待期間又重新查過時回 null：這次的結果已經過期。
  Future<FirstPage<T>?> loadFirstPage(Q query) async {
    _lastQuery = query;
    final queryId = ++_queryId;
    final firstPage = await _fetchFirstPage(query);
    return queryId == _queryId ? firstPage : null;
  }

  Future<FirstPage<T>> _fetchFirstPage(Q query) async {
    try {
      final page = await _fetchPage(query, 1);
      if (page.items.isEmpty) return FirstPageEmpty<T>();
      return FirstPageLoaded(_appendPage(PagingState<int, T>(), 1, page));
    } on TimetableDateUnavailableException {
      return FirstPageUnavailable<T>();
    } catch (e) {
      return FirstPageError<T>(_errorMessage(e));
    }
  }

  /// 把下一頁接在 [paging] 後面，每一步的分頁狀態交給 [onChange]：先是標成載入中
  /// 的，再是接好的；失敗時是保留已載入的項目並記下錯誤字樣的。
  ///
  /// 正在載入、已經載完、還沒查過時什麼都不做；等待期間重新查過時，結果已經
  /// 過期，不再交給 [onChange]。
  Future<void> loadNextPage(PagingState<int, T> paging,
      void Function(PagingState<int, T> paging) onChange) async {
    final query = _lastQuery;
    if (query == null || paging.isLoading || !paging.hasNextPage) return;

    onChange(paging.copyWith(isLoading: true, error: null));
    final nextPage = paging.keys!.last + 1;
    final queryId = _queryId;
    PagingState<int, T> loaded;
    try {
      loaded = _appendPage(paging, nextPage, await _fetchPage(query, nextPage));
    } catch (e) {
      loaded = paging.copyWith(error: _errorMessage(e));
    }
    if (queryId == _queryId) onChange(loaded);
  }

  /// 把第 [key] 頁接在 [paging] 後面；已載入的筆數小於 total 時才有下一頁。
  PagingState<int, T> _appendPage(
      PagingState<int, T> paging, int key, PageOf<T> page) {
    final pages = [...?paging.pages, page.items];
    final loadedCount = pages.fold<int>(0, (sum, p) => sum + p.length);
    return paging.copyWith(
      pages: pages,
      keys: [...?paging.keys, key],
      hasNextPage: loadedCount < page.total,
      isLoading: false,
      error: null,
    );
  }

  /// 第一頁與下一頁失敗共用的錯誤字樣。
  String _errorMessage(Object e) {
    if (e is TimetableQueryException) {
      return switch (e.reason) {
        TimetableQueryFailure.timeout => '連線逾時，請檢查網路後重試',
        TimetableQueryFailure.rateLimited => 'API 請求頻率超限，請稍後再試',
        TimetableQueryFailure.other => e.detail ?? '連線失敗',
      };
    }
    return e.toString();
  }
}
