import 'package:flutter/material.dart';

import 'states.dart';

/// 다크패턴 예시 1개 — 유형: 잘못된 계층 구조 (False Hierarchy). 가이드 단계 8.
///
/// 나쁜 예: "제휴 맛집" 버튼만 크고 밝은 주황색, 원래 고르던 식당은 작고 흐린 글씨.
///          사용자는 눈에 띄는 버튼을 누르게 되고, 취향 점수가 아닌 광고 식당에 투표한다.
/// 정직한 예: 모든 선택지를 같은 크기 · 같은 색으로, 광고 표시 없이 취향 점수 순서대로.
///
/// 학습용: 기본 꺼짐, 버튼을 눌러도 투표 · 저장 · 전송되지 않는다.
// Stateless: 이 카드는 바뀌는 값이 없다. 켜고 끄기는 SettingsViewModel이 한다.
class DarkPatternDemo extends StatelessWidget {
  final String restaurantName;
  const DarkPatternDemo({super.key, required this.restaurantName});

  void _demoOnly(BuildContext context) =>
      showInfo(context, '학습용 예시라서 투표되지 않아요');

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final scheme = Theme.of(context).colorScheme;

    Widget panel({required String title, required Color color, required Widget body}) =>
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            border: Border.all(color: color, width: 2),
            borderRadius: BorderRadius.circular(14),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(title,
                  style: text.labelLarge
                      ?.copyWith(color: color, fontWeight: FontWeight.w800)),
              const SizedBox(height: 10),
              body,
            ],
          ),
        );

    return Column(
      key: const Key('darkPatternDemo'),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text('다크패턴 예시', style: text.titleMedium),
        Text('유형: 잘못된 계층 구조 · 학습용이라 눌러도 투표되지 않아요',
            style: text.bodySmall),
        const SizedBox(height: 12),
        // ❌ 나쁜 예
        panel(
          title: '❌ 다크패턴 예시',
          color: scheme.error,
          body: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              FilledButton(
                style: FilledButton.styleFrom(
                  backgroundColor: const Color(0xFFFF6D00),
                  minimumSize: const Size.fromHeight(72),
                  textStyle: const TextStyle(
                      fontSize: 18, fontWeight: FontWeight.w800),
                ),
                onPressed: () => _demoOnly(context),
                child: const Text('🔥 제휴 맛집 "버거 킹덤" 지금 투표!'),
              ),
              TextButton(
                onPressed: () => _demoOnly(context),
                child: Text('$restaurantName에 투표',
                    style: TextStyle(
                        fontSize: 11, color: scheme.outline)),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        // ✅ 정직한 버전
        panel(
          title: '✅ 정직한 버전',
          color: scheme.primary,
          body: Row(
            children: [
              Expanded(
                child: FilledButton(
                  onPressed: () => _demoOnly(context),
                  child: const Text('여기에 투표'),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: FilledButton(
                  onPressed: () => _demoOnly(context),
                  child: const Text('다른 후보 보기'),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 10),
        Text(
          '무엇이 속이나: 광고 식당 버튼만 크고 밝게, 내가 고르던 식당은 작고 흐리게 만들어 '
          '눈에 띄는 쪽을 누르게 한다. 그러면 친구들의 취향 점수가 아니라 광고가 결과를 정한다. '
          '정직한 버전은 모든 선택지를 같은 크기 · 같은 색으로 두고, 광고 식당을 넣지 않는다.',
          style: text.bodySmall,
        ),
      ],
    );
  }
}
