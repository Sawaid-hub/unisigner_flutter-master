import 'package:flutter_test/flutter_test.dart';
import 'package:unisigner_flutter/models/types.dart';

void main() {
  test('SignEntry maps a published database row', () {
    final sign = SignEntry.fromRow({
      'id': 'sign-1',
      'term': 'Hello',
      'category': 'Greetings',
      'difficulty': 'beginner',
      'description': 'Reviewed greeting sign',
      'media_path': null,
    });

    expect(sign.id, 'sign-1');
    expect(sign.word, 'Hello');
    expect(sign.category, 'Greetings');
    expect(sign.difficulty, 'beginner');
    expect(sign.description, 'Reviewed greeting sign');
    expect(sign.mediaPath, isNull);
  });
}
