# AGENTS.md — AI 코딩 도구가 이 저장소에서 지킬 규칙

이 저장소는 GAI3008 기말 개인 프로젝트 **Good Eats v2**다. AI 도구(Claude 등)는 코드를 제안할 수 있지만,
커밋은 저장소 주인이 직접 하고, 받아들임 · 고침 · 버림을 기록한다. 사람(저장소 주인)이 직접 지시하면 그 지시가 우선한다.

## 1. 만들고 확인하는 순서
1. 작게 고친다 (화면 1개, 기능 1개).
2. 아래 3개가 모두 통과하면 **그때 커밋한다.** 하나라도 실패하면 커밋하지 않고 고친다.
   ```bash
   flutter analyze      # error · warning 0
   flutter test         # 모두 통과
   flutter build web    # 성공
   ```
3. 커밋할 때마다 `docs/progress.md`에 한 줄(날짜 · 한 일 · 확인 · 다음)을 추가한다.

## 2. 커밋 메시지
- 첫 줄: 무엇을 했는지 한 줄 (예: `feat: 다크패턴 예시 1개 + 정직한 버전 비교`)
- **마지막 줄은 반드시** `AI: 도구 / 받아들임 / 고침 / 버림`
  - 예: `AI: Claude / 비교 카드 구조 받아들임 / 버튼 문구 고침 / 다크패턴 2개 제안은 버림`
  - AI를 쓰지 않았으면 `AI: 사용 안 함`
- 12/22 이전 커밋 9개에는 이 줄이 빠져 있다. 기록을 고치는 명령을 쓰지 않고 `docs/progress.md` "빠진 AI 줄"에 대신 적었다.

## 3. 하지 않는 것 (기록을 지우거나 고치는 명령 금지)
- `git push --force` / `git push -f`, `git rebase`, `git reset --hard`, `git commit --amend`
- 실수했으면 **새 커밋으로** 고친다 (`git revert` 또는 고친 커밋 추가).

## 4. 코드 규칙
- **Firebase 금지.** 서버는 `mock_server/`의 json-server만 쓴다.
- **층을 섞지 않는다.**
  - `lib/ui/` 화면: 보여 주고 입력만 받는다. `http`를 import하지 않는다. 점수 계산을 하지 않는다.
  - `lib/viewmodel/`: 상태의 주인(SSOT). 화면 위젯을 import하지 않는다.
  - `lib/data/`: 서버 주소와 JSON 변환만 안다. 서버 주소는 `lib/data/api_client.dart`의 `apiBase` 한 곳.
  - `lib/model/`: 데이터 모양과 입력 검증 규칙(`validators.dart`)만.
- 상태 공유는 Provider(`GroupViewModel`, `SettingsViewModel`). 화면은 읽기만, 바꾸기는 ViewModel 메서드로.
- 서버 저장이 성공한 뒤에만 상태를 바꾼다. 실패하면 SnackBar로 알리고 상태는 그대로.
- 로딩 · 오류 · 빈 · 데이터 4상태를 화면에 보이게 유지한다. FutureBuilder의 future는 build 안에서 새로 만들지 않는다.
- 움직임은 `lib/widgets/motion.dart`로 Reduce Motion을 존중하고, "왜 움직이나"를 주석 한 줄로 남긴다.
- 위젯 클래스 위에 Stateless / Stateful을 고른 이유를 주석 한 줄로 남긴다.
- 새 기능에는 가능하면 테스트를 추가한다 (`test/fakes.dart`의 가짜 Repository 사용).

## 5. 보안 · 개인정보 · 정직
- API 키 · 비밀번호 · 실명 · 학번 · 연락처를 코드, `mock_server/db.json`, 문서, 커밋 메시지에 넣지 않는다.
- 사용자 리뷰는 "사용자 A"처럼 적는다.
- 다크패턴 예시는 **1개만**(잘못된 계층 구조), "다크패턴 예시" 표시 + 정직한 버전 비교, 기본 꺼짐, 실제 투표 · 저장 · 전송 없음.
- 순위는 `scoring.dart`의 취향 점수로만. 광고 · 제휴 식당 데이터를 넣지 않는다.
- AI가 만든 문구 · 답변은 앱 화면에 "AI 생성 예시"로 표시한다 (화면⑤ 한 줄 이유).

## 6. AI 답과 공식 문서가 다르면
공식 문서(docs.flutter.dev, pub.dev)를 따른다.
