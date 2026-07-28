import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ivy_buddy/widgets/concept_art.dart';

/// Concepts the seeded plants lesson uses across the loop. If any of these stops
/// resolving, chips silently fall back to a grey icon, which is easy to miss in
/// review — hence the test.
const _plantsLessonConcepts = ['sunlight', 'water', 'air', 'photosynthesis', 'soil', 'sugar'];

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('ConceptArt', () {
    test('resolves every concept the plants lesson uses', () {
      for (final concept in _plantsLessonConcepts) {
        expect(ConceptArt.has(concept), isTrue, reason: 'no illustration for "$concept"');
      }
    });

    test('is case- and whitespace-insensitive, so chip labels resolve too', () {
      // Chips carry display labels ("Sunlight"), content carries keys ("sunlight").
      expect(ConceptArt.assetFor('Sunlight'), ConceptArt.assetFor('sunlight'));
      expect(ConceptArt.assetFor(' AIR '), ConceptArt.assetFor('air'));
    });

    test('returns null for a concept with no art rather than throwing', () {
      // IvyEdu authors concepts; unillustrated ones are expected, not exceptional.
      expect(ConceptArt.assetFor('every-day'), isNull);
      expect(ConceptArt.has('nonsense'), isFalse);
    });

    test('every asset is bundled and is parseable SVG', () async {
      for (final concept in _plantsLessonConcepts) {
        final path = ConceptArt.assetFor(concept)!;

        final data = await rootBundle.loadString(path);
        expect(data, contains('<svg'), reason: '$path is not an SVG');

        // Throws on malformed markup or unsupported constructs.
        final pictureInfo = await vg.loadPicture(SvgStringLoader(data), null);
        pictureInfo.picture.dispose();
      }
    });
  });

  group('ConceptImage', () {
    testWidgets('renders the illustration for a known concept', (tester) async {
      await tester.pumpWidget(
        const MaterialApp(home: ConceptImage(concept: 'sunlight')),
      );
      await tester.pumpAndSettle();

      expect(find.byType(SvgPicture), findsOneWidget);
    });

    testWidgets('falls back for an unknown concept without rendering an SVG', (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: ConceptImage(concept: 'every-day', fallback: Icon(Icons.repeat)),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byType(SvgPicture), findsNothing);
      expect(find.byIcon(Icons.repeat), findsOneWidget);
    });
  });
}
