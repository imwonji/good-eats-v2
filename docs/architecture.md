# ⑥ 시스템 아키텍처 — 그리기 → 이해 → 코드와 확인

## 1. 그리기

```mermaid
flowchart TD
  subgraph UI["화면 (lib/ui) — 보여 주고 입력만"]
    S1[① 그룹 만들기]
    S2[② 취향 입력]
    S3[③ 후보 목록]
    S4[④ 상세·투표]
    S5[⑤ 결과]
  end
  VM["GroupViewModel (ChangeNotifier, Provider)<br/>그룹·취향·식당·날씨·투표 = SSOT<br/>scoring.dart: 취향 점수 순위"]
  subgraph DATA["Repository (lib/data)"]
    GR[GroupRepository]
    RR[RestaurantRepository]
    WR[WeatherRepository]
    AC[ApiClient<br/>시간 초과·오류 문장]
  end
  JS[(json-server<br/>/groups /votes<br/>/restaurants /reasons)]
  OM[(Open-Meteo<br/>날씨 코드)]

  SV[SettingsViewModel<br/>다크패턴 예시 켜기/끄기]

  S1 & S2 & S3 & S4 & S5 -- "context.watch / read" --> VM
  S1 & S3 & S4 --> SV
  VM --> GR & RR & WR
  GR & RR --> AC --> JS
  WR --> OM
```

## 2. 이해 — 층마다 한 줄

| 층 | 아는 것 | 모르는 것 |
|---|---|---|
| 화면 | 무엇을 보여 줄지, 어떤 입력을 받을지 | 점수 계산법, 데이터가 어디에 저장되는지 |
| GroupViewModel | 멤버·취향·투표·순위·결과의 진실(SSOT) | 데이터가 json-server에서 오는지, 화면 모양 |
| Repository | json-server·날씨 주소, JSON ↔ 모델 변환 | 어느 화면이 쓰는지 |
| json-server / Open-Meteo | 데이터만 | 앱을 모름 |

왜 이렇게 나눴나: 화면 5개가 같은 그룹·투표를 봐야 해서 상태를 한 곳(ViewModel)에 모았다.
점수 계산은 `scoring.dart`의 순수 함수로 빼서 서버·화면 없이 테스트할 수 있게 했다.
Repository를 따로 둔 덕분에 테스트에서 가짜 Repository(`test/fakes.dart`)로 바꿔 끼울 수 있다.

## 3. 코드와 확인

| 그림 | 코드 |
|---|---|
| 화면①~⑤ | `lib/ui/group_create_page.dart`, `preference_page.dart`, `candidate_list_page.dart`, `restaurant_detail_page.dart`, `result_page.dart` |
| GroupViewModel | `lib/viewmodel/group_view_model.dart` (+ `scoring.dart`) |
| Repository | `lib/data/group_repository.dart`, `restaurant_repository.dart`, `weather_repository.dart`, `api_client.dart` |
| 모델 | `lib/model/restaurant.dart`, `group.dart`, `vote.dart`, `validators.dart` |
| SettingsViewModel | `lib/viewmodel/settings_view_model.dart` (학습용 스위치, 서버와 상관없음) |
| Provider 연결 | `lib/main.dart` — `MultiProvider`로 ViewModel 2개 |

**확인한 방법**
1. `grep -r "package:http" lib/ui` → 결과 없음 (화면은 서버를 직접 부르지 않음).
2. `grep -r "ui/" lib/viewmodel lib/data` → 결과 없음 (아래층이 위층을 모름).
3. 테스트에서 Repository를 가짜로 바꿔도 ViewModel이 그대로 동작 (`test/group_view_model_test.dart`).

**그림과 코드가 달랐던 점 (정의서 → 실제)**
- 정의서에는 투표가 `POST /votes`뿐이었지만, 같은 멤버가 마음을 바꾸면 표가 두 개 생기는 문제가 있어 **재투표는 `PATCH /votes/:id`**, "다시 투표"는 **`DELETE /votes/:id`**를 추가했다.
- 화면④가 "다음에 누가 투표하나"를 스스로 정하던 것을, 리뷰를 받고 **`GroupViewModel.nextVoter`**로 옮겼다. 화면③과 ④가 같은 차례를 본다.
- 점수 계산을 ViewModel 안에 두려다가, 테스트하기 쉽게 **`scoring.dart` 순수 함수로 분리**했다.
- 날씨 실패를 Repository 안에서 `false`로 바꿔, ViewModel은 날씨 오류를 신경 쓰지 않게 했다.
