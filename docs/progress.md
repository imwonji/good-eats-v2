# progress.md — 커밋마다 한 줄 진행 기록

> 형식: `날짜 · 한 일(커밋) · 확인(analyze / test / build) · 다음`
> 12/22부터 가이드 규칙대로 커밋마다 이 표에 한 줄을 더한다.

| 날짜 | 한 일 (커밋) | 확인 | 다음 |
|---|---|---|---|
| 10/29 | `85ddfbb` 중간고사 제출 (UI 프로토타입, GET만) | 1분 데모 영상 | 기말 계획 |
| 12/3 | 기말 정의서 제출 (저장소 커밋 없음) | — | 구현 |
| 12/20 | (커밋 없음) Claude와 정의서 기준 v2 초안 작성 · 검증 (클라우드 작업 공간) | analyze ✓ · test 11 ✓ · build web ✓ · 브라우저 ①→⑤ ✓ | 내 노트북으로 옮기기 |
| 12/20 | `dbf0061` db.json · 모델 · 입력 검증 · Repository | 이 커밋 전엔 확인 안 돌림 (실수) → 다음 커밋들 뒤에 analyze ✓ | 플랫폼 폴더 |
| 12/20 | `d11f49c` Provider 의존성 · 내 Flutter 3.47.4로 플랫폼 폴더 생성 | — | analyze |
| 12/20 | `be30881` analysis_options (flutter create가 바꾼 것) | analyze ✓ No issues · json-server 4개 경로 ✓ | push |
| 12/20 | `2ebe4ec` package-lock + 첫 push | push ✓ | ViewModel |
| 12/22 | `b2d5a87` GroupViewModel · scoring | analyze ✓ · ⚠ 미리 해 둔 `git rm`이 섞여 이 커밋 하나만으로는 빌드 안 됨 | 화면 |
| 12/22 | `494f92d` 화면①~⑤ + 그린 테마 | analyze ✓ · **내 노트북 Chrome에서 ①→⑤ 끝까지 동작** | 테스트 |
| 12/22 | `ae9a683` 테스트 | test 11 ✓ (Windows) | 문서 |
| 12/22 | `69a2d81` 문서 + push | push ✓ | 진행 기록 |
| 12/22 | `1cedd16` 진행 기록 갱신 + push | push ✓ | 교수님 시작 저장소와 비교 |
| 12/22 | `a36fd50` 가이드 규칙 반영: goal 실명·학번 삭제, AGENTS, menu, progress 형식, 빠진 AI 줄 기록 | analyze ✓ · test 11 ✓ · ⚠ build web은 안 돌리고 커밋함 (처음엔 ✓로 잘못 적어서 고침) | 다크패턴 예시 |
| 12/22 | `dce0e81` 다크패턴 예시 1개 + 정직한 버전, AI 생성 예시 표시, 주석 | analyze ✓ · test 12 ✓ · build web ✓ (처음엔 mock_server 폴더에서 돌려서 다시 함) · push ✓ | 폰 설정 · README |
| 12/22 | `07c155e` 안드로이드 http 허용, 앱 이름 Good Eats, 테스트 예시 이름 변경 | analyze ✓ · test 12 ✓ · build web ✓ (12/22 21:49쯤, 다음 커밋까지 넣고 확인) | README |
| 12/22 | `440c270` README 7개 목차, 4상태 캡처, 스토어 · 검증 표 | 문서만 바뀜 · push ✓ | 폰 · 리뷰 |
| 12/22 | `6a03c85` 저니 최저점 수정, 실기기 설치를 못 한 이유 | 문서만 바뀜 · push ✓ | 에뮬레이터 |
| 12/22 | (커밋 없음) Android Studio 설치, 에뮬레이터에 앱 설치 | 첫 Gradle 빌드 실패(NDK 없음) → 직접 설치 후 성공 · ①→⑤ 동작 | 친구 리뷰 |
| 12/23 | `c0e01ac` 카드를 뒤집기 전에는 이유와 득표를 숨김 (사용자 B) | test 14 ✓ (Claude 작업 공간) · push ✓ | 차례 |
| 12/23 | `01fe078` 무작위 투표 순서, 다음 차례 자동 선택 (사용자 A) | test 17 ✓ (Claude 작업 공간) · 내 에뮬레이터에서 동작 ✓ · push ✓ | 문서 |
| 12/23 | `3bfad54` 사용자 리뷰 2명, 에뮬레이터 확인, 새 화면 캡처 | analyze ✓ · test 17 ✓ · build web ✓ (내 노트북) · push ✓ | AI 기록 · 영상 |
| 12/23 | `2866f97` AI 사용 기록 판단, 동작 줄이기 확인, 녹화 기록 | 문서만 바뀜 · push ✓ | 발표 영상 |
| 12/23 | `c111903` 발표 영상 · 30초 데모 링크, 제출 기록 | analyze ✓ · test 17 ✓ · build web ✓ (내 노트북) · push ✓ | 마지막 점검 |
| 12/23 | AI 한 줄 이유를 가이드대로 5초 로딩 뒤에 표시 | 커밋 전에 analyze · test · build web 실행 | 문서 |
| 12/23 | `.env`를 .gitignore에 추가, 중간고사 문서에 표시, 문서 정리 | 위와 같이 확인 | 태그 v2.0 · 제출 |

