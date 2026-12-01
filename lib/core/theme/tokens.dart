abstract final class Space {
  static const double xs = 4;
  static const double sm = 8;
  static const double md = 16;
  static const double lg = 24;
  static const double xl = 32;
}

abstract final class Radii {
  static const double sm = 8;
  static const double md = 16;
  static const double lg = 24;
}

abstract final class Motion {
  static const Duration press = Duration(milliseconds: 90);
  static const Duration fade = Duration(milliseconds: 120);
  static const Duration panel = Duration(milliseconds: 220);
}
