# 검증

## 1. 자동 테스트 — `flutter test` (11개 모두 통과)

| 파일 | 무엇을 확인하나 |
|---|---|
| `test/group_view_model_test.dart` | **ViewModel 테스트 1:** 취향 저장 → PATCH 호출, 알림, 순위 변경, 조건 밖 식당 제외 |
| | **ViewModel 테스트 2:** 최다 득표 결과, 동점이면 취향 점수, 재투표는 PATCH(표 수 그대로), 다시 투표는 DELETE |
| | 비 오는 날 0.5km 이내 +2점 |
| | 서버 오류 → 후보 Future가 오류로 끝남 (FutureBuilder 오류 상태) |
| `test/validators_test.dart` | 이름 1~10자·공백·중복, 음식 ≥1, 예산·거리 경계값 (4999/5000/50000/50001, 0.05/0.1/3/3.1) |
| `test/group_create_page_test.dart` | 화면① 위젯: 빈 제출·중복 멤버는 서버 호출 없이 막히고, 고치면 `POST /groups` 후 화면② |

`flutter analyze`: error·warning 0개 (info만: 최신 Flutter의 `material.dart` 이동 안내).

## 2. 끝-끝 실행 — Flutter Web + json-server + 브라우저 (아이폰 크기 390×844)

| 단계 | 결과 | 스크린샷 |
|---|---|---|
| 화면① 빈 제출 | 4칸 모두 오류 문구, 서버 요청 없음 | `screenshots/v2/01_create_errors.png` |
| 화면② 빈 저장 | 음식·예산·거리 오류 문구 | `02_pref_errors.png` |
| 취향 3명 저장 | db.json `groups[0].members`에 3명 취향 저장됨 (PATCH 3회) | — |
| 화면③ | 로딩 → 데이터, 비 배너, 점수·이유 표시 | `05_candidates.png` |
| 화면④ | Hero 아바타, 멤버별 ✓/✕, 투표 | `06_detail.png` |
| 투표 3명 | db.json `votes`에 3건 (POST) → 자동으로 화면⑤ | `07_result_back.png` |
| 화면⑤ 뒤집기 | 결과 카드 + AI 한 줄 이유 + 백업 후보 | `08_result_front.png` |
| 취향 수정 (예산 12,000 → 8,000원) | 8,000원 넘는 식당이 목록에서 빠지고 순위 1~3 | `10_before_edit.png` → `12_after_edit.png` |

## 3. 실기기 — (직접 채우기)
- 기기: (예: iPhone 15, iOS 18, Safari 홈 화면 앱 / Flutter Web)
- 연결: 노트북 IP `192.168.___.___`, json-server :3000, web :8080
- 확인한 것: [ ] 화면①→⑤ 끝까지 [ ] 서버 끄고 오류+다시 시도 [ ] 빈 상태 [ ] 동작 줄이기 켜고 즉시 표시
- 문제와 해결: 

## 4. 사용자 리뷰 2~3명 — (직접 채우기)
측정: 단톡방 방식(기존 최소 30분) vs Good Eats로 "그룹 만들기 → 결과"까지 걸린 시간 (목표 3분 이내)

| 사람 | 걸린 시간 | "다음에도 이걸로 정하겠다" | 한 줄 의견 | 반영 커밋 |
|---|---|---|---|---|
| A | | 예 / 아니오 | | |
| B | | | | |
| C | | | | |

반영 이유:
