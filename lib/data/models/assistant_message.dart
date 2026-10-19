enum AssistantAuthor { assistant, customer }

enum AssistantMessageStatus { delivered, typing }

class AssistantMessage {
  const AssistantMessage({
    required this.id,
    required this.author,
    required this.text,
    required this.timeLabel,
    this.status = AssistantMessageStatus.delivered,
  });

  final String id;
  final AssistantAuthor author;
  final String text;
  final String timeLabel;
  final AssistantMessageStatus status;

  AssistantMessage copyWith({String? text, AssistantMessageStatus? status}) {
    return AssistantMessage(
      id: id,
      author: author,
      text: text ?? this.text,
      timeLabel: timeLabel,
      status: status ?? this.status,
    );
  }
}

class TrainRecommendation {
  const TrainRecommendation({
    required this.name,
    required this.route,
    required this.schedule,
    required this.priceRupiah,
    required this.accent,
    this.bonusLabel,
  });

  final String name;
  final String route;
  final String schedule;
  final int priceRupiah;
  final int accent;
  final String? bonusLabel;
}
