import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('the asset bundle includes upstream and engine credits', () async {
    final notices = await rootBundle.loadString('THIRD_PARTY_NOTICES.md');

    expect(notices, contains('Frédéric Guillot'));
    expect(notices, contains('FreeType Team'));
    expect(notices, contains('Independent JPEG Group'));
  });

  test('the notices link to bundled Unicode, ICU and JPEG terms', () async {
    final notices = await rootBundle.loadString('THIRD_PARTY_NOTICES.md');
    const icuPath = 'licenses/unicode-icu.txt';
    const jpegPath = 'licenses/libjpeg-turbo.txt';
    expect(notices, contains(']($icuPath)'));
    expect(notices, contains(']($jpegPath)'));

    final icu = await rootBundle.loadString(icuPath);
    expect(icu, contains('UNICODE LICENSE V3'));
    expect(icu, contains('ICU License - ICU 1.8.1 to ICU 57.1'));

    final jpeg = await rootBundle.loadString(jpegPath);
    expect(jpeg, contains('Independent JPEG Group'));
    expect(jpeg, contains('Neither the name of the libjpeg-turbo Project'));
  });
}
