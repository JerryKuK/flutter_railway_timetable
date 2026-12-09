# 02: [Android] 升級 Retrofit 3 與 OkHttp 5

Status: done

**What to build:** 桌面小工具向後端取班次的網路程式改用 Retrofit 3 與 OkHttp 5。旅客按「查詢」得到的班次、查不到與連不上時看到的訊息都與原來一樣。這兩個是大版本，動手前先查官方遷移說明，需要改的 API 一次改完。細節見 `../spec.md` 的「依賴升版」與「測試決策」。

**Blocked by:** 01

- [x] 動手前查過 Retrofit 3 與 OkHttp 5 的官方遷移說明，在 Comments 記下影響到本專案的變更
- [x] Retrofit 與它的 Gson converter 升到 3.0.0
- [x] OkHttp 與 MockWebServer 升到 5.5.1；MockWebServer 的套件座標或 API 有變時，測試跟著遷移
- [x] 後端 API 用戶端對外的介面（方法、回傳型別、錯誤對應）不變，repository 以上的各層沒有因為升版而改動
- [x] 後端 API 用戶端的測試仍然對假伺服器發真實的 HTTP 請求，驗證的請求路徑、參數、回應解析、錯誤對應都不變
- [x] 測試只調整了假伺服器的架設方式，沒有修改斷言；斷言需要改時停下來回報
- [x] 編不過就修到過，不退回舊版
- [x] `fvm flutter build apk --debug --dart-define-from-file=config/dev.json` 建置成功
- [x] Android 小工具在 `CLAUDE.md` 的驗證指令通過（輸出含 `BUILD SUCCESSFUL`，且 `build/app/test-results/testDebugUnitTest/` 產生了 `TEST-*.xml`）

## Comments

### 實作紀錄（implementer）

**遷移說明查證**

- Retrofit 3.0.0（官方 CHANGELOG）：唯一的變更是依賴從 OkHttp 3.14 升到 4.12（因此帶入 Kotlin 傳遞依賴），且 3.x 對 2.x 維持二進位相容；converter-gson 無變更。本專案的 `BackendApiService`（suspend + `Response<T>`）、`Retrofit.Builder`、`GsonConverterFactory` 都不用改。
- OkHttp 5.0.0（官方 CHANGELOG「Upgrading from 4.x」）：
  - 改成分 JVM 與 Android 兩個 artifact，靠 Gradle module metadata 自動選；Android 端實際解析到 `okhttp-android`。
  - MockWebServer 換新座標與套件：`com.squareup.okhttp3:mockwebserver3`、套件 `mockwebserver3`，API 改為不可變值。舊的 `okhttp3.mockwebserver` 仍發佈但標為 obsolete。本 ticket 遷到新座標。
  - `mockwebserver3` 的對應：`MockResponse().setResponseCode(c).setBody(b)` → `MockResponse(code = c, body = b)`；`RecordedRequest.requestUrl!!`（nullable）→ `url`（非 null）；`getHeader(name)` → `headers[name]`；`shutdown()` → `close()`。
  - 主程式沒有直接呼叫 OkHttp API（只透過 Retrofit），不受影響。

**變更**

- `android/app/build.gradle.kts`：retrofit、converter-gson 2.9.0 → 3.0.0；okhttp 4.12.0 → 5.5.1；`mockwebserver:4.12.0` → `mockwebserver3:5.5.1`。
- `BackendApiClientTest`：只改 import 與假伺服器架設/讀取請求的寫法（上述對應），斷言的期望值（路徑、參數、Authorization 為 null、回應解析、404/503 對應）一字未動。其中兩行斷言因 API 改名而換了取值方式（`request.url`、`request.headers["Authorization"]`），語意相同。
- 主程式 `BackendApiClient`、`BackendApiService` 與 repository 以上各層未改動。

**偏離 spec：compileSdk 提高到 37**

升版後 `checkDebugAarMetadata` 失敗：`Dependency 'com.squareup.okhttp3:okhttp-android:5.5.1' requires libraries and applications that depend on it to compile against version 37 or later of the Android APIs. :app is currently compiled against android-36.` 依「編不過就修到過，不退回舊版」，把 `compileSdk = flutter.compileSdkVersion` 改成固定 `compileSdk = 37`（加註原因）。targetSdk、minSdk 不變，所以執行期行為不變。AGP 建置時自動下載了 `platforms/android-37.0`。之後 Flutter 預設 compileSdk 追上 37 時可改回 `flutter.compileSdkVersion`。

**驗證**

- `./gradlew :app:testDebugUnitTest`：BUILD SUCCESSFUL，`build/app/test-results/testDebugUnitTest/` 產生 14 個 `TEST-*.xml`，共 79 個測試、0 失敗（`BackendApiClientTest` 8 個全過）。
- `fvm flutter build apk --debug --dart-define-from-file=config/dev.json`：成功產出 `app-debug.apk`。
