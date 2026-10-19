import '../models/journey.dart';

abstract final class MockJourney {
  static const jakartaToYogyakarta = Journey(
    trainName: 'Taksaka',
    trainNumber: 84,
    originCity: 'Jakarta',
    originStation: 'Gambir',
    destinationCity: 'Yogyakarta',
    departureTime: '09:00',
    arrivalTime: '16:10',
    speedKmh: 92,
    traveledKm: 318,
    remainingKm: 197,
    progress: 0.62,
    nextStop: 'Purwokerto',
    minutesToNextStop: 14,
    platform: 'Platform 1',
    distanceRewardKm: 515,
    stations: [
      JourneyStation(
        name: 'Gambir',
        scheduledTime: '09:00',
        status: StationStatus.departed,
      ),
      JourneyStation(
        name: 'Cirebon',
        scheduledTime: '11:05',
        status: StationStatus.departed,
      ),
      JourneyStation(
        name: 'Purwokerto',
        scheduledTime: '13:35',
        status: StationStatus.nextStop,
      ),
      JourneyStation(
        name: 'Yogyakarta',
        scheduledTime: '16:10',
        status: StationStatus.destination,
      ),
    ],
  );
}
