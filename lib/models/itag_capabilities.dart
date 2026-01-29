class ItagCapabilities {
  final bool canBeep;
  final bool canReadBattery;

  const ItagCapabilities({
    required this.canBeep,
    required this.canReadBattery,
  });

  const ItagCapabilities.empty()
      : canBeep = false,
        canReadBattery = false;

  ItagCapabilities copyWith({
    bool? canBeep,
    bool? canReadBattery,
  }) {
    return ItagCapabilities(
      canBeep: canBeep ?? this.canBeep,
      canReadBattery: canReadBattery ?? this.canReadBattery,
    );
  }
}
