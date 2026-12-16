import 'package:flutter_test/flutter_test.dart';
import 'package:hitwave.cover/features/song/domain/entities/scroll_speed.dart';

void main() {
  test('every step of the old 0–1 slider becomes its own whole speed', () {
    for (int step = 1; step <= 20; step++) {
      expect(ScrollSpeed.fromStored(step / 20), step);
    }
  });

  test('every speed is read back as it was chosen', () {
    for (double speed = ScrollSpeed.min; speed <= ScrollSpeed.max; speed++) {
      expect(ScrollSpeed.fromStored(ScrollSpeed.toStored(speed)), speed);
    }
  });

  test('no saved speed stays none; the old 0, which never scrolled, becomes the lowest speed', () {
    expect(ScrollSpeed.fromStored(null), isNull);
    expect(ScrollSpeed.toStored(null), isNull);
    expect(ScrollSpeed.fromStored(0), ScrollSpeed.min);
  });
}