## 빠진 AI 줄 (12/22 이전 커밋)

12/22에 교수님 시작 저장소(`gai3008-final-starter`)를 보고 **커밋 마지막 줄 `AI: 도구 / 받아들임 / 고침 / 버림` 규칙**을 알았다.
그 전 커밋 9개에는 이 줄이 없다. 규칙상 `--amend` · `rebase` · `--force`로 고치지 않고 여기에 적는다. 이후 커밋은 모두 마지막 줄에 넣는다.

| 커밋 | AI 줄 |
|---|---|
| `dbf0061` | AI: Claude / db.json · 모델 · 입력 검증 · Repository 초안 받아들임 / — / — |
| `d11f49c` | AI: Claude / pubspec(Provider 추가) · 명령어 받아들임 / — / — |
| `be30881` | AI: 사용 안 함 (flutter create가 바꾼 파일) |
| `2ebe4ec` | AI: 사용 안 함 (npm i가 바꾼 파일) |
| `b2d5a87` | AI: Claude / ViewModel · 점수 규칙 받아들임 / — / — |
| `494f92d` | AI: Claude / 화면 5개 받아들임 / 탁한 주황 팔레트를 그린으로 고침 (4가지 비교 후 내가 고름) / 주황 팔레트 버림 |
| `ae9a683` | AI: Claude / 테스트 받아들임 / — / — |
| `69a2d81` | AI: Claude / 문서 초안 받아들임 / — / — |
| `1cedd16` | AI: Claude / 진행 기록 초안 받아들임 / — / — |

("—" 칸은 내가 코드를 다시 읽고 고친 것 · 버린 것이 있으면 채운다. `docs/prompt-log.md` 판단 칸과 같게.)

---

## 부록: 단계별 상세 기록

### 0. 기획

| 날짜 | 단계 | 확인 방법 · 결과 | AI | 커밋 |
|---|---|---|---|---|
| 10/29 | 중간고사 제출: UI 프로토타입 (GET만, 상태관리 없음) | 1분 데모 영상 | #1–4 | `85ddfbb` |
| 12/3 | 기말 정의서(goal.md) 확정·제출 | 제출 완료 | | |

### 1. 구현 (12/20)

| 날짜 | 단계 | 확인 방법 · 결과 | AI | 커밋 |
|---|---|---|---|---|
| 12/20 | v2 구조 결정: ui / viewmodel / data / model 4층, Provider 하나 | 정의서 6장 그림과 비교 | #5 | |
| 12/20 | db.json 새로 작성 (restaurants 12, reasons 12, groups·votes 빈 배열), `npm run reset` 추가 | `curl` 로 POST /groups, PATCH /groups/1, GET /reasons?restaurantId=3 응답 확인 | #6 | |
| 12/20 | 모델 · Validators · ApiClient · Repository 3개 | (클라우드에서) `flutter analyze` error 0 | #6 | |
| 12/20 23:20 | **내 노트북**: clone, 3.47.4에서 `flutter create`로 플랫폼 폴더 생성, 데이터 층 파일 넣기 | git 이메일 미설정으로 첫 커밋 실패 → `git config user.email` 후 성공. 커밋 순서가 계획과 반대(데이터 → 의존성)지만 데이터 층이 Provider를 안 써서 둘 다 빌드됨 | #6 | `dbf0061`, `d11f49c` |
| 12/20 23:25 | 내 노트북 확인: `flutter analyze`, analysis_options 커밋, json-server 실행 | Flutter 3.47.4에서 "No issues found!", `npm start` → /restaurants /groups /votes /reasons 4개 열림 | | `be30881` |
| 12/20 23:30 | package-lock 커밋, GitHub에 push | `85ddfbb..2ebe4ec main -> main`, `origin/main` = `2ebe4ec` | | `2ebe4ec` |
| 12/20 | 취향 점수 `scoring.dart` + GroupViewModel | ViewModel 테스트 4개 통과 | #7, #8 | |
| 12/20 | 설계 변경: 재투표는 PATCH, 다시 투표는 DELETE (정의서는 POST만) | 같은 멤버가 두 번 투표하면 표가 2개 되는 문제 발견 → 테스트 2에서 표 수 유지 확인 | #8 | |
| 12/20 | 화면①~⑤, 중간고사 화면 삭제 | 브라우저(아이폰 크기 390×844)에서 ①→⑤ 끝까지, db.json에 그룹 1·취향 3·투표 3 저장 확인 | #9, #10 | |
| 12/20 | 버그: 화면① 테스트에서 버튼을 못 찾음 | 원인: 테스트 화면이 짧아 ListView가 버튼을 안 그림 → 테스트 화면 크기 키움 | #11 | |
| 12/20 | 가격 표시 통일 (11000원 → 11,000원) | 스크린샷 확인 | | |
| 12/20 | 취향 수정 → 순위 변경 장면 확인 | 3명 예산 12,000 → 8,000원: 8,000원 넘는 식당 빠지고 3곳 남음 (`screenshots/v2/10`, `12`) | | |
| 12/20 | 테스트 11개, 문서(README · AGENTS · architecture · data-flow · verification · dark-patterns · store) | 깨끗한 복사본에서 pub get → analyze → test → build web 성공 | #11, #12 | |
| 12/20 | 팔레트 변경: 4가지 비교 후 **그린 선택**, 카드 디자인 정리, 결과 카드 글자 대비 수정 | 실제 앱 스크린샷 4종 비교, 테스트 11개 통과 | #14 | |

