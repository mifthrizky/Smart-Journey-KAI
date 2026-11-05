enum JourneyLifecycle { booked, active, completed }

class SmartJourneyPreferences {
  const SmartJourneyPreferences({
    this.culinary = true,
    this.cultureAndDestinations = true,
    this.calmTravel = false,
    this.arrivalReminder = false,
  });

  final bool culinary;
  final bool cultureAndDestinations;
  final bool calmTravel;
  final bool arrivalReminder;

  SmartJourneyPreferences copyWith({
    bool? culinary,
    bool? cultureAndDestinations,
    bool? calmTravel,
    bool? arrivalReminder,
  }) {
    return SmartJourneyPreferences(
      culinary: culinary ?? this.culinary,
      cultureAndDestinations:
          cultureAndDestinations ?? this.cultureAndDestinations,
      calmTravel: calmTravel ?? this.calmTravel,
      arrivalReminder: arrivalReminder ?? this.arrivalReminder,
    );
  }

  bool get hasInterests => culinary || cultureAndDestinations || calmTravel;

  List<String> get activeLabels => [
    if (culinary) 'Kuliner',
    if (cultureAndDestinations) 'Budaya & destinasi',
    if (calmTravel) 'Perjalanan tenang',
    if (arrivalReminder) 'Pengingat tiba',
  ];
}
