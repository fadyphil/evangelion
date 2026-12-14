enum CurtainShape {
  top('top'),

  bottom('bottom'),

  sides('sides'),

  shafts('shafts');

  const CurtainShape(this.storedValue);

  final String storedValue;

  int get shaderIndex => index;

  static CurtainShape? fromStored(String storedValue) => switch (storedValue) {
    'top' => top,
    'bottom' => bottom,
    'sides' => sides,
    'shafts' => shafts,
    _ => null,
  };
}
