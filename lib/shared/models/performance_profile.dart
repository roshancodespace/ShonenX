enum PerformanceProfile {
  efficient('Efficient'),
  balanced('Balanced'),
  performance('Performance'),
  custom('Custom');

  const PerformanceProfile(this.label);
  final String label;

  static const presets = [efficient, balanced, performance];
}
