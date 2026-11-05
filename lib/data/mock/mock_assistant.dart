import '../models/assistant_message.dart';
import '../models/smart_journey.dart';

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

  static String responseFor(
    String prompt, {
    SmartJourneyPreferences preferences = const SmartJourneyPreferences(),
  }) {
    final normalized = prompt.toLowerCase();
    if (normalized.contains('misi')) {
      return 'Buka Jelajah bagian Hari Ini untuk melihat tiga aktivitas yang mengikuti tahap perjalananmu. Check-in dan reward di prototype ini tersimpan secara lokal.';
    }
    if (normalized.contains('poin') || normalized.contains('badge')) {
      return 'KM Jelajah membuka milestone dan badge, sedangkan Poin Rail berasal dari reward tertentu. Coin Rail Adventure dan bintang Rail Rush tetap terpisah.';
    }
    if (normalized.contains('e-ticket')) {
      return 'Buka Tiket Saya lalu pilih Tampilkan e-ticket. E-ticket pada prototype ini hanya demonstrasi dan tidak berlaku untuk boarding.';
    }
    if (normalized.contains('reminder') || normalized.contains('pengingat')) {
      return 'Pengingat kedatangan dapat diatur dari Tiket Saya atau Station Guide. Statusnya tersinkron selama sesi dan tersimpan lokal.';
    }
    if (normalized.contains('fasilitas') || normalized.contains('taksaka 84')) {
      return 'Tiket demo menampilkan RailFood, bagasi, Wi-Fi, dan daya. Ketersediaan operasional tetap perlu diperiksa melalui kanal resmi KAI.';
    }
    if (normalized.contains('waktu tiba')) {
      return 'Waktu tiba pada prototype adalah data contoh. Untuk perubahan aktual, ikuti tiket, pengumuman resmi, atau Live Tracking di Access by KAI.';
    }
    if (normalized.contains('rekomendasi')) {
      return 'Berdasarkan preferensi demo Rina, Loko memprioritaskan kuliner serta budaya dan destinasi. Jadwal dan ketersediaan aktual tetap perlu diperiksa di Access by KAI.';
    }
    if (normalized.contains('stasiun') || normalized.contains('purwokerto')) {
      return 'Untuk waktu tiba dan peron Purwokerto, ikuti tiket, papan informasi stasiun, atau Live Tracking di Access by KAI karena informasi operasional dapat berubah.';
    }
    if (normalized.contains('makan') || normalized.contains('kuliner')) {
      return preferences.culinary
          ? 'Preferensi kulinermu aktif. Kamu dapat memesan makanan melalui Railfood di Access by KAI; menu dan ketersediaannya mengikuti perjalanan yang dipilih.'
          : 'Kamu dapat memesan makanan melalui Railfood di Access by KAI. Menu dan ketersediaannya mengikuti perjalanan yang dipilih.';
    }
    if (normalized.contains('jadwal') || normalized.contains('yogyakarta')) {
      final context = preferences.cultureAndDestinations
          ? ' Aku juga akan menyiapkan inspirasi budaya di tujuanmu.'
          : '';
      return 'Taksaka melayani relasi Gambir–Yogyakarta. Untuk jadwal, tarif, dan kursi aktual, periksa Access by KAI sebelum memesan.$context';
    }
    return 'Aku bisa membantu menjelaskan pilihan perjalanan, Railfood, dan informasi stasiun. Jadwal serta tarif aktual tetap perlu diperiksa di Access by KAI.';
  }
}
