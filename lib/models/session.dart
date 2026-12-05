enum SessionOutcome { completed, broken }

enum SessionPhase {
  idle,
  active,
  emergencyConfirm,
  emergencyWait,
  emergencyPhrase,
  complete,
}

class FocusSession {
  FocusSession({
    required this.id,
    required this.plannedDuration,
    required this.startedAt,
    this.endedAt,
    this.outcome,
  });

  final String id;
  final Duration plannedDuration;
  final DateTime startedAt;
  DateTime? endedAt;
  SessionOutcome? outcome;

  Duration get elapsed {
    final end = endedAt ?? DateTime.now();
    return end.difference(startedAt);
  }

  Duration remainingOf(Duration planned) {
    final left = planned - elapsed;
    return left.isNegative ? Duration.zero : left;
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'plannedDurationMs': plannedDuration.inMilliseconds,
        'startedAt': startedAt.toIso8601String(),
        'endedAt': endedAt?.toIso8601String(),
        'outcome': outcome?.name,
      };

  factory FocusSession.fromJson(Map<String, dynamic> json) {
    return FocusSession(
      id: json['id'] as String,
      plannedDuration:
          Duration(milliseconds: json['plannedDurationMs'] as int),
      startedAt: DateTime.parse(json['startedAt'] as String),
      endedAt: json['endedAt'] != null
          ? DateTime.parse(json['endedAt'] as String)
          : null,
      outcome: json['outcome'] != null
          ? SessionOutcome.values.byName(json['outcome'] as String)
          : null,
    );
  }
}
