import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_radii.dart';
import '../../../data/models/smart_journey.dart';
import '../../../shared/state/demo_state.dart';

const _muted = Color(0xFF66738C);
const _line = Color(0xFFDCE2EC);

Future<void> showSmartJourneyPreferencesSheet(
  BuildContext context,
  WidgetRef ref,
) async {
  var preferences = ref.read(demoControllerProvider).smartJourneyPreferences;
  await showModalBottomSheet<void>(
    context: context,
    useSafeArea: true,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (sheetContext) => StatefulBuilder(
      builder: (context, setModalState) {
        void update(SmartJourneyPreferences value) {
          setModalState(() => preferences = value);
        }

        return Material(
          color: AppColors.white,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
          clipBehavior: Clip.antiAlias,
          child: Container(
            key: const Key('smart-journey-setup-sheet'),
            constraints: BoxConstraints(
              maxHeight: MediaQuery.sizeOf(context).height * .9,
            ),
            child: SingleChildScrollView(
              padding: EdgeInsets.fromLTRB(
                20,
                10,
                20,
                20 + MediaQuery.paddingOf(context).bottom,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Center(
                    child: Container(
                      width: 38,
                      height: 4,
                      decoration: BoxDecoration(
                        color: const Color(0xFFD4DAE5),
                        borderRadius: AppRadii.chip,
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Atur preferensi perjalanan',
                              style: Theme.of(context).textTheme.headlineMedium
                                  ?.copyWith(
                                    color: AppColors.navy,
                                    fontSize: 22,
                                    letterSpacing: -.3,
                                  ),
                            ),
                            const SizedBox(height: 6),
                            Text(
                              'Pilih informasi yang ingin diprioritaskan Loko.',
                              style: Theme.of(
                                context,
                              ).textTheme.bodyMedium?.copyWith(color: _muted),
                            ),
                          ],
                        ),
                      ),
                      IconButton(
                        onPressed: () => Navigator.of(context).pop(),
                        tooltip: 'Tutup pengaturan preferensi',
                        icon: const Icon(Icons.close_rounded),
                      ),
                    ],
                  ),
                  const SizedBox(height: 18),
                  _PreferenceTile(
                    icon: Icons.restaurant_outlined,
                    title: 'Kuliner',
                    subtitle: 'RailFood dan kuliner di tujuan',
                    selected: preferences.culinary,
                    onChanged: (value) =>
                        update(preferences.copyWith(culinary: value)),
                  ),
                  _PreferenceTile(
                    icon: Icons.temple_buddhist_outlined,
                    title: 'Budaya & destinasi',
                    subtitle: 'Inspirasi tempat dan cerita lokal',
                    selected: preferences.cultureAndDestinations,
                    onChanged: (value) => update(
                      preferences.copyWith(cultureAndDestinations: value),
                    ),
                  ),
                  _PreferenceTile(
                    icon: Icons.self_improvement_outlined,
                    title: 'Perjalanan tenang',
                    subtitle: 'Informasi penting dengan sedikit distraksi',
                    selected: preferences.calmTravel,
                    onChanged: (value) =>
                        update(preferences.copyWith(calmTravel: value)),
                  ),
                  const Divider(height: 25, color: _line),
                  SwitchListTile.adaptive(
                    key: const Key('setup-arrival-reminder'),
                    contentPadding: EdgeInsets.zero,
                    title: const Text('Pengingat sebelum tiba'),
                    subtitle: const Text('Selaras dengan perjalanan langsung'),
                    value: preferences.arrivalReminder,
                    activeTrackColor: AppColors.kaiBlue,
                    onChanged: (value) =>
                        update(preferences.copyWith(arrivalReminder: value)),
                  ),
                  const SizedBox(height: 16),
                  SizedBox(
                    height: 50,
                    child: FilledButton(
                      key: const Key('activate-smart-journey'),
                      onPressed: preferences.hasInterests
                          ? () {
                              ref
                                  .read(demoControllerProvider.notifier)
                                  .activateSmartJourney(preferences);
                              Navigator.of(sheetContext).pop();
                              ScaffoldMessenger.of(context)
                                ..hideCurrentSnackBar()
                                ..showSnackBar(
                                  const SnackBar(
                                    content: Text(
                                      'Preferensi perjalanan berhasil disimpan.',
                                    ),
                                  ),
                                );
                            }
                          : null,
                      style: FilledButton.styleFrom(
                        backgroundColor: AppColors.kaiBlue,
                        foregroundColor: AppColors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                      ),
                      child: const Text('Simpan preferensi'),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    ),
  );
}

class _PreferenceTile extends StatelessWidget {
  const _PreferenceTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.selected,
    required this.onChanged,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final bool selected;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.white,
      child: InkWell(
        onTap: () => onChanged(!selected),
        borderRadius: BorderRadius.circular(10),
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 66),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 9),
            child: Row(
              children: [
                Icon(icon, color: AppColors.kaiBlue, size: 23),
                const SizedBox(width: 13),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: Theme.of(context).textTheme.titleSmall?.copyWith(
                          color: AppColors.navy,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        subtitle,
                        style: Theme.of(
                          context,
                        ).textTheme.bodySmall?.copyWith(color: _muted),
                      ),
                    ],
                  ),
                ),
                Checkbox(
                  value: selected,
                  onChanged: (value) => onChanged(value ?? false),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
