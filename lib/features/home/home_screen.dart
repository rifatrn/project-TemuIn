import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/constants/enums.dart';
import '../../core/theme/app_colors.dart';
import '../../core/widgets/app_widgets.dart';
import '../../core/widgets/cards.dart';
import '../../data/data_store.dart';
import '../../data/search_filter.dart';
import '../auth/auth_providers.dart';

Duration _d(int ms) => Duration(milliseconds: ms);

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(currentAppUserProvider).value;
    final uid = ref.watch(currentUserIdProvider);
    final store = ref.watch(dataStoreProvider);
    final preference = user?.preference ?? UserPreference.both;
    final name = ref.watch(currentUserNameProvider);
    final firstName = name.trim().split(' ').first;
    final unread = store.unreadCount(uid);

    final latest =
        store.latestReports().where((r) => r.isOpenForSearch).take(5).toList();
    final openCount = store.reports.where((r) => r.isOpenForSearch).length;
    final doneCount =
        store.reports.where((r) => r.status == ReportStatus.completed).length;

    final lostCard = _ShortcutCard(
      title: 'Kehilangan barang?',
      subtitle: 'Buat laporan barang hilang',
      icon: Icons.search_off_rounded,
      color: AppColors.seaBreeze,
      onTap: () => context.push('/new-report/lost'),
    );
    final foundCard = _ShortcutCard(
      title: 'Nemu barang?',
      subtitle: 'Laporkan barang temuan',
      icon: Icons.inventory_2_rounded,
      color: AppColors.creamGelato,
      onTap: () => context.push('/new-report/found'),
    );
    // Preferensi hanya mengubah urutan, bukan membatasi fitur.
    final first = preference == UserPreference.finding ? foundCard : lostCard;
    final second = preference == UserPreference.finding ? lostCard : foundCard;

    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            // ------------------------------------------------------ header
            FadeSlideIn(
              child: Row(
                children: [
                  const AppLogo(withWordmark: false, width: 52),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Halo, $firstName',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w800),
                        ),
                        const Text(
                          'Mau cari atau lapor apa hari ini?',
                          style: TextStyle(color: AppColors.inkSoft, fontSize: 13.5),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    tooltip: 'Notifikasi',
                    onPressed: () => context.push('/notifications'),
                    icon: Badge(
                      isLabelVisible: unread > 0,
                      label: Text('$unread'),
                      child: const Icon(Icons.notifications_rounded,
                          size: 28, color: AppColors.amalfiTile),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),

            FadeSlideIn(
              delay: _d(80),
              child: AppCard(
                onTap: () => context.go('/search'),
                child: const Row(
                  children: [
                    Icon(Icons.search_rounded, color: AppColors.inkSoft),
                    SizedBox(width: 12),
                    Text('Cari dompet, HP, kunci...',
                        style: TextStyle(color: AppColors.inkSoft)),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),

            FadeSlideIn(
              delay: _d(160),
              child: IntrinsicHeight(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Expanded(child: first),
                    const SizedBox(width: 12),
                    Expanded(child: second),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),

            FadeSlideIn(
              delay: _d(240),
              child: Row(
                children: [
                  Expanded(
                    child: _StatTile(
                      value: openCount,
                      label: 'Laporan aktif',
                      icon: Icons.campaign_rounded,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _StatTile(
                      value: doneCount,
                      label: 'Barang kembali',
                      icon: Icons.favorite_rounded,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 28),

            FadeSlideIn(
              delay: _d(320),
              child: const SectionTitle('Kategori'),
            ),
            FadeSlideIn(
              delay: _d(360),
              child: SizedBox(
                height: 100,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  itemCount: ItemCategory.values.length,
                  separatorBuilder: (_, __) => const SizedBox(width: 4),
                  itemBuilder: (context, i) => _CategoryTile(
                    ItemCategory.values[i],
                    onTap: () {
                      final filter = ref.read(searchFilterProvider.notifier);
                      filter.reset();
                      filter.setCategory(ItemCategory.values[i]);
                      context.go('/search');
                    },
                  ),
                ),
              ),
            ),
            const SizedBox(height: 20),

            FadeSlideIn(
              delay: _d(420),
              child: Row(
                children: [
                  const Expanded(
                    child: Text('Laporan terbaru',
                        style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
                  ),
                  TextButton(
                    onPressed: () {
                      ref.read(searchFilterProvider.notifier).reset();
                      context.go('/search');
                    },
                    child: const Text('Lihat semua'),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 8),
            if (latest.isEmpty)
              const AppCard(
                child: EmptyState(
                  icon: Icons.inbox_rounded,
                  title: 'Belum ada laporan',
                  message: 'Jadi yang pertama membuat laporan.',
                ),
              )
            else
              for (var i = 0; i < latest.length; i++)
                FadeSlideIn(
                  key: ValueKey(latest[i].id),
                  delay: _d(480 + 70 * i),
                  child: Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: ReportCard(
                      report: latest[i],
                      onTap: () => context.push('/reports/${latest[i].id}'),
                    ),
                  ),
                ),
          ],
        ),
      ),
    );
  }
}

class _ShortcutCard extends StatelessWidget {
  const _ShortcutCard({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.color,
    required this.onTap,
  });

  final String title;
  final String subtitle;
  final IconData icon;
  final Color color;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      color: color,
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 30, color: AppColors.ink),
          const SizedBox(height: 14),
          Text(title, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800)),
          const SizedBox(height: 4),
          Text(subtitle, style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w500)),
        ],
      ),
    );
  }
}

class _StatTile extends StatelessWidget {
  const _StatTile({required this.value, required this.label, required this.icon});

  final int value;
  final String label;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: AppColors.seaBreezeTint,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: AppColors.amalfiTile, size: 22),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                CountUp(
                  value: value,
                  style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w800),
                ),
                Text(label, style: const TextStyle(fontSize: 12, color: AppColors.inkSoft)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _CategoryTile extends StatelessWidget {
  const _CategoryTile(this.category, {required this.onTap});

  final ItemCategory category;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 84,
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 4),
          child: Column(
            children: [
              Container(
                width: 56,
                height: 56,
                decoration: BoxDecoration(
                  color: AppColors.seaBreezeTint,
                  borderRadius: BorderRadius.circular(18),
                ),
                child: Icon(category.icon, color: AppColors.amalfiTile),
              ),
              const SizedBox(height: 6),
              Text(
                category.label,
                textAlign: TextAlign.center,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