### 1-2. 내 노트북에서 화면·테스트·문서 (12/22)

| 날짜 | 단계 | 확인 방법 · 결과 | AI | 커밋 |
|---|---|---|---|---|
| 12/22 21:00 | 중간고사 화면 삭제, ViewModel 커밋 | `flutter analyze` "No issues found!". 실수: 미리 해 둔 `git rm`이 이 커밋에 같이 들어가서 이 커밋 하나만으로는 빌드가 안 됨 (옛 main.dart가 지운 화면을 가리킴) → 바로 다음 커밋에서 해결 | #7, #8 | `b2d5a87` |
| 12/22 21:00 | 화면①~⑤ + 그린 테마 | 다음 커밋부터 다시 빌드됨 | #9, #10, #14 | `494f92d` |
| 12/22 21:05 | **처음으로 내 노트북 Chrome에서 실행** (`flutter run -d chrome` + json-server) | 그룹 만들기 → 취향 → 후보 → 취향 수정 → 투표 → 카드 뒤집기까지 ①→⑤ 끝까지 동작 확인 | | |
| 12/22 21:06 | 테스트 | `flutter test` 11개 모두 통과 (Flutter 3.47.4, Windows) | #11 | `ae9a683` |
| 12/22 21:06 | 문서 (README · AGENTS · architecture · data-flow · verification · dark-patterns · store · progress · prompt-log) + push | `2ebe4ec..69a2d81 main -> main` | #12 | `69a2d81` |

### 2. 확인 · 리뷰

| 날짜 | 단계 | 확인 방법 · 결과 | AI | 커밋 |
|---|---|---|---|---|
| 12/22 | Android Studio · 에뮬레이터 설치 | `flutter devices`에 `emulator-5554` (Android 17) | | |
| 12/22 | Gradle 빌드 오류 | NDK 28.2.13676358 자동 설치 실패 → SDK Manager에서 직접 설치 → 137초 만에 빌드 | #18 | |
| 12/22 23:34 | 에뮬레이터에서 ①→⑤ | 서버 기록에 POST · PATCH 모두 성공 | | |
| 12/22~23 | 친구 리뷰 2명 | 2분, 1분 30초. 둘 다 다음에도 쓰겠다 | | |
| 12/23 | 리뷰 반영 2건 | 결과 미리 보임 → 숨김 / 투표자 고르기 → 무작위 차례 | #19, #20 | `c0e01ac`, `01fe078` |
| 12/23 00:25 | 오류 상태 (서버 끔 → 켬) | 안내 문구가 나오고, 서버를 켜면 그대로 이어서 됨 | | |
| 12/23 09:11 | 동작 줄이기 켜고 확인 | 결과가 움직임 없이 바로 보임, 다시 끄면 카드가 뒤집힘 | | |
| 12/23 | 데모 영상 녹화 | 에뮬레이터 화면 3개: 입력 오류, 전체 흐름, 예산 수정 | | |

### 3. 제출

| 날짜 | 단계 | 확인 방법 · 결과 | 커밋 |
|---|---|---|---|
| 12/23 | 발표 자료 완성 | 12장 (9장은 데모 영상) | |
| 12/23 | 발표 영상 녹화 · YouTube에 올림 | 내 목소리로 녹화한 7분 29초를 5분 48초로 줄임: https://youtu.be/KFyO9Ja21ow | |
| 12/23 | 30초 데모 영상 | 안드로이드 에뮬레이터: https://youtu.be/hRyGHJ4gpaw | |
| 12/23 | 태그 v2.0 | 처음에는 `c111903`에 붙였고, 마지막 점검에서 고친 뒤 마지막 커밋으로 옮김 | |
| 12/23 | LearnUs에 낼 것 | 저장소 URL · 영상 링크 · 자료 · 포트폴리오 | |

### 배운 것 · 막힌 것 (한 줄씩, 발표 "검증" 파트에 그대로 씀)
- FutureBuilder의 future를 build 안에서 만들면 화면이 다시 그려질 때마다 요청이 또 나감 → ViewModel에 보관
- 정의서의 그림(POST만)과 실제 코드가 달라짐 → 그림을 고치고 이유를 architecture.md에 남김
- iOS 앱 설치는 Mac이 필요 → 안드로이드 에뮬레이터로 확인
- 빌드 오류는 맨 아래보다 `What went wrong` 부분을 먼저 읽는다 → NDK 버전이 거기에 적혀 있었다
