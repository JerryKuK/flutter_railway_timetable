
# CLAUDE.md

Behavioral guidelines to reduce common LLM coding mistakes.

For trivial tasks, use judgment instead of applying every guideline below.

## 1. Think Before Coding

**Don't assume. Don't hide confusion. Surface tradeoffs.**

Before implementing:
- State your assumptions explicitly.
- If multiple interpretations exist, present them - don't pick silently.
- If a simpler approach exists, say so. Push back when warranted.
- If something is unclear in a way that changes what gets built, name what's confusing and ask before building. Otherwise state the assumption and continue.

## 2. Simplicity First

**Minimum code that solves the problem. Nothing speculative.**

- No features beyond what was asked.
- No abstractions for single-use code.
- No "flexibility" or "configurability" that wasn't requested.
- No error handling for impossible scenarios.
- If you write 200 lines and it could be 50, rewrite it.

Ask yourself: "Would a senior engineer say this is overcomplicated?" If yes, simplify.

## 3. Surgical Changes

**Touch only what you must. Clean up only your own mess.**

When editing existing code:
- Don't "improve" adjacent code, comments, or formatting.
- Don't refactor things that aren't broken.
- Match existing style, even if you'd do it differently.
- If you notice unrelated dead code, mention it - don't delete it.

When your changes create orphans:
- Remove imports/variables/functions that YOUR changes made unused.
- Don't remove pre-existing dead code unless asked.

The test: Every changed line should trace directly to the user's request.

## 4. Goal-Driven Execution

**Define success criteria. Loop until verified.**

Transform tasks into verifiable goals:
- "Add validation" → "Write tests for invalid inputs, then make them pass"
- "Fix the bug" → "Write a test that reproduces it, then make it pass"
- "Refactor X" → "Ensure tests pass before and after"

Strong success criteria let you loop independently. Weak criteria ("make it work") require constant clarification.

---

## 語言

回應、程式碼註解、說明一律使用繁體中文，包含 skill 產出的文件（spec、ticket、ADR、`GLOSSARY.md`、審查報告）與交給 subagent 撰寫的內容。程式識別字、指令與套件名稱維持原文。

## Commit 前機密掃描

每次 `git commit` 前先 `git add`，再對暫存區執行以下兩道掃描，兩者皆 exit 0 才 commit。主 agent、subagent 與 worktree 內的 commit 都適用。

```bash
gitleaks git --pre-commit --staged --redact --no-banner
trufflehog git file://. --since-commit HEAD --results=verified,unknown --fail --no-update
```

任一道回報發現（Gitleaks exit 1、TruffleHog exit 183）就停止 commit：把該內容移出暫存區，向使用者回報檔案與規則名稱，由使用者決定後續。

新增的 markdown 檔含有機密資料而需要修正時，先通知使用者是哪個檔、哪一處，得到回覆後才修改。掃描抓到的與自己發現的都適用。

## 平台與驗證

同一套領域有三份各自建置、各自測試的實作。**平台範圍**指一項變更涉及其中哪幾個。以下指令都在 repo 根目錄執行。

Flutter 版本由 fvm 綁在 `.fvmrc`（目前 3.50.2），`flutter` 與 `dart` 一律加 `fvm` 前綴執行；機器上還沒裝這個版本時先跑 `fvm install`。

### Flutter App（`lib/`，測試在 `test/`）

```bash
fvm flutter analyze && fvm flutter test
```

- 執行 App 要帶 `--dart-define-from-file=config/dev.json`（正式版用 `config/release.json`）指定後端網址，沒帶時 App 一啟動就報錯。
- 動到 freezed、json_serializable、retrofit、injectable、drift 的標註或 `@GenerateMocks` 之後，執行 `fvm dart run build_runner build --delete-conflicting-outputs`，產生檔（`*.g.dart`、`*.freezed.dart`、`*.mocks.dart`、`*.config.dart`）與原始碼一起 commit。
- 改 drift 資料表結構時，把 `schemaVersion` 加一並補上升級步驟與升級測試；build_runner 不會更新升級用的檔，另外執行以下三個指令，產物一起 commit。`drift_schemas/` 裡已發佈版本的 JSON 不可改動。

  ```bash
  fvm dart run drift_dev schema dump lib/core/database/app_database.dart drift_schemas/
  fvm dart run drift_dev schema steps drift_schemas/ lib/core/database/app_database.steps.dart
  fvm dart run drift_dev schema generate --data-classes --companions drift_schemas/ test/core/database/generated_migrations/
  ```

### iOS 小工具（`ios/RailwayWidget/`，測試在 `ios/RailwayWidgetTests/`）

```bash
xcodebuild test -workspace ios/Runner.xcworkspace -scheme Runner \
  -destination 'platform=iOS Simulator,name=iPhone 17' \
  -only-testing:RailwayWidgetTests
```

- 測試掛在 `Runner` scheme，模擬器要 iOS 26.4 以上（`RailwayWidgetTests` 的部署目標；小工具本身是 iOS 17）。通過的依據是 Swift Testing 的 `Test run with N tests … passed`；XCTest 那行固定顯示 `Executed 0 tests`。
- 新增 Swift 檔直接放進對應資料夾（Xcode 同步群組會自動納入 target）。需要改 `.xcscheme` 或新增 target 時，請使用者在 Xcode 操作。

