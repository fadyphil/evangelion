library;

enum Medal {
  firstLight(MedalEmblem.fourPointedStar, MedalBloom.cream),

  psalmist(MedalEmblem.fleuron, MedalBloom.magenta),

  streakSeven(MedalEmblem.malteseCross, MedalBloom.amber),

  john(MedalEmblem.crossOfSaintJohn, MedalBloom.blue);

  const Medal(this.emblem, this.bloom);

  final MedalEmblem emblem;

  final MedalBloom bloom;
}

enum MedalEmblem { fourPointedStar, fleuron, malteseCross, crossOfSaintJohn }

enum MedalBloom { cream, magenta, amber, blue }
