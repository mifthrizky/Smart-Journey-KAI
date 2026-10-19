enum JourneyStatus { inProgress, completed }

enum StationStatus { departed, nextStop, destination }

class JourneyStation {
  const JourneyStation({
    required this.name,
    required this.scheduledTime,
    required this.status,
  });

  final String name;
  final String scheduledTime;
  final StationStatus status;
}

class Journey {
  const Journey({
    required this.trainName,
    required this.trainNumber,
    required this.originCity,
    required this.originStation,
    required this.destinationCity,
    required this.departureTime,
    required this.arrivalTime,
    required this.speedKmh,
    required this.traveledKm,
    required this.remainingKm,
    required this.progress,
    required this.nextStop,
    required this.minutesToNextStop,
    required this.platform,
    required this.distanceRewardKm,
    required this.stations,
  });

  final String trainName;
  final int trainNumber;
  final String originCity;
  final String originStation;
  final String destinationCity;
  final String departureTime;
  final String arrivalTime;
  final int speedKmh;
  final int traveledKm;
  final int remainingKm;
  final double progress;
  final String nextStop;
  final int minutesToNextStop;
  final String platform;
  final int distanceRewardKm;
  final List<JourneyStation> stations;

  String get serviceLabel => '$trainName $trainNumber';
  String get routeLabel => '$originCity → $destinationCity';
}
