import 'package:flutter/material.dart';

import '../app/services.dart';
import '../domain/format.dart';
import '../domain/jerusalem_time.dart';
import '../domain/pricing_rules.dart';
import '../domain/reservation_rules.dart';
import '../l10n/l10n.dart';
import '../models/app_user.dart';
import '../models/catalog.dart';
import '../theme/app_colors.dart';
import '../widgets/catalog_builder.dart';
import '../widgets/messages.dart';
import '../widgets/primary_cta_button.dart';
import '../widgets/skeleton.dart';
import '../widgets/status_badge.dart';
import 'chat_screen.dart';
import 'reservation_confirm_screen.dart';

/// F4 + F7: the student picks the pickup day, the number of days (or the
/// return date) and how to pay, sees the live availability and the price,
/// and books. No maximum duration; the start is today or up to 14 days ahead.
class ReserveScreen extends StatefulWidget {
  const ReserveScreen({
    super.key,
    required this.user,
    required this.modelId,
    this.configName,
  });

  final AppUser user;
  final String modelId;

  /// Optional configuration chosen on the details page.
  final String? configName;

  @override
  State<ReserveScreen> createState() => _ReserveScreenState();
}

class _ReserveScreenState extends State<ReserveScreen> {
  late DateTime _start = ReservationRules.earliestStart(JerusalemTime.now());
  int _days = 7;
  PaymentMethod _method = PaymentMethod.cash;
  int _installments = 1;
  bool _busy = false;

  DateRange get _range => DateRange.ofDays(_start, _days);

  Future<void> _pickReturnDate() async {
    final first = _start;
    final picked = await showDatePicker(
      context: context,
      initialDate: ReservationRules.endDateFor(_start, _days),
      firstDate: first,
      lastDate: addDays(first, 730),
      helpText: context.l10n.returnDateLabel,
    );
    if (picked == null) return;
    setState(() {
      _days = ReservationRules.daysFor(_start, dayOf(picked));
      _fixInstallments();
    });
  }

  void _fixInstallments() {
    final max = PricingRules.maxInstallments(_days);
    if (_installments > max) _installments = max;
  }

