import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import '../../core/theme.dart';
import '../../core/models.dart';
import '../../core/providers/providers.dart';

class ItemDetailScreen extends ConsumerStatefulWidget {
  final Item item;
  const ItemDetailScreen({super.key, required this.item});

  @override
  ConsumerState<ItemDetailScreen> createState() => _ItemDetailScreenState();
}

class _ItemDetailScreenState extends ConsumerState<ItemDetailScreen> {
  @override
  Widget build(BuildContext context) {
    final item = widget.item;
    final draft = ref.watch(bookingDraftProvider);

    return Scaffold(
      backgroundColor: AppColors.background,
      body: Stack(
        children: [
          CustomScrollView(
            slivers: [
              _buildImageSliver(item),
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 20, 20, 120),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildTitleSection(item),
                      const SizedBox(height: 20),
                      _buildOwnerSection(item),
                      const SizedBox(height: 20),
                      _buildCalendar(draft),
                      const SizedBox(height: 20),
                      _buildDepositInfo(item),
                    ],
                  ),
                ),
              ),
            ],
          ),
          _buildBottomBar(context, item, draft),
        ],
      ),
    );
  }

  Widget _buildImageSliver(Item item) {
    return SliverAppBar(
      expandedHeight: 300,
      backgroundColor: AppColors.background,
      pinned: true,
      leading: GestureDetector(
        onTap: () => context.pop(),
        child: Container(
          margin: const EdgeInsets.all(8),
          decoration: const BoxDecoration(color: Color(0x99000000), shape: BoxShape.circle),
          child: const Icon(Icons.arrow_back, color: Colors.white),
        ),
      ),
      actions: [
        Container(
          margin: const EdgeInsets.only(right: 8, top: 8, bottom: 8),
          decoration: const BoxDecoration(color: Color(0x99000000), shape: BoxShape.circle),
          child: IconButton(
            icon: const Icon(Icons.favorite_border, color: Colors.white, size: 20),
            onPressed: () {},
          ),
        ),
      ],
      flexibleSpace: FlexibleSpaceBar(
        background: Stack(
          children: [
            Image.network(
              item.imageUrls.first,
              width: double.infinity,
              height: 300,
              fit: BoxFit.cover,
              errorBuilder: (_, __, ___) => Container(
                color: AppColors.surfaceVariant,
                child: const Icon(Icons.image, color: AppColors.textMuted, size: 60),
              ),
            ),
            Positioned(
              bottom: 12,
              right: 12,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: Colors.black54,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  '1/${item.imageUrls.length}',
                  style: const TextStyle(color: Colors.white, fontSize: 12),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTitleSection(Item item) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          item.title,
          style: const TextStyle(
            color: AppColors.textPrimary,
            fontSize: 24,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            const Icon(Icons.star_rounded, color: AppColors.primary, size: 16),
            const SizedBox(width: 4),
            Text(
              '${item.rating} (${item.reviewCount} отзывов)',
              style: const TextStyle(color: AppColors.textSecondary, fontSize: 14),
            ),
          ],
        ),
        const SizedBox(height: 10),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
          decoration: BoxDecoration(
            color: AppColors.success.withValues(alpha: 0.15),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.verified, color: AppColors.success, size: 14),
              const SizedBox(width: 4),
              const Text(
                'Надёжный арендодатель',
                style: TextStyle(color: AppColors.success, fontSize: 12, fontWeight: FontWeight.w500),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            const Icon(Icons.location_on_outlined, color: AppColors.textSecondary, size: 14),
            const SizedBox(width: 4),
            Text(
              item.district,
              style: const TextStyle(color: AppColors.textSecondary, fontSize: 13),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildOwnerSection(Item item) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.cardBorder),
      ),
      child: Row(
        children: [
          CircleAvatar(
            radius: 24,
            backgroundImage: NetworkImage(item.ownerAvatar),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item.ownerName,
                  style: const TextStyle(
                    color: AppColors.textPrimary,
                    fontWeight: FontWeight.w600,
                    fontSize: 15,
                  ),
                ),
                Row(
                  children: [
                    const Icon(Icons.star_rounded, color: AppColors.primary, size: 13),
                    const SizedBox(width: 2),
                    Text(
                      '${item.rating} (${item.reviewCount})',
                      style: const TextStyle(color: AppColors.textSecondary, fontSize: 12),
                    ),
                  ],
                ),
                const Text(
                  '⏱ Отвечает за 15 мин',
                  style: TextStyle(color: AppColors.textMuted, fontSize: 11),
                ),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(color: AppColors.primary, width: 2),
            ),
            child: Column(
              children: [
                Text(
                  '${item.ownerTrustScore}',
                  style: const TextStyle(
                    color: AppColors.primary,
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                  ),
                ),
                const Text(
                  'Trust',
                  style: TextStyle(color: AppColors.textMuted, fontSize: 9),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCalendar(BookingDraft draft) {
    final days = List.generate(14, (i) => DateTime.now().add(Duration(days: i)));

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text(
              'Доступные даты',
              style: TextStyle(
                color: AppColors.textPrimary,
                fontSize: 16,
                fontWeight: FontWeight.w600,
              ),
            ),
            if (draft.startDate != null)
              GestureDetector(
                onTap: () => ref.read(bookingDraftProvider.notifier).clear(),
                child: const Text(
                  'Сбросить',
                  style: TextStyle(color: AppColors.textSecondary, fontSize: 13),
                ),
              ),
          ],
        ),
        const SizedBox(height: 12),
        SizedBox(
          height: 72,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: days.length,
            separatorBuilder: (_, __) => const SizedBox(width: 8),
            itemBuilder: (context, index) {
              final date = days[index];
              final isStart = draft.startDate != null &&
                  date.day == draft.startDate!.day &&
                  date.month == draft.startDate!.month;
              final isEnd = draft.endDate != null &&
                  date.day == draft.endDate!.day &&
                  date.month == draft.endDate!.month;
              final inRange = draft.startDate != null &&
                  draft.endDate != null &&
                  date.isAfter(draft.startDate!.subtract(const Duration(days: 1))) &&
                  date.isBefore(draft.endDate!.add(const Duration(days: 1)));

              return GestureDetector(
                onTap: () {
                  final notifier = ref.read(bookingDraftProvider.notifier);
                  if (draft.startDate == null || draft.endDate != null) {
                    notifier.setDates(date, date);
                  } else {
                    if (date.isBefore(draft.startDate!)) {
                      notifier.setDates(date, draft.startDate!);
                    } else {
                      notifier.setDates(draft.startDate!, date);
                    }
                  }
                },
                child: Container(
                  width: 52,
                  decoration: BoxDecoration(
                    color: (isStart || isEnd)
                        ? AppColors.primary
                        : inRange
                            ? AppColors.primary.withValues(alpha: 0.2)
                            : AppColors.surfaceVariant,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        DateFormat('EE', 'ru').format(date).toUpperCase(),
                        style: TextStyle(
                          color: (isStart || isEnd) ? Colors.white : AppColors.textMuted,
                          fontSize: 11,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '${date.day}',
                        style: TextStyle(
                          color: (isStart || isEnd) ? Colors.white : AppColors.textPrimary,
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
        if (draft.days > 0) ...[
          const SizedBox(height: 10),
          Text(
            'Выбрано: ${draft.days} дн. · Итого: ${(draft.days * widget.item.pricePerDay).toInt()} ₽',
            style: const TextStyle(color: AppColors.textSecondary, fontSize: 13),
          ),
        ],
      ],
    );
  }

  Widget _buildDepositInfo(Item item) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.surfaceVariant,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          const Icon(Icons.shield_outlined, color: AppColors.primary, size: 20),
          const SizedBox(width: 10),
          Expanded(
            child: item.deposit != null
                ? Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Залог ${item.deposit!.toInt()} ₽',
                        style: const TextStyle(
                          color: AppColors.textPrimary,
                          fontWeight: FontWeight.w500,
                          fontSize: 13,
                        ),
                      ),
                      const Text(
                        'Замораживается на время аренды, возвращается при возврате',
                        style: TextStyle(color: AppColors.textMuted, fontSize: 11),
                      ),
                    ],
                  )
                : const Text(
                    'Залог не требуется',
                    style: TextStyle(
                      color: AppColors.success,
                      fontWeight: FontWeight.w500,
                      fontSize: 13,
                    ),
                  ),
          ),
        ],
      ),
    );
  }

  Widget _buildBottomBar(BuildContext context, Item item, BookingDraft draft) {
    final canBook = draft.days > 0;
    return Positioned(
      left: 0,
      right: 0,
      bottom: 0,
      child: Container(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
        decoration: const BoxDecoration(
          color: AppColors.background,
          border: Border(top: BorderSide(color: AppColors.divider)),
        ),
        child: Row(
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  '${item.pricePerDay.toInt()} ₽ / день',
                  style: const TextStyle(
                    color: AppColors.textPrimary,
                    fontWeight: FontWeight.bold,
                    fontSize: 18,
                  ),
                ),
                Text(
                  item.deposit != null
                      ? 'Залог ${item.deposit!.toInt()} ₽'
                      : 'Залог не требуется',
                  style: TextStyle(
                    color: item.deposit != null ? AppColors.textSecondary : AppColors.success,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
            const SizedBox(width: 16),
            Expanded(
              child: ElevatedButton(
                onPressed: canBook
                    ? () => context.push('/booking/confirm', extra: {
                          'item': item,
                          'startDate': draft.startDate!,
                          'endDate': draft.endDate!,
                        })
                    : null,
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  disabledBackgroundColor: AppColors.surfaceVariant,
                  minimumSize: const Size(0, 52),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                ),
                child: Text(
                  canBook
                      ? 'Забронировать · ${(draft.days * item.pricePerDay).toInt()} ₽'
                      : 'Выберите даты',
                  style: const TextStyle(fontWeight: FontWeight.w600),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
