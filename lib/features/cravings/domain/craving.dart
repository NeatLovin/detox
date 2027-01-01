/// Must match the CHECK constraint on `cravings.trigger`.
enum CravingTrigger {
  stress('stress'),
  boredom('boredom'),
  party('party'),
  afterMeal('after_meal'),
  morning('morning'),
  screen('screen'),
  social('social'),
  tired('tired'),
  other('other');

  const CravingTrigger(this.dbValue);

  final String dbValue;

  static CravingTrigger fromDb(String? value) => CravingTrigger.values
      .firstWhere((t) => t.dbValue == value, orElse: () => CravingTrigger.other);
}

class Craving {
  const Craving({
    required this.id,
    required this.addictionId,
    required this.occurredAt,
    required this.intensity,
    required this.trigger,
    this.note,
    required this.resisted,
    required this.viaSos,
    required this.xpAwarded,
  });

  factory Craving.fromJson(Map<String, dynamic> json) => Craving(
    id: json['id'] as String,
    addictionId: json['addiction_id'] as String,
    occurredAt: DateTime.parse(json['occurred_at'] as String),
    intensity: (json['intensity'] as num).toInt(),
    trigger: CravingTrigger.fromDb(json['trigger'] as String?),
    note: json['note'] as String?,
    resisted: json['resisted'] as bool? ?? false,
    viaSos: json['via_sos'] as bool? ?? false,
    xpAwarded: (json['xp_awarded'] as num?)?.toInt() ?? 0,
  );

  final String id;
  final String addictionId;
  final DateTime occurredAt;
  final int intensity;
  final CravingTrigger trigger;
  final String? note;
  final bool resisted;
  final bool viaSos;
  final int xpAwarded;
}

class CravingInput {
  const CravingInput({
    required this.addictionId,
    required this.intensity,
    required this.trigger,
    required this.resisted,
    this.note,
  });

  final String addictionId;
  final int intensity;
  final CravingTrigger trigger;
  final bool resisted;
  final String? note;
}
