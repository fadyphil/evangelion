import 'package:evangelion/core/design_system/barrel.dart';
import 'package:evangelion/features/journey/domain/medal.dart';
import 'package:evangelion/features/journey/presentation/journey_colours.dart';
import 'package:material_ui/material_ui.dart';

class JourneyMedalsStrip extends StatelessWidget {
  const JourneyMedalsStrip({required this.tiles, super.key});

  final List<JourneyMedalTile> tiles;

  static const double medalSize = 104;

  static const double gap = 12;

  static const double paddingTop = 4;

  static const double paddingBottom = 12;

  static const double paddingHorizontal = 18;

  static const double stripHeight = paddingTop + medalSize + paddingBottom;

  @override
  Widget build(BuildContext context) => SizedBox(
    height: stripHeight,
    child: ListView.separated(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.fromLTRB(
        paddingHorizontal,
        paddingTop,
        paddingHorizontal,
        paddingBottom,
      ),
      itemCount: tiles.length,
      separatorBuilder: (BuildContext context, int index) =>
          const SizedBox(width: JourneyMedalsStrip.gap),
      itemBuilder: (BuildContext context, int index) => tiles[index],
    ),
  );
}

class JourneyMedalTile extends StatelessWidget {
  const JourneyMedalTile({
    required this.label,
    required this.emblem,
    required this.bloom,
    super.key,
  });

  final String label;

  final MedalEmblem emblem;

  final MedalBloom bloom;

  static const double emblemSize = 26;

  static const double labelSize = 8;

  static const double labelSizeArabic = 9.5;

  static const double labelTracking = 0.96;

  static const double labelInset = 8;

  @override
  Widget build(BuildContext context) {
    final EvaColors colors = context.colors;
    final TextDirection direction = Directionality.of(context);

    return SizedBox.square(
      dimension: JourneyMedalsStrip.medalSize,
      child: GlassSurface(
        padding: EdgeInsets.zero,

        seam: false,
        bloomColor: _bloomColour(colors),
        child: Stack(
          children: <Widget>[
            Center(child: _emblem(colors)),

            Positioned(
              left: 0,
              right: 0,
              bottom: labelInset,
              child: Text(
                monoCapsText(label, direction),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.center,
                style: arabicAware(
                  EvaTypography.monoCaps(colors).copyWith(
                    fontSize: direction == TextDirection.rtl
                        ? labelSizeArabic
                        : labelSize,
                    letterSpacing: direction == TextDirection.rtl
                        ? 0
                        : labelTracking,
                    color: colors.ink2,
                  ),
                  direction,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Color _bloomColour(EvaColors colors) => switch (bloom) {
    MedalBloom.cream => journeyBloomCream,
    MedalBloom.magenta => colors.bloom,
    MedalBloom.amber => journeyBloomAmber,
    MedalBloom.blue => journeyBloomBlue,
  };

  Widget _emblem(EvaColors colors) => switch (emblem) {
    MedalEmblem.fourPointedStar => FourPointedStar(
      size: JourneyMedalTile.emblemSize,
      color: colors.ink,
    ),

    MedalEmblem.fleuron => Text(
      '❧',
      style: TextStyle(
        fontFamily: EvaTypography.scriptureFamily,
        fontSize: JourneyMedalTile.emblemSize,
        color: colors.ink,
      ),
    ),

    MedalEmblem.malteseCross || MedalEmblem.crossOfSaintJohn => FourPointedStar(
      size: JourneyMedalTile.emblemSize,
      color: colors.ink,
    ),
  };
}
