enum PartnerOfferStatus { available, added }

class PartnerOffer {
  const PartnerOffer({
    required this.id,
    required this.title,
    required this.description,
    required this.priceLabel,
    required this.fulfillmentLabel,
    required this.category,
    this.status = PartnerOfferStatus.available,
  });

  final String id;
  final String title;
  final String description;
  final String priceLabel;
  final String fulfillmentLabel;
  final String category;
  final PartnerOfferStatus status;

  PartnerOffer copyWith({PartnerOfferStatus? status}) => PartnerOffer(
    id: id,
    title: title,
    description: description,
    priceLabel: priceLabel,
    fulfillmentLabel: fulfillmentLabel,
    category: category,
    status: status ?? this.status,
  );
}

class NextJourneyIdea {
  const NextJourneyIdea({
    required this.id,
    required this.city,
    required this.title,
    required this.description,
  });

  final String id;
  final String city;
  final String title;
  final String description;
}

const railFoodJourneyOffer = PartnerOffer(
  id: 'railfood-nasi-goreng',
  title: 'Nasi Goreng Parahyangan',
  description: 'Menu hangat rekomendasi untuk perjalanan siang.',
  priceLabel: 'Rp45.000 · data contoh',
  fulfillmentLabel: 'Estimasi antar ke kursi sebelum Purwokerto',
  category: 'RailFood',
);

const bandungJourneyIdea = NextJourneyIdea(
  id: 'bandung-weekend',
  city: 'Bandung',
  title: 'Inspirasi akhir pekan Bandung',
  description: 'Cerita rel pegunungan, kuliner lokal, dan eksplorasi kota.',
);
