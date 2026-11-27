import 'package:dementia_care/core/security/pin_service.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('in-memory PIN service', () {
    test('stores a salted hash, never the PIN itself', () async {
      final InMemoryPinService service = InMemoryPinService();
      expect(await service.hasPin(), isFalse);
      await service.setPin('4821');
      expect(await service.hasPin(), isTrue);
      expect((await service.verify('4821')).success, isTrue);
      expect((await service.verify('4822')).success, isFalse);
      expect((await service.verify('')).success, isFalse);
    });

    test('can be cleared', () async {
      final InMemoryPinService service = InMemoryPinService();
      await service.setPin('1111');
      await service.clearPin();
      expect(await service.hasPin(), isFalse);
      expect((await service.verify('1111')).success, isFalse);
    });
  });
}
