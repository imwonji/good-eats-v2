import 'package:flutter/material.dart';

/// 기기 설정에서 "동작 줄이기(Reduce Motion)"가 켜져 있으면 true.
/// 켜져 있으면 Hero · AnimatedList · 3D 뒤집기를 모두 즉시 표시한다 (더 친절하게).
bool reduceMotion(BuildContext context) =>
    MediaQuery.maybeDisableAnimationsOf(context) ?? false;

Duration motionDuration(BuildContext context, Duration normal) =>
    reduceMotion(context) ? Duration.zero : normal;
