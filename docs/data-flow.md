# ⑦ 데이터 흐름 뷰

## 따라가 보기: 지민의 취향 한 건이 결과가 되기까지

```mermaid
sequenceDiagram
  actor U as 지민
  participant F as 화면② PreferenceForm
  participant VM as GroupViewModel
  participant R as GroupRepository
  participant S as json-server (db.json)
  participant L as 화면③ 후보 목록
  participant P as 화면⑤ 결과

  U->>F: 일식 선택, 예산 12000, 거리 1
  F->>F: Validators (음식 ≥1, 5,000~50,000원, 0.1~3km)
  F->>VM: savePreference("지민", Preference)
  VM->>R: updateMembers(group)
  R->>S: PATCH /groups/1 {members:[...]}
  S-->>R: 200 + 저장된 그룹
  R-->>VM: Group
  VM->>VM: _group 교체 → notifyListeners()
  VM-->>L: ranked 다시 계산 (scoring.dart)
  L->>L: AnimatedList: 조건 밖 식당 빠짐, 순위 변경
  U->>L: 멘야 신촌 탭 → 화면④ 투표
  L->>VM: vote("지민", 3) → POST /votes
  VM-->>P: winner = 최다 득표 (동점이면 점수)
  P->>S: GET /reasons?restaurantId=3 (AI 한 줄)
```

## 표

| 데이터 | 어디서 | 어떻게 정리 | 어느 화면 | 화면에서 가공 | 다음으로 |
|---|---|---|---|---|---|
| 그룹·멤버 이름 | 화면① Form | `Validators.name / memberName` → `GroupViewModel.createGroup()` → `POST /groups` | 화면②~⑤ | 멤버 칩, "n/m명 입력" | 화면② 멤버 선택 |
| 멤버 취향 | 화면② Form (음식 종류·예산·거리) | Form 검증 → `Preference` → `savePreference()` → `PATCH /groups/:id` | 화면③ 후보 목록 | `rankRestaurants()`: 멤버마다 음식 +3, 예산 +1, 거리 +1. 누구의 예산·거리에도 안 맞으면 뺌 | 화면④ "누구의 어떤 취향과 맞는지" → 화면⑤ 백업 후보 |
| 식당 목록 | `GET /restaurants` | `Restaurant.fromJson` → `List<Restaurant>` (ViewModel 보관) | 화면③④ | 점수순 정렬, 조건 밖 숨김 | 탭 → 화면④ (id + Hero) |
| 날씨 | Open-Meteo `current=weather_code` | 61~65, 80~82면 비 → `bool raining`, 실패면 false | 화면③ | 0.5km 이내 +2점, "비 와서 가까운 곳 먼저" 배너 | 순위에 반영 |
| 투표 | 화면④ 투표 버튼 (차례는 `nextVoter`: 섞은 순서에서 아직 안 한 첫 사람) | `vote()` → 첫 표 `POST /votes`, 재투표 `PATCH /votes/:id` | 화면③ 🗳 수, 화면④ 득표, 화면⑤ | 최다 득표, 동점이면 취향 점수 높은 곳 | 화면⑤ 결과 카드 |
| AI 한 줄 이유 | `GET /reasons?restaurantId=` (사전 생성) | `String?` → FutureBuilder 4상태 | 화면⑤ | 없으면 빈 상태, 실패해도 결과는 그대로 | — |

## 진실은 어디에 있나 (SSOT)
- 앱 안: `GroupViewModel` 하나. 화면은 복사본을 가지지 않고 매번 `context.watch`로 읽는다.
- 앱 밖: `db.json`. ViewModel은 서버 저장이 성공한 뒤에만 자기 상태를 바꾼다 → 두 진실이 어긋나지 않는다.