  Future<void> _book(
      EquipmentModel model, List<EquipmentUnit> candidates) async {
    setState(() => _busy = true);
    try {
      final reservation = await Services.reservations.reserve(
        model: model,
        candidates: candidates,
        user: widget.user,
        start: _start,
        days: _days,
        method: _method,
        installments: _method == PaymentMethod.cash ? 1 : _installments,
      );
      if (!mounted) return;
      await Navigator.of(context).pushReplacement(MaterialPageRoute(
        builder: (_) => ReservationConfirmScreen(
            user: widget.user, reservationId: reservation.id, justBooked: true),
      ));
    } catch (e) {
      if (mounted) showMessage(context, friendlyError(context, e), error: true);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(context.l10n.reserveTitle),
        actions: [
          IconButton(
            key: const Key('reserve-chat'),
            tooltip: context.l10n.chatWithStaff,
            icon: const Icon(Icons.chat_bubble_outline_rounded),
            onPressed: () => Navigator.of(context).push(MaterialPageRoute(
                builder: (_) =>
                    ChatScreen(user: widget.user, studentUid: widget.user.uid))),
          ),
        ],
      ),
      body: CatalogBuilder(
        loading: const Padding(
          padding: EdgeInsets.all(20),
          child: SkeletonList(count: 4, itemHeight: 110),
        ),
        builder: (context, catalog) {
          final model = catalog.model(widget.modelId);
          if (model == null) {
            return EmptyState(
                icon: Icons.search_off_rounded,
                message: context.l10n.modelNotFound);
          }
          return _form(context, catalog, model);
        },
      ),
    );
  }

  List<EquipmentUnit> _candidates(Catalog catalog, EquipmentModel model) =>
      catalog
          .unitsOf(model.id)
          .where((u) =>
              u.isBookable &&
              (widget.configName == null ||
                  model.configurations.isEmpty ||
                  u.configName == widget.configName))
          .toList();

  int _freeUnits(List<EquipmentUnit> units, DateRange range, DateTime now) =>
      units
          .where((u) => ReservationRules.isUnitFree(
              bookings: u.bookings, range: range, now: now))
          .length;

  Widget _form(BuildContext context, Catalog catalog, EquipmentModel model) {
    final l = context.l10n;
    final lang = context.lang;
    final now = JerusalemTime.now();
    final units = _candidates(catalog, model);
    final free = _freeUnits(units, _range, now);
    final lastDay = ReservationRules.endDateFor(_start, _days);
    final maxInstallments = PricingRules.maxInstallments(_days);
    final hasPrice = model.hasPrice;
    final quote = hasPrice
        ? PricingRules.quote(
            dailyPrice: model.dailyPrice!,
            deviceValue: model.deviceValue!,
            days: _days,
            method: _method,
            installments: _method == PaymentMethod.cash
                ? 1
                : _installments.clamp(1, maxInstallments),
          )
        : null;
    final canBook = hasPrice && free > 0 && !_busy;

    return ListView(
      padding: EdgeInsetsDirectional.fromSTEB(
          20, 8, 20, MediaQuery.paddingOf(context).bottom + 28),
      children: [
        Text(model.name,
            style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w800)),
        const SizedBox(height: 2),
        Text(model.specs,
            style: const TextStyle(
                color: AppColors.muted, fontWeight: FontWeight.w600)),
        const SizedBox(height: 22),
        ReserveSection(l.pickupDayTitle),
        SizedBox(
          height: 78,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: ReservationRules.maxDaysAhead + 1,
            separatorBuilder: (_, __) => const SizedBox(width: 8),
            itemBuilder: (context, i) {
              final day = addDays(ReservationRules.earliestStart(now), i);
              final selected = day == _start;
              final freeThatDay =
                  _freeUnits(units, DateRange.ofDays(day, 1), now) > 0;
              return DayChip(
                weekday: formatWeekday(day, lang),
                number: '${day.day}',
                selected: selected,
                blocked: !freeThatDay,
                onTap: () => setState(() => _start = day),
              );
            },
          ),
        ),
        const SizedBox(height: 6),
        Text(l.pickupDeadlineNote(ReservationRules.pickupDeadlineHour),
            style: const TextStyle(
                color: AppColors.muted,
                fontSize: 12,
                fontWeight: FontWeight.w600)),
        const SizedBox(height: 22),
        ReserveSection(l.durationTitle),
        Row(
          children: [
            IconButton.filledTonal(
              onPressed: _days > 1
                  ? () => setState(() {
                        _days--;
                        _fixInstallments();
                      })
                  : null,
              icon: const Icon(Icons.remove_rounded),
              tooltip: l.fewerDays,
            ),
            Expanded(
              child: Text(l.daysCount(_days),
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                      fontSize: 20, fontWeight: FontWeight.w800)),
            ),
            IconButton.filledTonal(
              onPressed: () => setState(() => _days++),
              icon: const Icon(Icons.add_rounded),
              tooltip: l.moreDays,
            ),
          ],
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final n in const [1, 3, 7, 14, 30, 60])
              ChoiceChip(
                label: Text(l.daysCount(n)),
                selected: _days == n,
                onSelected: (_) => setState(() {
                  _days = n;
                  _fixInstallments();
                }),
              ),
            ActionChip(
              avatar: const Icon(Icons.event_rounded, size: 18),
              label: Text(l.pickReturnDate),
              onPressed: _pickReturnDate,
            ),
          ],
        ),
        const SizedBox(height: 10),
        ReserveInfoRow(
          icon: Icons.event_available_rounded,
          text: l.bookingSummaryDates(
              formatDayYear(_start, lang), formatDayYear(lastDay, lang)),
        ),
        const SizedBox(height: 14),
        Row(
          children: [
            StatusBadge(
              label: free > 0
                  ? l.unitsFreeOnDays(free, units.length)
                  : l.noUnitFreeOnDays,
              color: free > 0
                  ? (free <= 1 ? AppColors.lowStock : AppColors.available)
                  : AppColors.unavailable,
            ),
          ],
        ),
        if (free == 0)
          Padding(
            padding: const EdgeInsets.only(top: 8),
            child: Text(l.tryOtherDays,
                style: const TextStyle(
                    color: AppColors.muted, fontWeight: FontWeight.w600)),
          ),
        const SizedBox(height: 22),
        ReserveSection(l.paymentTitle),
        if (!hasPrice)
          ReserveInfoRow(icon: Icons.info_outline_rounded, text: l.errNoPrice)
        else ...[
          SegmentedButton<PaymentMethod>(
            segments: [
              ButtonSegment(
                  value: PaymentMethod.cash,
                  icon: const Icon(Icons.payments_outlined),
                  label: Text(l.payCash)),
              ButtonSegment(
                  value: PaymentMethod.visa,
                  icon: const Icon(Icons.credit_card_rounded),
                  label: Text(l.payVisa)),
            ],
            selected: {_method},
            onSelectionChanged: (s) => setState(() => _method = s.first),
          ),
          if (_method == PaymentMethod.visa) ...[
            const SizedBox(height: 14),
            DropdownButtonFormField<int>(
              key: ValueKey('inst-$maxInstallments'),
              initialValue: _installments.clamp(1, maxInstallments),
              decoration: InputDecoration(labelText: l.installmentsLabel),
              items: [
                for (var n = 1; n <= maxInstallments; n++)
                  DropdownMenuItem(
                      value: n, child: Text(l.installmentsCount(n))),
              ],
              onChanged: (v) => setState(() => _installments = v ?? 1),
            ),
            const SizedBox(height: 6),
            Text(l.installmentsRule(maxInstallments),
                style: const TextStyle(
                    color: AppColors.muted,
                    fontSize: 12,
                    fontWeight: FontWeight.w600)),
          ],
          const SizedBox(height: 16),
          _PriceCard(quote: quote!, model: model),
        ],
        const SizedBox(height: 22),
        PrimaryCtaButton(
          label: l.confirmBooking,
          icon: Icons.event_available_rounded,
          busy: _busy,
          onPressed: canBook ? () => _book(model, units) : null,
        ),
        const SizedBox(height: 10),
        Text(l.noCardNote,
            textAlign: TextAlign.center,
            style: const TextStyle(
                color: AppColors.muted,
                fontSize: 12,
                fontWeight: FontWeight.w600)),
      ],
    );
  }
}

