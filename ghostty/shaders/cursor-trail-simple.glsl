const float DURATION = 0.16;
const float THICKNESS = 0.38;
const float GLOW = 1.15;
const vec3 TRAIL_COLOR = vec3(0.10, 0.62, 1.00);
// 同一行内でセル高さのこの倍率(約2セル幅)以内の移動は文字入力とみなす
const float TYPING_RANGE = 1.25;

float distanceToSegment(vec2 p, vec2 a, vec2 b) {
  vec2 ab = b - a;
  float denom = max(dot(ab, ab), 1.0);
  float t = clamp(dot(p - a, ab) / denom, 0.0, 1.0);
  return length(p - (a + ab * t));
}

void mainImage(out vec4 fragColor, in vec2 fragCoord) {
  vec4 base = texture(iChannel0, fragCoord.xy / iResolution.xy);

  float age = iTime - iTimeCursorChange;
  if (age < 0.0 || age > DURATION) {
    fragColor = base;
    return;
  }

  vec2 current = vec2(
    iCurrentCursor.x + iCurrentCursor.z * 0.5,
    iCurrentCursor.y - iCurrentCursor.w * 0.5
  );

  vec2 previous = vec2(
    iPreviousCursor.x + iPreviousCursor.z * 0.5,
    iPreviousCursor.y - iPreviousCursor.w * 0.5
  );

  float cell = max(iCurrentCursor.z, iCurrentCursor.w);
  vec2 delta = current - previous;

  // 文字入力では描画しない: 同一行内の小さな移動は軌跡を出さず、
  // 行をまたぐ移動や行内の大きなジャンプだけ描く
  if (abs(delta.y) < cell * 0.5 && abs(delta.x) < cell * TYPING_RANGE) {
    fragColor = base;
    return;
  }

  float progress = clamp(age / DURATION, 0.0, 1.0);
  float fade = 1.0 - smoothstep(0.0, 1.0, progress);

  // 時間経過で尾を現在カーソル側へ縮める
  vec2 start = mix(previous, current, progress);

  float d = distanceToSegment(fragCoord, start, current);

  float core = 1.0 - smoothstep(cell * THICKNESS, cell * (THICKNESS + 0.12), d);
  float glow = 1.0 - smoothstep(cell * THICKNESS, cell * GLOW, d);

  float intensity = fade * (core * 0.45 + glow * 0.18);

  fragColor = vec4(base.rgb + TRAIL_COLOR * intensity, base.a);
}
