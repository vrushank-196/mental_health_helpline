import 'dart:math';

/// Difficulty levels for mental math rounds.
enum MathLevel {
  easy('Easy', 'Add and subtract numbers up to 10.'),
  medium('Medium', 'Add up to 30 and multiply 2-9 tables.'),
  hard('Hard', 'Two-digit sums and 6-12 times tables.');

  const MathLevel(this.label, this.description);

  final String label;
  final String description;
}

class MathQuestion {
  const MathQuestion(this.prompt, this.answer);

  final String prompt;
  final int answer;
}

/// Builds one question for [level]. Uses only addition and subtraction for
/// easy, and adds multiplication for medium and hard.
MathQuestion makeQuestion(MathLevel level, Random random) {
  final int kind = random.nextInt(level == MathLevel.easy ? 2 : 3);
  final int a;
  final int b;
  switch (level) {
    case MathLevel.easy:
      a = random.nextInt(10) + 1;
      b = random.nextInt(10) + 1;
    case MathLevel.medium:
      a = random.nextInt(25) + 3;
      b = random.nextInt(20) + 2;
    case MathLevel.hard:
      a = random.nextInt(80) + 15;
      b = random.nextInt(60) + 10;
  }

  if (kind == 0) {
    return MathQuestion('$a + $b', a + b);
  }
  if (kind == 1) {
    final int bigger = max(a, b);
    final int smaller = min(a, b);
    return MathQuestion('$bigger - $smaller', bigger - smaller);
  }
  final int factorA = level == MathLevel.hard
      ? random.nextInt(7) + 6
      : random.nextInt(8) + 2;
  final int factorB = level == MathLevel.hard
      ? random.nextInt(7) + 6
      : random.nextInt(8) + 2;
  return MathQuestion('$factorA x $factorB', factorA * factorB);
}

/// Builds a round of [count] questions at [level].
List<MathQuestion> makeRound(
  MathLevel level, {
  int count = 10,
  Random? random,
}) {
  final Random rng = random ?? Random();
  return List<MathQuestion>.generate(
    count,
    (_) => makeQuestion(level, rng),
  );
}

/// Parses and checks an answer. Returns true only for an exact integer match.
bool isCorrectAnswer(MathQuestion question, String input) {
  final int? value = int.tryParse(input.trim());
  return value == question.answer;
}
