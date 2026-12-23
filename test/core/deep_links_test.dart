import 'package:bookingapp/core/router/deep_links.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('normalise', () {
    test('full custom-scheme URI becomes /trips with its query', () {
      expect(
        DeepLinks.normalise(
          Uri.parse('tdbshuttle://trips?route=NLK-PMB&date=2026-12-27'),
        ),
        '/trips?route=NLK-PMB&date=2026-12-27',
      );
    });

    test('path-only forms the engine may send', () {
      expect(
        DeepLinks.normalise(Uri.parse('/?route=NLK-PMB&date=2026-12-27')),
        '/trips?route=NLK-PMB&date=2026-12-27',
      );
      expect(DeepLinks.normalise(Uri.parse('/')), '/trips');
    });

    test('app locations are left alone', () {
      expect(DeepLinks.normalise(Uri.parse('/trips?route=NLK-PMB')), isNull);
      expect(DeepLinks.normalise(Uri.parse('/trips/book')), isNull);
    });
  });

  group('read', () {
    test('route and date', () {
      final link = DeepLinks.read(
        Uri.parse('/trips?route=nlk-pmb&date=2026-12-27'),
      );
      expect(link?.routeId, 'NLK-PMB');
      expect(link?.date, DateTime.utc(2026, 12, 27));
    });

    test('drops malformed parts', () {
      final link = DeepLinks.read(
        Uri.parse('/trips?route=NLK-PMB&date=2026-02-31'),
      );
      expect(link?.routeId, 'NLK-PMB');
      expect(link?.date, isNull);
      expect(DeepLinks.read(Uri.parse('/trips?route=<x>')), isNull);
      expect(DeepLinks.read(Uri.parse('/trips')), isNull);
    });
  });
}
