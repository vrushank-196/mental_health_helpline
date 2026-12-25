// Short, offline guided exercises used by the Tools tab.
// Wording is intentionally calm and cautious: these "may help you feel
// steadier", they are not a treatment.

class BreathingPhase {
  const BreathingPhase(this.label, this.seconds);

  final String label;
  final int seconds;
}

class BreathingExercise {
  const BreathingExercise({
    required this.id,
    required this.name,
    required this.description,
    required this.phases,
  });

  final String id;
  final String name;
  final String description;
  final List<BreathingPhase> phases;
}

const List<BreathingExercise> kBreathingExercises = <BreathingExercise>[
  BreathingExercise(
    id: 'slow_breathing',
    name: 'Slow breathing',
    description: 'Breathe in 4, hold 2, breathe out 6.',
    phases: <BreathingPhase>[
      BreathingPhase('Breathe in', 4),
      BreathingPhase('Hold', 2),
      BreathingPhase('Breathe out', 6),
    ],
  ),
  BreathingExercise(
    id: 'box_breathing',
    name: 'Box breathing',
    description: 'Breathe in 4, hold 4, breathe out 4, hold 4.',
    phases: <BreathingPhase>[
      BreathingPhase('Breathe in', 4),
      BreathingPhase('Hold', 4),
      BreathingPhase('Breathe out', 4),
      BreathingPhase('Hold', 4),
    ],
  ),
];

class GroundingStep {
  const GroundingStep(this.sense, this.prompt);

  final String sense;
  final String prompt;
}

/// The 5-4-3-2-1 senses exercise.
const List<GroundingStep> kGroundingSteps = <GroundingStep>[
  GroundingStep('See', 'Name 5 things you can see.'),
  GroundingStep('Feel', 'Name 4 things you can feel.'),
  GroundingStep('Hear', 'Name 3 things you can hear.'),
  GroundingStep('Smell', 'Name 2 things you can smell.'),
  GroundingStep('Taste', 'Name 1 thing you can taste.'),
];
