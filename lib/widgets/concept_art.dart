import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

/// Illustrations for the concepts a lesson teaches.
///
/// Concepts are the shared spine of the loop — the same three ideas appear as
/// lesson chips, mind-map chips, mind-map slots and the correction answer. They
/// should look like the same thing every time, so the art is resolved from one
/// place rather than each screen picking its own `Icons.` constant.
///
/// The set is deliberately uniform: every illustration has the same face, so a
/// child cannot tell a correct chip from a distractor by looking at it. Soil and
/// Sugar are as friendly as Sunlight — the mind map has to stay a test of recall,
/// not of which picture looks more official.
abstract final class ConceptArt {
  static const _byKey = <String, String>{
    'sunlight': 'assets/illustrations/sunlight.svg',
    'water': 'assets/illustrations/water.svg',
    'air': 'assets/illustrations/air.svg',
    'photosynthesis': 'assets/illustrations/photosynthesis.svg',
    'soil': 'assets/illustrations/soil.svg',
    'sugar': 'assets/illustrations/sugar.svg',
  };

  /// Accepts a content concept key or a display label ("Sunlight", "SUNLIGHT").
  static String? assetFor(String keyOrLabel) => _byKey[keyOrLabel.trim().toLowerCase()];

  static bool has(String keyOrLabel) => assetFor(keyOrLabel) != null;
}

/// Renders a concept illustration, or nothing if the concept has no art yet.
///
/// Content is authored by IvyEdu, so a concept with no matching illustration is
/// expected rather than exceptional — [fallback] keeps those chips readable.
class ConceptImage extends StatelessWidget {
  const ConceptImage({
    super.key,
    required this.concept,
    this.size = 28,
    this.fallback,
  });

  final String concept;
  final double size;

  /// Drawn when the concept has no illustration — usually an [Icon].
  final Widget? fallback;

  @override
  Widget build(BuildContext context) {
    final asset = ConceptArt.assetFor(concept);
    if (asset == null) {
      return SizedBox(width: size, height: size, child: Center(child: fallback));
    }

    return SvgPicture.asset(
      asset,
      width: size,
      height: size,
      semanticsLabel: concept,
    );
  }
}
