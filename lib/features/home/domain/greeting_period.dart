library;

enum GreetingPeriod { morning, afternoon, evening, vigil }

GreetingPeriod greetingPeriodFor(DateTime at) => switch (at.hour) {
  >= 5 && < 12 => GreetingPeriod.morning,
  >= 12 && < 18 => GreetingPeriod.afternoon,
  >= 18 => GreetingPeriod.evening,
  _ => GreetingPeriod.vigil,
};
