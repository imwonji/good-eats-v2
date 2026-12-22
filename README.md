# Good Eats v2 — 친구들 취향을 합쳐 3분 안에 밥집 한 곳

> 단톡방에서 "어디 갈래?" → "아무거나" → "그건 별로"가 반복되는 30분을,
> 모두의 취향을 합친 후보 목록과 투표로 3분 안에 끝낸다.

응용모바일프로그래밍(GAI3008-01) 기말 프로젝트 · 나원호 (2025106235) · 개인 프로젝트
중간고사 UI 프로토타입(GET만, 상태관리 없음)을 **json-server와 실제로 데이터를 주고받고, Provider로 상태를 공유하는 앱**으로 키웠다.

## 화면 5개 흐름

그룹 만들기 → 취향 입력 → 추천 후보 목록 → 식당 상세·투표 → 결과

| # | 화면 | 파일 | 서버 | 핵심 기술 |
|---|---|---|---|---|
| ① | 그룹 만들기 | `lib/ui/group_create_page.dart` | `POST /groups` | Form 검증 (이름 1~10자, 멤버 2~6명, 중복 금지) |
| ② | 취향 입력 | `lib/ui/preference_page.dart` + `lib/widgets/preference_form.dart` | `PATCH /groups/:id` | Form 검증 (음식 1개 이상, 예산 5,000~50,000원, 거리 0.1~3km) |
| ③ | 추천 후보 목록 | `lib/ui/candidate_list_page.dart` | `GET /restaurants` + Open-Meteo | FutureBuilder 4상태, 취향 점수 순위, AnimatedList, 비 오면 가까운 곳 먼저 |
| ④ | 식당 상세·투표 | `lib/ui/restaurant_detail_page.dart` | `POST /votes`, 재투표 `PATCH /votes/:id` | Hero 전환, 누구의 어떤 취향과 맞는지 |
| ⑤ | 결과 | `lib/ui/result_page.dart` | `GET /reasons`, 다시 투표 `DELETE /votes/:id` | 3D 뒤집기 카드, AI 한 줄 이유 FutureBuilder 4상태 |

**데모 핵심 장면:** 화면③에서 "취향 수정"으로 예산을 낮추면, 조건 밖 식당이 목록에서 빠지고 순위가 바로 바뀐다 → 투표 → 화면⑤ 결과 카드를 뒤집는다.

스크린샷: `docs/screenshots/v2/`

## 구조 (자세히: `docs/architecture.md`, `docs/data-flow.md`)

```
lib/
  main.dart                     ChangeNotifierProvider(GroupViewModel)
  theme.dart                    색·모양 한 곳 (프레시 그린 0F9D58)
  ui/          화면①~⑤          보여 주고 입력만 받음
  viewmodel/   group_view_model  상태 한 곳(SSOT): 그룹·취향·투표·순위·결과
               scoring.dart      취향 점수 계산 (순수 함수, 테스트 대상)
  data/        *_repository      json-server·날씨 주소와 JSON 변환
               api_client.dart   HTTP + 시간 초과·오류 문장
  model/       Restaurant, Group/Member/Preference, Vote, Validators
  widgets/     states(로딩·오류·빈), animated_rank_list, flip_card, restaurant_avatar(Hero), motion(Reduce Motion)
mock_server/   db.json (restaurants, groups, votes, reasons)
test/          ViewModel 테스트 + 입력 검증 테스트 + 화면① 위젯 테스트
```

## 실행 방법

### 1) json-server (터미널 1)
```bash
cd mock_server
npm i
npm start            # http://localhost:3000/restaurants 가 열리면 OK
npm run reset        # (서버를 끈 상태에서) 데모 전에 groups / votes 비우기
```

### 2) Flutter 앱 (터미널 2)
```bash
flutter pub get
flutter run -d chrome          # 같은 PC에서 확인
flutter test                   # 테스트 11개
```

### 3) 실기기 — 아이폰 + Windows 노트북 (Mac 없이)
iOS 앱 설치는 Mac(Xcode)이 필요해서, **Flutter Web을 노트북에서 띄우고 아이폰 Safari로 접속**한다.
노트북과 아이폰을 **같은 와이파이**에 연결하고, `ipconfig`로 노트북 IPv4 주소(예: `192.168.0.12`)를 확인한다.
```bash
# 터미널 1
cd mock_server && npm start            # --host 0.0.0.0 으로 이미 설정됨
# 터미널 2
flutter run -d web-server --web-hostname 0.0.0.0 --web-port 8080 --dart-define=API_BASE=http://192.168.0.12:3000
```
아이폰 Safari에서 `http://192.168.0.12:8080` 접속 → 공유 → "홈 화면에 추가"하면 앱처럼 전체 화면으로 열린다.
Windows 방화벽이 물으면 **개인 네트워크 허용**. 안 열리면 방화벽에서 포트 3000, 8080 인바운드 허용.

안드로이드 폰이라면: `flutter run --dart-define=API_BASE=http://192.168.0.12:3000` (cleartext 허용은 이미 설정됨).

### 데모용 옵션
- 비가 안 오는 날 "비 와서 가까운 곳 먼저"를 보여 주려면: `--dart-define=FORCE_RAIN=true`
- 오류 상태: json-server를 끄고(Ctrl+C) 화면③ 진입 → "다시 시도"
- 빈 상태: 화면③ "취향 수정"에서 모두의 예산을 5,000원으로 → "조건에 맞는 식당 없음"
- Reduce Motion: 아이폰 설정 → 손쉬운 사용 → 동작 → 동작 줄이기 (Hero·AnimatedList·3D 뒤집기 즉시 표시)

## 문서 (`docs/`)
| 파일 | 내용 |
|---|---|
| `goal.md` | 기말 정의서: 문제·목적·성공 기준·화면·기술 계획·확장 |
| `architecture.md` | 시스템 아키텍처 그림 (그리기 → 이해 → 코드와 확인) |
| `data-flow.md` | 데이터 흐름 뷰 (취향 한 건을 Form에서 db.json까지, 다시 화면⑤까지) |
| `verification.md` | 검증: 테스트, 브라우저 끝-끝 실행, 실기기, 사용자 리뷰 |
| `dark-patterns.md` | 다크패턴 점검 6가지 |
| `store.md` | 가상 스토어 페이지 + 약관 요약 |
| `progress.md` | 진행 기록: 단계마다 무엇을 · 어떻게 확인 · 커밋 |
| `prompt-log.md` | AI 사용 기록 (중간고사 + 기말): 수용 · 수정 · 폐기 |
| 중간고사 문서 | `앱요약.md` `사용자저니.md` `현행분석.md` `디자인가이드.md` `원칙카드.md` `셀프논증.md` `자가평가.md` |

## 쓰지 않은 것
Firebase(과제 규칙), 지도 API(키·비용 → 거리는 db.json에 미리 넣음), 로그인, 실시간 AI 호출(사전 생성 답을 db.json에 넣음).
