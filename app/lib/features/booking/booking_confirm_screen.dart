import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import '../../core/theme.dart';
import '../../core/models.dart';
import '../../core/providers/providers.dart';

class BookingConfirmScreen extends ConsumerStatefulWidget {
  final Item item;
  final DateTime startDate;
  final DateTime endDate;

  const BookingConfirmScreen({
    super.key,
    required this.item,
    required this.startDate,
    required this.endDate,
  });

  @override
  ConsumerState<BookingConfirmScreen> createState() => _BookingConfirmScreenState();
}

class _BookingConfirmScreenState extends ConsumerState<BookingConfirmScreen> {
  bool _isLoading = false;
  bool _confirmed = false;

  int get _days => widget.endDate.difference(widget.startDate).inDays + 1;
  double get _total => _days * widget.item.pricePerDay;

  Future<void> _book() async {
    setState(() => _isLoading = true);
    final repo = ref.read(bookingRepositoryProvider);
    await repo.createBooking(
      item: widget.item,
      startDate: widget.startDate,
      endDate: widget.endDate,
    );
    ref.read(bookingDraftProvider.notifier).clear();
    setState(() {
      _isLoading = false;
      _confirmed = true;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: _confirmed
          ? null
          : AppBar(
              title: const Text('Подтверждение'),
              leading: IconButton(
                icon: const Icon(Icons.arrow_back),
                onPressed: () => context.pop(),
              ),
            ),
      body: _confirmed ? _buildSuccess(context) : _buildConfirmForm(context),
    );
  }

  Widget _buildConfirmForm(BuildContext context) {
    final fmt = DateFormat('d MMM', 'ru');
    return Column(
      children: [
        Expanded(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildItemPreview(fmt),
                const SizedBox(height: 16),
                _buildTotalCard(),
                const SizedBox(height: 16),
                _buildInfoCard(),
              ],
            ),
          ),
        ),
        _buildBookButton(),
      ],
    );
  }

  Widget _buildItemPreview(DateFormat fmt) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.cardBorder),
      ),
      child: Row(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(10),
            child: Image.network(
              widget.item.imageUrls.first,
              width: 72,
              height: 72,
              fit: BoxFit.cover,
              errorBuilder: (_, __, ___) => Container(
                width: 72,
                height: 72,
                color: AppColors.surfaceVariant,
              ),
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  widget.item.title,
                  style: const TextStyle(
                    color: AppColors.textPrimary,
                    fontWeight: FontWeight.w600,
                    fontSize: 15,
                  ),
                ),
                const SizedBox(height: 4),
                Row(
                  children: [
                    const Icon(Icons.calendar_today_outlined,
                        color: AppColors.textSecondary, size: 13),
                    const SizedBox(width: 4),
                    Text(
                      '${fmt.format(widget.startDate)} – ${fmt.format(widget.endDate)}',
                      style: const TextStyle(color: AppColors.textSecondary, fontSize: 13),
                    ),
                  ],
                ),
                const SizedBox(height: 2),
                Text(
                  '${widget.item.pricePerDay.toInt()} ₽ / день',
                  style: const TextStyle(color: AppColors.textSecondary, fontSize: 13),
                ),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
            decoration: BoxDecoration(
              color: AppColors.primary.withValues(alpha: 0.15),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Text(
              '$_days дн.',
              style: const TextStyle(
                color: AppColors.primary,
                fontWeight: FontWeight.w600,
                fontSize: 13,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTotalCard() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.cardBorder),
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Icon(Icons.calendar_today_outlined,
                  color: AppColors.primary, size: 20),
              const SizedBox(width: 12),
              const Expanded(
                child: Text('Итого',
                    style: TextStyle(
                        color: AppColors.textPrimary,
                        fontWeight: FontWeight.bold,
                        fontSize: 18)),
              ),
              Text(
                '${_total.toInt()} ₽',
                style: const TextStyle(
                    color: AppColors.textPrimary,
                    fontWeight: FontWeight.bold,
                    fontSize: 18),
              ),
            ],
          ),
          if (widget.item.deposit != null) ...[
            const SizedBox(height: 8),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text('Залог (замораживается)',
                    style: TextStyle(color: AppColors.textSecondary, fontSize: 13)),
                Text(
                  '${widget.item.deposit!.toInt()} ₽',
                  style: const TextStyle(color: AppColors.textSecondary, fontSize: 13),
                ),
              ],
            ),
          ] else ...[
            const SizedBox(height: 8),
            const Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('Залог',
                    style: TextStyle(color: AppColors.textSecondary, fontSize: 13)),
                Text('Не требуется',
                    style: TextStyle(color: AppColors.success, fontSize: 13)),
              ],
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildInfoCard() {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.surfaceVariant,
        borderRadius: BorderRadius.circular(12),
      ),
      child: const Column(
        children: [
          _InfoRow(
            icon: Icons.verified_user_outlined,
            text: 'Верификация по номеру телефона',
          ),
          SizedBox(height: 10),
          _InfoRow(
            icon: Icons.lock_outline_rounded,
            text: 'Залог замораживается до возврата вещи',
          ),
          SizedBox(height: 10),
          _InfoRow(
            icon: Icons.handshake_outlined,
            text: 'Деньги владельцу — только после передачи обеими сторонами',
          ),
        ],
      ),
    );
  }

  Widget _buildBookButton() {
    return Container(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
      decoration: const BoxDecoration(
        color: AppColors.background,
        border: Border(top: BorderSide(color: AppColors.divider)),
      ),
      child: ElevatedButton(
        onPressed: _isLoading ? null : _book,
        child: _isLoading
            ? const SizedBox(
                height: 20,
                width: 20,
                child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2),
              )
            : Text('Забронировать · ${_total.toInt()} ₽'),
      ),
    );
  }

  Widget _buildSuccess(BuildContext context) {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 80,
              height: 80,
              decoration: const BoxDecoration(
                color: AppColors.primary,
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.check_rounded, color: Colors.white, size: 44),
            ),
            const SizedBox(height: 24),
            const Text(
              'Спасибо!',
              style: TextStyle(
                color: AppColors.textPrimary,
                fontSize: 28,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              'Ваше бронирование успешно создано.',
              style: TextStyle(color: AppColors.textSecondary, fontSize: 15),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 32),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: AppColors.cardBorder),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Что дальше?',
                    style: TextStyle(
                        color: AppColors.textPrimary,
                        fontWeight: FontWeight.w600,
                        fontSize: 15),
                  ),
                  const SizedBox(height: 14),
                  _NextStep(
                    number: '1',
                    icon: Icons.chat_bubble_outline_rounded,
                    title: 'Арендодатель свяжется с вами',
                    subtitle: 'Мы уведомим вас, когда он подтвердит бронирование.',
                  ),
                  const SizedBox(height: 12),
                  _NextStep(
                    number: '2',
                    icon: Icons.location_on_outlined,
                    title: 'Договоритесь о встрече',
                    subtitle: 'Обсудите удобное время и место получения.',
                  ),
                  const SizedBox(height: 12),
                  _NextStep(
                    number: '3',
                    icon: Icons.camera_alt_outlined,
                    title: 'Получите и пользуйтесь',
                    subtitle: 'Проверьте вещь и наслаждайтесь!',
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),
            ElevatedButton(
              onPressed: () => context.push('/bookings'),
              child: const Text('Перейти к моим бронированиям'),
            ),
            const SizedBox(height: 12),
            TextButton(
              onPressed: () => context.go('/home'),
              child: const Text(
                'На главную',
                style: TextStyle(color: AppColors.textSecondary),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  final IconData icon;
  final String text;
  const _InfoRow({required this.icon, required this.text});

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, color: AppColors.primary, size: 18),
        const SizedBox(width: 10),
        Expanded(
          child: Text(text,
              style: const TextStyle(color: AppColors.textSecondary, fontSize: 13)),
        ),
      ],
    );
  }
}

class _NextStep extends StatelessWidget {
  final String number;
  final IconData icon;
  final String title;
  final String subtitle;

  const _NextStep({
    required this.number,
    required this.icon,
    required this.title,
    required this.subtitle,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 28,
          height: 28,
          decoration: const BoxDecoration(
            color: AppColors.primary,
            shape: BoxShape.circle,
          ),
          child: Center(
            child: Text(number,
                style: const TextStyle(
                    color: Colors.white, fontWeight: FontWeight.bold, fontSize: 13)),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title,
                  style: const TextStyle(
                      color: AppColors.textPrimary,
                      fontWeight: FontWeight.w500,
                      fontSize: 14)),
              Text(subtitle,
                  style: const TextStyle(color: AppColors.textSecondary, fontSize: 12)),
            ],
          ),
        ),
        Icon(icon, color: AppColors.textMuted, size: 20),
      ],
    );
  }
}
