# Good Eats v2 — 친구들 취향을 합쳐 3분 안에 밥집 한 곳

GAI3008-01 응용모바일프로그래밍 · 기말 개인 프로젝트 (중간고사 앱 v2)

## 1. 앱 소개

Good Eats는 같이 밥 먹을 친구 2~6명의 취향(음식 종류 · 예산 · 거리)을 합쳐 신촌 식당 후보를 점수순으로 보여 주고, 투표로 한 곳을 정하는 Flutter 앱이다. 단톡방에서 "아무거나"가 반복되는 시간을 줄이는 것이 목적이다. 중간고사 때는 화면만 있었고, 기말에서는 json-server에 그룹 · 취향 · 투표를 실제로 저장한다.

| 후보 목록 | 상세 · 투표 | 결과 |
|---|---|---|
| ![후보](docs/screenshots/v2/05_candidates.png) | ![상세](docs/screenshots/v2/06_detail.png) | ![결과](docs/screenshots/v2/08_result_front.png) |

- 중간고사 1분 데모: https://youtu.be/qNA78QIYfPE
- 기말 발표 영상 (5분 48초): https://youtu.be/KFyO9Ja21ow
- 기말 30초 데모 (안드로이드 에뮬레이터): https://youtu.be/hRyGHJ4gpaw

## 2. 문제와 목적

