abstract final class AppRoutes {
  static const homeName = 'home';
  static const homePath = '/home';

  static const assistantName = 'assistant';
  static const assistantPath = '/assistant';
  static String assistantLocation(String source) =>
      '$assistantPath?source=$source';

  static const liveJourneyName = 'live-journey';
  static const liveJourneyPath = '/journey/live';

  static const ticketsName = 'tickets';
  static const ticketsPath = '/tickets';

  static const jelajahName = 'jelajah';
  static const jelajahPath = '/jelajah';
  static const jelajahTodayLocation = '$jelajahPath?section=today';
  static const jelajahExploreLocation = '$jelajahPath?section=explore';
  static const jelajahCollectionLocation = '$jelajahPath?section=collection';

  static const accountName = 'account';
  static const accountPath = '/account';

  static const achievementName = 'achievement';
  static const achievementPath = '/journey/achievement';

  static const rewardsName = 'rewards';
  static const rewardsPath = '/rewards';

  static const trainRunnerName = 'train-runner';
  static const trainRunnerPath = '/games/train-runner';

  static const puzzleJalurName = 'puzzle-jalur';
  static const puzzleJalurPath = '/games/puzzle-jalur';
}