class ReserveSection extends StatelessWidget {
  const ReserveSection(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(bottom: 10),
        child: Text(text,
            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
      );
}

class ReserveInfoRow extends StatelessWidget {
  const ReserveInfoRow({super.key, required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) => Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 20, color: AppColors.onTint),
          const SizedBox(width: 8),
          Expanded(
            child: Text(text,
                style:
                    const TextStyle(fontWeight: FontWeight.w700, height: 1.3)),
          ),
        ],
      );
}

class DayChip extends StatelessWidget {
  const DayChip({
    super.key,
    required this.weekday,
    required this.number,
    required this.selected,
    required this.blocked,
    required this.onTap,
  });

  final String weekday;
  final String number;
  final bool selected;
  final bool blocked;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final fg = selected
        ? Colors.white
        : blocked
            ? AppColors.unavailable
            : AppColors.ink;
    return Semantics(
      button: true,
      selected: selected,
      label: '$weekday $number',
      child: Material(
        color: selected ? AppColors.teal : AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: onTap,
          child: Container(
            width: 56,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                  color: selected
                      ? AppColors.teal
                      : blocked
                          ? AppColors.unavailable.withValues(alpha: 0.5)
                          : AppColors.outline),
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(weekday,
                    style: TextStyle(
                        color: fg, fontSize: 12, fontWeight: FontWeight.w700)),
                const SizedBox(height: 2),
                Text(number,
                    style: TextStyle(
                        color: fg,
                        fontSize: 20,
                        fontWeight: FontWeight.w800,
                        decoration:
                            blocked ? TextDecoration.lineThrough : null)),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _PriceCard extends StatelessWidget {
  const _PriceCard({required this.quote, required this.model});

  final PaymentQuote quote;
  final EquipmentModel model;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    Widget row(String label, String value, {bool bold = false}) => Padding(
          padding: const EdgeInsets.symmetric(vertical: 4),
          child: Row(
            children: [
              Expanded(
                  child: Text(label,
                      style: TextStyle(
                          fontWeight: bold ? FontWeight.w800 : FontWeight.w600,
                          color: bold ? AppColors.ink : AppColors.muted))),
              Text(value,
                  style: TextStyle(
                      fontWeight: bold ? FontWeight.w800 : FontWeight.w700,
                      fontSize: bold ? 17 : 14)),
            ],
          ),
        );
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.outline),
      ),
      child: Column(
        children: [
          row(l.priceRent(formatMoney(quote.dailyPrice), quote.days),
              formatMoney(quote.total)),
          row(l.priceDeposit, formatMoney(quote.deposit)),
          const Divider(height: 18),
          row(l.priceDueAtHandover, formatMoney(quote.dueAtHandover),
              bold: true),
          if (quote.installments > 1)
            row(l.priceLaterInstallments(quote.installments - 1),
                formatMoney(quote.dueLater)),
          const SizedBox(height: 4),
          Text(
              quote.method == PaymentMethod.cash
                  ? l.cashExplain
                  : l.visaExplain(quote.installments),
              style: const TextStyle(
                  color: AppColors.muted,
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  height: 1.35)),
        ],
      ),
    );
  }
}
