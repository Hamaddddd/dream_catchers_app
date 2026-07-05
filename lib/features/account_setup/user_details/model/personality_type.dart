enum EnergyType { introvert, extrovert }

enum InformationType { sensing, intuition }

enum DecisionType { feeling, thinking }

enum LifestyleType { perceiving, judging }

class PersonalitySelection {
  final EnergyType? energy;
  final InformationType? information;
  final DecisionType? decision;
  final LifestyleType? lifestyle;

  const PersonalitySelection({
    this.energy,
    this.information,
    this.decision,
    this.lifestyle,
  });

  bool get isComplete =>
      energy != null &&
      information != null &&
      decision != null &&
      lifestyle != null;

  String get mbtiCode {
    if (!isComplete) return '';
    final e = energy == EnergyType.introvert ? 'I' : 'E';
    final i = information == InformationType.sensing ? 'S' : 'N';
    final d = decision == DecisionType.feeling ? 'F' : 'T';
    final l = lifestyle == LifestyleType.perceiving ? 'P' : 'J';
    return '$e$i$d$l';
  }
}
