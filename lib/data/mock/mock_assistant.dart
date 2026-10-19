import '../models/assistant_message.dart';

abstract final class MockAssistant {
  static const seededMessages = [
    AssistantMessage(
      id: 'welcome',
      author: AssistantAuthor.assistant,
      text: 'Hai Rina, aku Loko. Ada yang bisa kubantu untuk perjalananmu?',
      timeLabel: '09:41',
    ),
    AssistantMessage(
      id: 'yogyakarta-question',
      author: AssistantAuthor.customer,
      text: 'Aku mau ke Yogyakarta akhir pekan ini, ada rekomendasi?',
      timeLabel: '09:42',
    ),
    AssistantMessage(
      id: 'recommendation-intro',
      author: AssistantAuthor.assistant,
      text:
          'Tentu! Berikut beberapa opsi perjalanan yang sesuai dengan preferensimu:',
      timeLabel: '09:42',
    ),
  ];

  static const recommendations = [
    TrainRecommendation(
      name: 'Taksaka',
      route: 'Gambir → Yogyakarta',
      schedule: 'Jum, 18 Apr · 09:00 - 16:10',
      priceRupiah: 320000,
      accent: 0xFF2F55E7,
      bonusLabel: '+515 KM · Kota baru',
    ),
    TrainRecommendation(
      name: 'Gajayana',
      route: 'Gambir → Yogyakarta',
      schedule: 'Jum, 18 Apr · 07:10 - 14:20',
      priceRupiah: 350000,
      accent: 0xFF36B56C,
    ),
    TrainRecommendation(
      name: 'Bima',
      route: 'Gambir → Yogyakarta',
      schedule: 'Jum, 18 Apr · 21:00 - 05:35',
      priceRupiah: 300000,
      accent: 0xFF6B3CDD,
    ),
  ];

  static String responseFor(String prompt) {
    final normalized = prompt.toLowerCase();
    if (normalized.contains('stasiun') || normalized.contains('purwokerto')) {
      return 'Untuk waktu tiba dan peron Purwokerto, ikuti tiket, papan informasi stasiun, atau Live Tracking di Access by KAI karena informasi operasional dapat berubah.';
    }
    if (normalized.contains('makan') || normalized.contains('kuliner')) {
      return 'Kamu dapat memesan makanan melalui Railfood di Access by KAI. Menu dan ketersediaannya mengikuti perjalanan yang dipilih.';
    }
    if (normalized.contains('jadwal') || normalized.contains('yogyakarta')) {
      return 'Taksaka melayani relasi Gambir–Yogyakarta. Untuk jadwal, tarif, dan kursi aktual, periksa Access by KAI sebelum memesan.';
    }
    return 'Aku bisa membantu menjelaskan pilihan perjalanan, Railfood, dan informasi stasiun. Jadwal serta tarif aktual tetap perlu diperiksa di Access by KAI.';
  }
}
