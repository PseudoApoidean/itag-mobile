class ItagCapabilities {
  final bool canBeep;
  final bool canFlash;
  final bool canReadBattery;
  final bool canFindPhone;

  const ItagCapabilities({
    this.canBeep = false,
    this.canFlash = false,
    this.canReadBattery = false,
    this.canFindPhone = false,
  });
}