- **누구의 어떤 순간:** 수업이 끝나고 친구 3~4명과 밥을 먹으려는 신촌 캠퍼스 학생이, 단톡방에서 "어디 갈래?" → "아무거나" → "그건 별로"를 반복하는 순간.
- **근거 (고객 여정의 최저점):** 중간고사에서 그린 [사용자 저니](docs/사용자저니.md)의 최저점은 **의견 조율 (−2)** 이다. 결정 도구가 없어 대화로만 조율하다 보니 "또 30분째…"가 된다. 직접 관찰한 우리 친구 그룹도 최소 30분이 걸렸다.
- **목적:** 각자의 취향을 합쳐 3분 안에 한 곳을 정한다.
- **이뤘는지 판단하는 기준:** ① 실기기에서 그룹 만들기 → 결과까지 끝까지 돈다 ② 친구 2~3명이 써 봤을 때 결정까지 3분 이내 ③ "다음에도 이걸로 정하겠다"고 답한 사람 수. 결과는 [5장](#5-검증과-고찰)과 [verification.md](docs/verification.md)에 적는다.

### 중간고사 → 기말, 달라진 것 3가지
1. 화면만 있던 앱(GET만) → json-server에서 읽고 **쓰는** 앱 (POST · PATCH · DELETE)
2. 상태관리 없음 → `GroupViewModel`(Provider) 하나를 화면 5개가 같이 본다
3. 취향 배틀 3라운드 → 취향 입력 + 투표. 실제 점수로 순위를 계산하고 왜 그 순위인지 보여 준다

## 3. 사용 기술

| 기술 | 어디에 |
|---|---|
| Future · async/await | `lib/data/*_repository.dart` (서버 호출), `lib/viewmodel/group_view_model.dart` (저장이 끝난 뒤 상태 변경) |
| Stateless · Stateful | 클래스마다 고른 이유를 주석 한 줄로 적음. 예: `CandidateListPage`는 읽기만 해서 Stateless, `FlipCard`는 뒤집힌 정도가 바뀌어서 Stateful |
| Form · 입력 검증 | 화면① `group_create_page.dart`, 화면② `preference_form.dart`, 규칙은 `lib/model/validators.dart` 한 곳 |
| FutureBuilder | 화면③ 후보 목록 4상태, 화면⑤ AI 한 줄 이유 4상태 |
| Provider | `lib/main.dart`에서 `GroupViewModel` · `SettingsViewModel` 제공, 화면①~⑤가 공유 |
| json-server | `mock_server/db.json`: `/restaurants` `/groups` `/votes` `/reasons` |
| 외부 API | Open-Meteo 현재 날씨 (키 없음, 실패해도 정상 동작) |

패키지는 `provider`, `http` 두 개를 쓴다.

## 4. 설계와 구현

### 시스템 아키텍처
```mermaid
flowchart TD
  UI["화면①~⑤ (lib/ui)<br/>보여 주고 입력만 받음"] -- "watch / read" --> VM["GroupViewModel (Provider)<br/>그룹 · 취향 · 투표 · 순위 = SSOT"]
  UI -- "다크패턴 예시 켜기/끄기" --> SV[SettingsViewModel]
  VM --> R["Repository (lib/data)<br/>주소와 JSON 변환"]
  R --> JS[(json-server)]
  R --> OM[(Open-Meteo)]
```
층마다 아는 것과 모르는 것, 코드와 비교해 달라진 점: [architecture.md](docs/architecture.md)

### 데이터 흐름 (취향 한 건)
가져오기: 화면② Form → 정리: 검증 후 `Preference` 객체, `PATCH /groups/:id` → 보여 주기: 화면③ 후보 목록 → 가공: 멤버별 점수를 더해 순위 계산 → 공유: 화면④ "누구의 취향과 맞나요", 화면⑤ 결과. 자세히: [data-flow.md](docs/data-flow.md)

**점수 규칙** (`lib/viewmodel/scoring.dart`): 멤버마다 좋아하는 음식 +3, 예산 안 +1, 거리 안 +1. 비 오는 날 0.5km 이내 +2. 누구의 예산이나 거리에도 맞지 않는 식당은 뺀다.

### 화면 5개 흐름
| # | 화면 | 하는 일 | 서버 |
|---|---|---|---|
| ① | 그룹 만들기 | 이름 1~10자, 멤버 2~6명, 중복 금지 | `POST /groups` |
| ② | 취향 입력 | 음식 1개 이상, 5,000~50,000원, 0.1~3km | `PATCH /groups/:id` |
| ③ | 추천 후보 | 점수순 목록, 취향을 고치면 바로 순위 변경 | `GET /restaurants` |
| ④ | 상세 · 투표 | 누구의 어떤 취향과 맞는지, 무작위 순서로 한 사람 한 표 | `POST /votes`, 재투표 `PATCH /votes/:id` |
| ⑤ | 결과 | 카드 뒤집기 → 뒤집은 뒤에 AI 한 줄 이유, 득표, 백업 후보 2곳 | `GET /reasons`, 다시 투표 `DELETE /votes/:id` |

### 4상태 (화면③)
| 로딩 | 오류 | 빈 | 데이터 |
|---|---|---|---|
| ![로딩](docs/screenshots/v2/04_loading.png) | ![오류](docs/screenshots/v2/15_error.png) | ![빈](docs/screenshots/v2/14_empty.png) | ![데이터](docs/screenshots/v2/05_candidates.png) |

### 애니메이션: 왜 움직이나
| 움직임 | 왜 | 코드 |
|---|---|---|
| Hero (③ → ④) | 목록에서 누른 그 식당이 이 화면이 됐다는 **맥락을 잇는다** | `restaurant_avatar.dart` |
| AnimatedList (③) | 취향을 바꾼 **결과를 알린다** (무엇이 빠지고 들어왔나) | `animated_rank_list.dart` |
| 3D 카드 뒤집기 (⑤) | 결정이 끝났다는 **결과를 알린다** | `flip_card.dart` |

기기의 동작 줄이기(Reduce Motion)가 켜져 있으면 세 가지 모두 즉시 표시한다 (`motion.dart`).

## 5. 검증과 고찰

- **자동 확인:** `flutter analyze` 문제 0개, `flutter test` 17개 통과, `flutter build web` 성공 (Windows, Flutter 3.47.4)
- **기기 결과:** 안드로이드 에뮬레이터(Android 17)에 설치해 ①→⑤ 끝까지 동작. 아이폰과 Windows만 있고 Mac이 없어서 실기기에는 설치하지 못했다 → [verification.md](docs/verification.md) 3장
- **판단 기준과 비교:** 친구 2명이 써 봤고 결정까지 2분, 1분 30초로 목표 3분 안이었다. 둘 다 "다음에도 쓰겠다"고 답했다.

| 리뷰 | 판단 | 이유 · 결과 |
|---|---|---|
| 사용자 B: 카드를 뒤집기 전에 AI 이유가 결과를 알려 준다 | **반영** `c0e01ac` | 뒤집는 순간의 의미가 사라져서, 뒤집은 뒤에만 이유와 득표를 보여 준다 |
| 사용자 A: 투표할 때 누가 할지 골라야 해서 막혔다 | **반영** `01fe078` | 순서를 무작위로 섞고 다음 차례를 자동으로 고른다 |
| 사용자 A: 한 사람이 여러 곳에 투표하고 싶다 | **보류** | 투표가 끝나는 조건, 동점 규칙, 저장 방식이 함께 바뀐다. 다음 버전에서 한다 |

자세히: [verification.md](docs/verification.md) 4장

### 다크패턴 예시 1개: 잘못된 계층 구조
<img src="docs/screenshots/v2/13_dark_pattern.png" width="260" alt="다크패턴 예시와 정직한 버전">

화면④의 ⋮ 메뉴에서 켤 때만 보인다. 나쁜 예는 가상의 제휴 식당 버튼만 크고 밝게, 내가 고르던 식당은 작고 흐리게 만든다. 눈에 띄는 쪽이 기본 선택처럼 보여서, 친구들의 취향이 아니라 광고가 결과를 정하게 된다. 정직한 버전은 두 선택지의 크기와 색이 같다. 눌러도 투표나 저장은 되지 않는다. 자세히: [dark-patterns.md](docs/dark-patterns.md)

### 알려진 한계
- 폰 한 대로 한자리에서 같이 정하는 방식이다. 각자 폰으로 하면 오래 걸리거나 무시할 수 있어서 이렇게 골랐지만, 떨어져 있는 친구와는 쓸 수 없다.
- 한 사람이 한 곳에만 투표할 수 있다 (사용자 A 리뷰, 다음 버전).
- AI 한 줄 이유는 식당마다 미리 준비한 문장을 5초 로딩 뒤에 보여 주는 것이라, 실제 그룹의 취향과 딱 맞지 않을 수 있다. 화면에 "AI 생성 예시"로 표시한다.
- 식당 12곳의 가격과 거리는 예시 데이터다.
- 중간고사에 있던 "못 먹는 음식 제외"는 아직 없다.
- 서버가 노트북에서 돌아서, 실제 폰으로 쓰려면 노트북과 같은 와이파이에 있어야 한다.

## 6. 실행 방법

준비물: Flutter 3.44 이상, Node.js 18 이상.

```bash
# 터미널 1: json-server
cd mock_server
npm i
npm run mock          # http://localhost:3000/restaurants 가 열리면 OK

# 터미널 2: 앱
flutter pub get
flutter run -d chrome
```

| 실행 대상 | 서버 주소 | 명령 |
|---|---|---|
| 같은 PC의 Chrome · Windows | `http://localhost:3000` | `flutter run -d chrome` |
| Android 에뮬레이터 | `http://10.0.2.2:3000` | `flutter run --dart-define=API_BASE=http://10.0.2.2:3000` |
| Android 실기기 (같은 와이파이) | `http://<PC IP>:3000` | `flutter run --dart-define=API_BASE=http://<PC IP>:3000` |
| 아이폰 Safari (같은 와이파이) | `http://<PC IP>:3000` | `flutter run -d web-server --web-hostname 0.0.0.0 --web-port 8080 --dart-define=API_BASE=http://<PC IP>:3000` 실행 후 폰에서 `http://<PC IP>:8080` 접속 |

- PC IP는 `ipconfig`의 IPv4 주소. 방화벽 창이 뜨면 개인 네트워크를 허용한다.
- 아이폰에 네이티브 앱을 설치하려면 Mac(Xcode)이 필요해서, Windows에서는 안드로이드 에뮬레이터로 확인했다 (Safari 접속은 가능한 방법이지만 해 보지 않음).
- 비 오는 날 장면을 보려면 `--dart-define=FORCE_RAIN=true`를 붙인다 (위 스크린샷도 이 옵션으로 찍음).
- 데모 전에 그룹과 투표를 비우려면 서버를 끄고 `npm run reset`.

확인 3종: `flutter analyze` · `flutter test` · `flutter build web` (Flutter 3.47.4 기준. 더 새 버전에서는 analyze가 `material.dart` 이동 안내(info)를 보여 줄 수 있지만 테스트와 빌드는 통과한다)

## 7. 참고 자료와 AI 사용 기록

- Flutter https://docs.flutter.dev · provider https://pub.dev/packages/provider · http https://pub.dev/packages/http · json-server 0.17.4 https://github.com/typicode/json-server/tree/v0.17.4 · Open-Meteo https://open-meteo.com/en/docs
- 수업 시작 저장소 https://github.com/hongsw/gai3008-final-starter (README 목차, AGENTS.md 규칙, 진행 기록 형식 참고)
- 참조 앱: Beli ([현행 분석](docs/현행분석.md))

**AI 사용:** 정의서를 바탕으로 한 v2 코드 · 테스트 · 문서와 발표 자료 · 대본의 초안은 Claude가 작성했다. 나는 정의서와 방향을 정하고, 내 노트북에서 실행 · 확인 · 커밋했다.

| 도구 | 받아들임 | 고침 | 버림 |
|---|---|---|---|
| Claude | 4층 구조, 점수 규칙, 화면 5개, 테스트, 문서 초안 | 색: 4가지를 비교해 그린으로 | 처음 제안된 주황 팔레트 |

항목별 판단: [prompt-log.md](docs/prompt-log.md) · 커밋별 기록: [progress.md](docs/progress.md) · 규칙: [AGENTS.md](AGENTS.md) · 확장과 뺀 것: [menu.md](docs/menu.md) · 계획: [goal.md](docs/goal.md) · 스토어 페이지: [store.md](docs/store.md)

`docs/`의 디자인가이드 · 셀프논증 · 앱요약 · 원칙카드 · 자가평가는 중간고사 때 쓴 문서라 지금 앱과 다르다.
