import 'dart:ui' as ui;

const String kLumenShaderAsset = 'assets/shaders/lumen.frag';

class LumenProgram {
  LumenProgram._(this.asset, this._program);

  final String asset;

  final ui.FragmentProgram _program;

  static final Map<String, LumenProgram> _memoised = <String, LumenProgram>{};

  static Future<LumenProgram> load({String asset = kLumenShaderAsset}) async {
    final LumenProgram? memoized = _memoised[asset];
    if (memoized != null) return memoized;
    final LumenProgram loaded = LumenProgram._(
      asset,
      await ui.FragmentProgram.fromAsset(asset),
    );
    _memoised[asset] = loaded;
    return loaded;
  }

  static LumenProgram? loaded({String asset = kLumenShaderAsset}) =>
      _memoised[asset];

  ui.FragmentShader newShader() => _program.fragmentShader();

  @override
  String toString() => 'LumenProgram(asset: $asset)';
}
