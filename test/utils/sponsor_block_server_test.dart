import 'package:PiliPlus/http/constants.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('uses the new server for an unset address and legacy defaults', () {
    for (final address in [
      null,
      '',
      ' https://www.bsbsb.top/ ',
      'https://bsbsb.top',
      'HTTP://BSBSB.TOP/',
    ]) {
      expect(
        HttpString.resolveSponsorBlockServer(address),
        HttpString.sponsorBlockBaseUrl,
      );
    }
  });

  test('keeps custom servers and their base paths', () {
    expect(
      HttpString.resolveSponsorBlockServer(' https://example.org/BSB/ '),
      'https://example.org/BSB',
    );
    expect(
      HttpString.resolveSponsorBlockServer('https://bsbsb.top/test'),
      'https://bsbsb.top/test',
    );
  });
}
