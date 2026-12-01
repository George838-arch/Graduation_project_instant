import 'package:flutter_test/flutter_test.dart';

import 'package:crocky/core/routes/route_args.dart';
import 'package:crocky/core/utils/formatters.dart';
import 'package:crocky/core/utils/validators.dart';

void main() {
  group('Validators', () {
    test('requiredField rejects blank input', () {
      expect(Validators.requiredField(null), isNotNull);
      expect(Validators.requiredField('   '), isNotNull);
      expect(Validators.requiredField('ok'), isNull);
    });

    test('name accepts letters and rejects digits', () {
      expect(Validators.name('Omar'), isNull);
      expect(Validators.name('O'), isNotNull);
      expect(Validators.name('Omar2'), isNotNull);
      expect(Validators.name('   '), isNotNull);
    });

    test('email requires a plausible address', () {
      expect(Validators.email('omar@example.com'), isNull);
      expect(Validators.email('o@a.co.uk'), isNull);
      expect(Validators.email('omar@'), isNotNull);
      expect(Validators.email('omar.example.com'), isNotNull);
      expect(Validators.email(''), isNotNull);
    });

    test('phone accepts Egyptian mobile numbers only', () {
      expect(Validators.phone('01012345678'), isNull);
      expect(Validators.phone('011 9876 5432'), isNull);
      expect(Validators.phone('01512345678'), isNull);
      expect(Validators.phone('01312345678'), isNotNull);
      expect(Validators.phone('0101234567'), isNotNull);
      expect(Validators.phone('not a phone'), isNotNull);
    });

    test('password enforces length and mixed characters', () {
      expect(Validators.password('crocky123'), isNull);
      expect(Validators.password('short1'), isNotNull);
      expect(Validators.password('allletters'), isNotNull);
      expect(Validators.password('12345678'), isNotNull);
      expect(Validators.password(''), isNotNull);
    });

    test('confirmPassword must match', () {
      expect(Validators.confirmPassword('crocky123', 'crocky123'), isNull);
      expect(Validators.confirmPassword('crocky124', 'crocky123'), isNotNull);
      expect(Validators.confirmPassword('', 'crocky123'), isNotNull);
    });

    test('building rejects risky characters', () {
      expect(Validators.building('Building 4, Apt 7'), isNull);
      expect(Validators.building('<script>'), isNotNull);
      expect(Validators.building(''), isNotNull);
    });
  });

  group('Formatters', () {
    test('price groups thousands', () {
      expect(Formatters.price(0), 'EGP 0');
      expect(Formatters.price(450), 'EGP 450');
      expect(Formatters.price(1250), 'EGP 1,250');
      expect(Formatters.price(1234567), 'EGP 1,234,567');
    });

    test('date is human readable', () {
      expect(Formatters.date(DateTime(2026, 2, 14)), '14 Feb 2026');
      expect(Formatters.date(DateTime(2026, 12, 1)), '1 Dec 2026');
    });

    test('initials never return empty', () {
      expect(Formatters.initials('Omar', 'Hassan'), 'OH');
      expect(Formatters.initials('', ''), 'C');
    });
  });

  group('RouteArgs', () {
    test('gender only accepts known departments', () {
      expect(RouteArgs.gender('women'), 'women');
      expect(RouteArgs.gender('KIDS'), 'kids');
      expect(RouteArgs.gender('men'), 'men');
      expect(RouteArgs.gender('aliens'), 'men');
      expect(RouteArgs.gender(null), 'men');
    });

    test('season normalises to Summer or Winter', () {
      expect(RouteArgs.season('Winter'), 'Winter');
      expect(RouteArgs.season('winter 2026'), 'Winter');
      expect(RouteArgs.season('Summer'), 'Summer');
      expect(RouteArgs.season('monsoon'), 'Summer');
      expect(RouteArgs.season(null), 'Summer');
    });

    test('productList falls back for malformed arguments', () {
      final ProductListArgs fallback = RouteArgs.productList('nonsense');
      expect(fallback.gender, 'men');
      expect(fallback.season, 'Summer');
      expect(fallback.category, isNull);

      final ProductListArgs parsed = RouteArgs.productList(
        const ProductListArgs(gender: 'women', season: 'Winter', category: ' '),
      );
      expect(parsed.gender, 'women');
      expect(parsed.season, 'Winter');
      expect(parsed.category, isNull);
    });

    test('id only accepts non-empty strings', () {
      expect(RouteArgs.id('CRK-1042'), 'CRK-1042');
      expect(RouteArgs.id('  m-tee-01 '), 'm-tee-01');
      expect(RouteArgs.id(42), '');
      expect(RouteArgs.id(null), '');
    });

    test('tab index is clamped to the five real tabs', () {
      expect(RouteArgs.tab(0), 0);
      expect(RouteArgs.tab(3), 3);
      expect(RouteArgs.tab(-4), 0);
      expect(RouteArgs.tab(99), 4);
      expect(RouteArgs.tab('2'), 0);
      expect(RouteArgs.tab(null), 0);
    });
  });
}
