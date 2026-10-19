import '../models/achievement.dart';

abstract final class MockAchievements {
  static const initialDistanceKm = 427;
  static const javaPathfinderTargetKm = 500;
  static const islandVoyagerTargetKm = 1000;

  static const yogyakartaExplorer = Achievement(
    id: 'yogyakarta-explorer',
    name: 'Yogyakarta Explorer',
    description: 'A new city. A new story.',
    status: AchievementStatus.locked,
  );

  static const milestones = [
    Achievement(
      id: 'first-tracks',
      name: 'First Tracks',
      description: 'Travel your first 100 KM',
      status: AchievementStatus.earned,
      targetKm: 100,
    ),
    Achievement(
      id: 'java-pathfinder',
      name: 'Java Pathfinder',
      description: 'Explore 500 KM by rail',
      status: AchievementStatus.inProgress,
      targetKm: javaPathfinderTargetKm,
      rewardLabel: 'Priority Boarding',
    ),
    Achievement(
      id: 'island-voyager',
      name: 'Island Voyager',
      description: 'Reach 1,000 KM',
      status: AchievementStatus.locked,
      targetKm: islandVoyagerTargetKm,
      rewardLabel: 'Free Meal',
    ),
    Achievement(
      id: 'nusantara-master',
      name: 'Nusantara Master',
      description: 'Reach 5,000 KM',
      status: AchievementStatus.locked,
      targetKm: 5000,
    ),
  ];

  static const freeMealVoucher = Reward(
    id: 'free-meal-voucher',
    name: 'Free Meal Voucher',
    description: 'Available in My Rewards',
  );
}
