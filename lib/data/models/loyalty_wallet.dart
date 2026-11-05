enum RewardStatus { locked, available, redeemed }

enum RewardCategory { meal, boarding, destination }

class RewardItem {
  const RewardItem({
    required this.id,
    required this.title,
    required this.description,
    required this.sourceLabel,
    required this.category,
    required this.status,
    required this.validityLabel,
  });

  final String id;
  final String title;
  final String description;
  final String sourceLabel;
  final RewardCategory category;
  final RewardStatus status;
  final String validityLabel;

  RewardItem copyWith({RewardStatus? status}) => RewardItem(
    id: id,
    title: title,
    description: description,
    sourceLabel: sourceLabel,
    category: category,
    status: status ?? this.status,
    validityLabel: validityLabel,
  );
}

class RailPointTransaction {
  const RailPointTransaction({
    required this.id,
    required this.title,
    required this.points,
    required this.sourceLabel,
  });

  final String id;
  final String title;
  final int points;
  final String sourceLabel;
}

class LoyaltyWallet {
  const LoyaltyWallet({
    required this.balance,
    required this.rewards,
    required this.transactions,
  });

  factory LoyaltyWallet.initial({
    required int openingBalance,
    bool railRushCompleted = false,
  }) {
    var wallet = LoyaltyWallet(
      balance: openingBalance,
      rewards: const [
        RewardItem(
          id: 'free-meal-voucher',
          title: 'Free Meal Voucher',
          description:
              'Satu menu pilihan untuk menemani perjalanan berikutnya.',
          sourceLabel: 'Yogyakarta Explorer',
          category: RewardCategory.meal,
          status: RewardStatus.locked,
          validityLabel: 'Benefit simulasi',
        ),
        RewardItem(
          id: 'priority-boarding',
          title: 'Priority Boarding',
          description: 'Benefit antrean prioritas untuk demo perjalanan.',
          sourceLabel: 'Milestone 500 KM',
          category: RewardCategory.boarding,
          status: RewardStatus.locked,
          validityLabel: 'Benefit simulasi',
        ),
        RewardItem(
          id: 'bandung-discovery',
          title: 'Bandung Discovery Pass',
          description:
              'Inspirasi benefit destinasi untuk milestone berikutnya.',
          sourceLabel: 'Milestone 1.000 KM',
          category: RewardCategory.destination,
          status: RewardStatus.locked,
          validityLabel: 'Terkunci hingga 1.000 KM',
        ),
      ],
      transactions: const [],
    );
    if (railRushCompleted) {
      wallet = wallet.creditOnce(
        id: 'rail-rush-completion',
        title: 'Rail Rush selesai',
        points: 50,
        sourceLabel: 'Rail Rush',
      );
    }
    return wallet;
  }

  final int balance;
  final List<RewardItem> rewards;
  final List<RailPointTransaction> transactions;

  RewardItem? rewardById(String id) {
    for (final reward in rewards) {
      if (reward.id == id) return reward;
    }
    return null;
  }

  List<RewardItem> rewardsWithStatus(RewardStatus status) => rewards
      .where((reward) => reward.status == status)
      .toList(growable: false);

  LoyaltyWallet creditOnce({
    required String id,
    required String title,
    required int points,
    required String sourceLabel,
  }) {
    if (points <= 0 || transactions.any((entry) => entry.id == id)) return this;
    return LoyaltyWallet(
      balance: balance + points,
      rewards: rewards,
      transactions: [
        RailPointTransaction(
          id: id,
          title: title,
          points: points,
          sourceLabel: sourceLabel,
        ),
        ...transactions,
      ],
    );
  }

  LoyaltyWallet unlockReward(String id) => _setRewardStatus(
    id,
    from: RewardStatus.locked,
    to: RewardStatus.available,
  );

  LoyaltyWallet redeemReward(String id) => _setRewardStatus(
    id,
    from: RewardStatus.available,
    to: RewardStatus.redeemed,
  );

  LoyaltyWallet _setRewardStatus(
    String id, {
    required RewardStatus from,
    required RewardStatus to,
  }) {
    var changed = false;
    final updatedRewards = rewards
        .map((reward) {
          if (reward.id != id || reward.status != from) return reward;
          changed = true;
          return reward.copyWith(status: to);
        })
        .toList(growable: false);
    if (!changed) return this;
    return LoyaltyWallet(
      balance: balance,
      rewards: updatedRewards,
      transactions: transactions,
    );
  }
}

enum RewardActionResult { success, locked, alreadyRedeemed, notFound }
