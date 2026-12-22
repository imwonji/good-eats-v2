# AGENTS.md — AI 도구가 이 저장소에서 지킬 규칙

이 저장소는 나원호의 개인 기말 프로젝트다. AI 도구(Claude 등)는 코드를 제안할 수 있지만,
**커밋은 항상 나원호가 직접 하고, 쓴 것·고친 것·버린 것을 `docs/prompt-log.md`에 남긴다.**

## 프로젝트 한 줄
친구 3~4명의 취향(음식 종류·예산·거리)을 합쳐 신촌 식당 후보를 점수순으로 보여 주고, 투표로 한 곳을 정하는 Flutter 앱.

## 반드시 지킬 것
- **Firebase 금지.** 서버는 `mock_server/`의 json-server만 쓴다.
- **층을 섞지 않는다.**
  - `lib/ui/` 화면: 보여 주고 입력만 받는다. `http`를 import하지 않는다. 점수 계산을 하지 않는다.
  - `lib/viewmodel/`: 상태의 유일한 주인(SSOT). 화면 위젯을 import하지 않는다.
  - `lib/data/`: 서버 주소와 JSON 변환만 안다. Provider·화면을 모른다.
  - `lib/model/`: 데이터 모양과 입력 검증 규칙(`validators.dart`)만.
- **상태 공유는 Provider(`GroupViewModel`) 하나로.** 화면끼리 생성자로 데이터를 넘기지 않는다 (예외: 식당 id).
- **서버 저장이 성공한 뒤에만 상태를 바꾼다.** 실패하면 SnackBar로 알리고 상태는 그대로.
- **FutureBuilder의 future는 build 안에서 새로 만들지 않는다.** ViewModel이나 State에 보관한다.
- **입력 검증 규칙은 `lib/model/validators.dart` 한 곳**에만 두고, 바꾸면 `test/validators_test.dart`도 바꾼다.
- **다크패턴 금지:** 순위는 `scoring.dart`의 취향 점수로만. 특정 식당을 크게·위에 고정하지 않는다. 모든 카드·투표 버튼은 같은 크기·같은 색.
- **애니메이션은 Reduce Motion을 따른다** (`lib/widgets/motion.dart`).
- 외부 API는 키가 필요 없는 것만 (Open-Meteo). 실패해도 앱은 정상 동작해야 한다.

## 바꾸기 전에 / 바꾼 뒤에
```bash
flutter analyze     # error · warning 0개
flutter test        # 모두 통과
```
- 화면이나 데이터 흐름을 바꾸면 `docs/architecture.md`, `docs/data-flow.md`도 같이 고친다.
- db.json 구조를 바꾸면 `lib/model/`의 fromJson과 README의 표를 같이 고친다.

## 하지 말 것
- 사용자의 위치·연락처를 받는 기능 추가
- 테스트를 지워서 통과시키기
- `v2.0` 태그를 빌드가 깨진 커밋에 붙이기
