class PlaybackClock {
  PlaybackClock({DateTime Function()? now}) : _now = now ?? DateTime.now {
    _baseAt = _now();
  }

  final DateTime Function() _now;
  late DateTime _baseAt;
  Duration _base = Duration.zero;
  double _rate = 1;
  bool _playing = false;

  Duration get position {
    if (!_playing) {
      return _base;
    }
    final elapsed = _now().difference(_baseAt);
    final microseconds = (elapsed.inMicroseconds * _rate).round();
    return _base + Duration(microseconds: microseconds);
  }

  bool get playing => _playing;
  double get rate => _rate;

  void onPosition(Duration position) {
    _base = position;
    _baseAt = _now();
  }

  void onSeek(Duration position) {
    _base = position;
    _baseAt = _now();
  }

  void setPlaying(bool playing) {
    if (_playing == playing) {
      return;
    }
    _base = position;
    _baseAt = _now();
    _playing = playing;
  }

  void setRate(double rate) {
    if (rate <= 0 || rate == _rate) {
      return;
    }
    _base = position;
    _baseAt = _now();
    _rate = rate;
  }
}