### Android 小工具（`android/app/src/main/kotlin/`，測試在 `android/app/src/test/`）

```bash
JBR="/Applications/Android Studio.app/Contents/jbr/Contents/Home"
(cd android && JAVA_HOME="$JBR" PATH="$JBR/bin:$PATH" ./gradlew :app:testDebugUnitTest)
```

- 本機唯一的 Java 是 Android Studio 內建的 JBR。找不到 Java 時 `gradlew` 仍回傳 0，所以通過的依據是輸出含 `BUILD SUCCESSFUL`，且 `build/app/test-results/testDebugUnitTest/` 產生了 `TEST-*.xml`（Android 的建置輸出導向 repo 根目錄的 `build/`）。

## 編碼規範

- 程式碼遵循 clean code 原則。
- 三個平台都採 Clean Architecture 分層：data、domain、presentation。
- Flutter 的 `lib/app/` 是組裝層，可以引用 core 與所有 feature；`lib/core/` 不引用 feature，core 與 feature 都不引用 `lib/app/`。
- Flutter 的狀態管理用 BLoC，依賴注入用 get_it，資料物件用 freezed，API 用戶端用 Retrofit。

## Agent skills

mattpocock-skills 工程流程（grill-with-docs → to-spec → to-tickets → implement-spec → tdd → code-review）在本專案的設定與調整。

### Issue tracker

本機 markdown，放在 `.scratch/` 並納入版控。「發佈到 issue tracker」是在這裡建檔，「取得 ticket」是讀該路徑的檔案。

- Spec：`.scratch/<feature-slug>/spec.md`
- Ticket：`.scratch/<feature-slug>/issues/<NN>-<slug>.md`，一張一檔，從 `01` 起依相依順序編號
- 狀態：檔案開頭的 `Status:` 行，`ready-for-agent` 表示可實作，完成後改為 `done`；`ready-for-human` 表示要使用者親自執行（例如模擬器實測），agent 不領取，使用者做完後改為 `done`
- 討論紀錄附加在檔尾的 `## Comments`

### Domain docs

Single-context：根目錄的 `GLOSSARY.md` 與 `docs/adr/`，有第一筆內容時才建立；探索程式碼前先讀，尚未建立就直接繼續。術語以繁體中文領域用語為條目名稱，並註明程式碼中對應的英文識別字。

### 既有行為

`.scratch/` 裡 `Status: done` 的 spec 記錄既有行為，寫 spec、拆 ticket、審查之前先讀相關的幾份。它們是完成當時的快照，之後不回頭修改：新 spec 改到既有行為時，在「補充說明」註明取代了哪一份的哪個部分；查既有行為時連後來的 spec 一起看。

### grill-with-docs

- 每個設計分支都要定出平台範圍。
- 查證事實時，同一個領域概念要對照平台範圍內每一份實作。

### to-spec

- 在 Solution 寫明平台範圍；User Stories 與 Implementation Decisions 涵蓋範圍內每個平台，範圍外的平台列入 Out of Scope。
- Seam 沿用各平台測試目錄已有的；Flutter 端最高的 seam 是 BLoC（event 進、state 出）。

### to-tickets

- 一張 ticket 是單一平台內貫穿 data → domain → presentation 與測試的切片，標題以 `[Flutter]`、`[iOS]`、`[Android]` 開頭。
- Flutter 與原生小工具共用的資料契約（`widget_stations.db` 的 schema、MethodChannel 介面）變更獨立成一張 ticket，並 block 依賴它的原生 ticket。
- 驗收條件包含該平台的驗證指令通過。

### implement-spec

- 建立 integration branch 後先 commit `.scratch/<feature-slug>/`，各 worktree 才讀得到 spec 與 ticket。
- 全新 worktree 缺少被 gitignore 的檔案。Implementer 開工前依序準備，複製來源是主工作目錄（`git worktree list` 的第一列）：
  1. `fvm flutter pub get`
  2. `fvm dart run build_runner build --delete-conflicting-outputs`
  3. Android ticket：複製 `android/gradlew`、`android/gradle/wrapper/gradle-wrapper.jar`、`android/local.properties`（pub get 產生的版本缺 `sdk.dir`，Gradle 會報 SDK location not found）
- 合併時產生檔衝突，以重跑 build_runner 的結果為準。

### tdd

- 實作一律使用 `mattpocock-skills:tdd`。
- 由 implement-spec 啟動時，spec 的 Testing Decisions 已與使用者確認過 seam，直接沿用；需要 spec 未列的 seam 時回報主 agent。
- Mock 只放在系統邊界：repository 介面與 HTTP 用戶端。資料庫與 `UserDefaults` 使用真實的 in-memory 或獨立 suite 實例，寫法比照該平台既有測試。

### code-review

- Standards 與 Spec 兩個審查 subagent 以 `model: fable`、`effort: high` 啟動；改用內建 `/code-review` 時等級用 `high`。
- 審查的 diff 排除產生檔：`git diff <fixed-point>...HEAD -- . ':(exclude)*.g.dart' ':(exclude)*.freezed.dart' ':(exclude)*.mocks.dart' ':(exclude)*.config.dart' ':(exclude)*.lock' ':(exclude)*.steps.dart' ':(exclude)test/core/database/generated_migrations/'`
- Standards 的規範來源：本檔，特別是「編碼規範」。
- Spec 軸對照 spec 的平台範圍，回報範圍內尚未實作的平台。
