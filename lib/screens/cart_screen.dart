import 'package:flutter/material.dart';

import '../app/services.dart';
import '../domain/cart_rules.dart';
import '../domain/format.dart';
import '../domain/jerusalem_time.dart';
import '../domain/pricing_rules.dart';
import '../domain/reservation_rules.dart';
import '../l10n/l10n.dart';
import '../models/app_user.dart';
import '../models/catalog.dart';
import '../models/enums.dart';
import '../models/reservation.dart';
import '../theme/app_colors.dart';
import '../widgets/catalog_builder.dart';
import '../widgets/messages.dart';
import '../widgets/primary_cta_button.dart';
import '../widgets/reservation_widgets.dart';
import '../widgets/skeleton.dart';
import 'group_confirm_screen.dart';
import 'reserve_screen.dart';

/// F10: the booking basket. One pickup day and one duration for all devices;
/// every device shows its own availability on those days, its rent and its
/// deposit; one grand total; one confirmation books everything or nothing.
class CartScreen extends StatefulWidget {
  const CartScreen({super.key, required this.user});

  final AppUser user;

  @override
  State<CartScreen> createState() => _CartScreenState();
}

class _CartScreenState extends State<CartScreen> {
  late DateTime _start = ReservationRules.earliestStart(JerusalemTime.now());
  int _days = 7;
  PaymentMethod _method = PaymentMethod.cash;
  int _installments = 1;
  bool _busy = false;

  late final Stream<List<Reservation>> _mine =
      Services.reservations.watchMine(widget.user.uid);

  DateRange get _range => DateRange.ofDays(_start, _days);

  void _fixInstallments() {
    final max = PricingRules.maxInstallments(_days);
    if (_installments > max) _installments = max;
  }

  Future<void> _pickReturnDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: ReservationRules.endDateFor(_start, _days),
      firstDate: _start,
      lastDate: addDays(_start, 730),
      helpText: context.l10n.returnDateLabel,
    );
    if (picked == null) return;
    setState(() {
      _days = ReservationRules.daysFor(_start, dayOf(picked));
      _fixInstallments();
    });
  }

  Future<void> _confirm(
      List<({EquipmentModel model, List<EquipmentUnit> candidates})>
          lines) async {
    setState(() => _busy = true);
    try {
      final groupId = await Services.reservations.reserveGroup(
        lines: lines,
        user: widget.user,
        start: _start,
        days: _days,
        method: _method,
        installments: _method == PaymentMethod.cash ? 1 : _installments,
      );
      await Services.cart.clear();
      if (!mounted) return;
      await Navigator.of(context).pushReplacement(MaterialPageRoute(
        builder: (_) => GroupConfirmScreen(
            user: widget.user, groupId: groupId, justBooked: true),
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
      appBar: AppBar(title: Text(context.l10n.cartTitle)),
      body: ListenableBuilder(
        listenable: Services.cart,
        builder: (context, _) {
          if (Services.cart.items.isEmpty) {
            return EmptyState(
                icon: Icons.shopping_basket_outlined,
                message:
                    '${context.l10n.cartEmptyTitle}\n${context.l10n.cartEmptyHint}');
          }
          return CatalogBuilder(
            loading: const Padding(
              padding: EdgeInsets.all(20),
              child: SkeletonList(count: 3, itemHeight: 110),
            ),
            builder: _content,
          );
        },
      ),
    );
  }

  Widget _content(BuildContext context, Catalog catalog) {
    final l = context.l10n;
    final lang = context.lang;
    final now = JerusalemTime.now();
    final items = Services.cart.items;
    final maxInstallments = PricingRules.maxInstallments(_days);
    final installments = _method == PaymentMethod.cash
        ? 1
        : _installments.clamp(1, maxInstallments);

    // Per line: the model, its candidate units, price quote.
    final models = [for (final i in items) catalog.model(i.modelId)];
    final cartLines = [
      for (var i = 0; i < items.length; i++)
        CartLine(
          item: items[i],
          candidates: models[i] == null
              ? const []
              : CartRules.candidatesFor(catalog, models[i]!, items[i]),
        ),
    ];
    List<String?> allocationFor(DateRange range) =>
        CartRules.allocate(lines: cartLines, range: range, now: now);
    final allocation = allocationFor(_range);
    final quotes = [
      for (final m in models)
        if (m != null && m.hasPrice)
          PricingRules.quote(
            dailyPrice: m.dailyPrice!,
            deviceValue: m.deviceValue!,
            days: _days,
            method: _method,
            installments: installments,
          )
        else
          null,
    ];

    final anyUnavailable = allocation.any((u) => u == null);
    final anyNoPrice = quotes.any((q) => q == null);
    final totalRent = quotes.fold<int>(0, (s, q) => s + (q?.total ?? 0));
    final totalDeposit = quotes.fold<int>(0, (s, q) => s + (q?.deposit ?? 0));
    final dueNow = quotes.fold<int>(0, (s, q) => s + (q?.dueAtHandover ?? 0));

    return StreamBuilder<List<Reservation>>(
      stream: _mine,
      builder: (context, snapshot) {
        final open = (snapshot.data ?? const <Reservation>[])
            .where((r) => r.status.isOpen && !r.isExpiredAt(now))
            .toList();
        final overdue = open.any((r) => r.isOverdueAt(now));
        final limitOk = CartRules.fitsOpenLimit(
            openCount: open.length, items: items.length);
        final canConfirm = !_busy &&
            snapshot.hasData &&
            !anyUnavailable &&
            !anyNoPrice &&
            limitOk &&
            !overdue;
        final String? why = anyUnavailable
            ? l.cartBlockedUnavailable
            : anyNoPrice
                ? l.cartNoPrice
                : overdue
                    ? l.errHasOverdue
                    : !limitOk
                        ? l.cartBlockedLimit(
                            open.length, items.length, CartRules.maxItems)
                        : null;

        return ListView(
          padding: EdgeInsetsDirectional.fromSTEB(
              20, 8, 20, MediaQuery.paddingOf(context).bottom + 28),
          children: [
            ReserveInfoRow(
                icon: Icons.info_outline_rounded, text: l.cartSameDatesNote),
            const SizedBox(height: 18),
            ReserveSection(l.pickupDayTitle),
            SizedBox(
              height: 78,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: ReservationRules.maxDaysAhead + 1,
                separatorBuilder: (_, __) => const SizedBox(width: 8),
                itemBuilder: (context, i) {
                  final day = addDays(ReservationRules.earliestStart(now), i);
                  final okThatDay = !allocationFor(DateRange.ofDays(day, 1))
                      .any((u) => u == null);
                  return DayChip(
                    weekday: formatWeekday(day, lang),
                    number: '${day.day}',
                    selected: day == _start,
                    blocked: !okThatDay,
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
            const SizedBox(height: 20),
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
                for (final n in const [1, 3, 7, 14, 30])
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
                  formatDayYear(_start, lang),
                  formatDayYear(
                      ReservationRules.endDateFor(_start, _days), lang)),
            ),
            const SizedBox(height: 22),
            ReserveSection(l.cartDevicesHeading(items.length)),
            for (var i = 0; i < items.length; i++)
              Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: _DeviceRow(
                  index: i,
                  name: models[i]?.name ?? items[i].modelId,
                  detail: items[i].configName ?? models[i]?.specs ?? '',
                  available: allocation[i] != null,
                  cost: quotes[i] == null
                      ? null
                      : l.cartDeviceCost(formatMoney(quotes[i]!.total),
                          formatMoney(quotes[i]!.deposit)),
                  onRemove: _busy ? null : () => Services.cart.removeAt(i),
                ),
              ),
            const SizedBox(height: 12),
            ReserveSection(l.paymentTitle),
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
                initialValue: installments,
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
            _TotalsCard(
              rent: totalRent,
              deposit: totalDeposit,
              dueNow: dueNow,
            ),
            const SizedBox(height: 18),
            if (why != null) ...[
              InfoBanner(icon: Icons.block_rounded, text: why),
              const SizedBox(height: 12),
            ],
            PrimaryCtaButton(
              label: l.cartConfirmAction(items.length),
              icon: Icons.event_available_rounded,
              busy: _busy,
              onPressed: canConfirm
                  ? () => _confirm([
                        for (var i = 0; i < items.length; i++)
                          (
                            model: models[i]!,
                            candidates: cartLines[i].candidates,
                          ),
                      ])
                  : null,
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
      },
    );
  }
}

class _DeviceRow extends StatelessWidget {
  const _DeviceRow({
    required this.index,
    required this.name,
    required this.detail,
    required this.available,
    required this.cost,
    required this.onRemove,
  });

  final int index;
  final String name;
  final String detail;
  final bool available;
  final String? cost;
  final VoidCallback? onRemove;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final color = available ? AppColors.available : AppColors.unavailable;
    return Container(
      key: Key('cart-line-$index'),
      padding: const EdgeInsets.fromLTRB(14, 12, 6, 12),
      decoration: BoxDecoration(
        color: available
            ? AppColors.surface
            : AppColors.unavailable.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
            color: available
                ? AppColors.outline
                : AppColors.unavailable.withValues(alpha: 0.7),
            width: available ? 1 : 1.5),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(name,
                    style: const TextStyle(
                        fontWeight: FontWeight.w800, fontSize: 16)),
                if (detail.isNotEmpty)
                  Text(detail,
                      style: const TextStyle(
                          color: AppColors.muted,
                          fontSize: 12,
                          fontWeight: FontWeight.w600)),
                const SizedBox(height: 6),
                Row(
                  children: [
                    Icon(
                        available
                            ? Icons.check_circle_outline_rounded
                            : Icons.cancel_outlined,
                        size: 16,
                        color: color),
                    const SizedBox(width: 6),
                    Flexible(
                      child: Text(
                          available ? l.cartAvailable : l.cartUnavailable,
                          style: TextStyle(
                              color: color,
                              fontWeight: FontWeight.w800,
                              fontSize: 12)),
                    ),
                  ],
                ),
                if (cost != null)
                  Padding(
                    padding: const EdgeInsets.only(top: 4),
                    child: Text(cost!,
                        style: const TextStyle(
                            fontWeight: FontWeight.w700, fontSize: 13)),
                  ),
              ],
            ),
          ),
          IconButton(
            key: Key('cart-remove-$index'),
            tooltip: l.cartRemoveTooltip,
            onPressed: onRemove,
            icon: const Icon(Icons.delete_outline_rounded),
            color: AppColors.unavailable,
          ),
        ],
      ),
    );
  }
}

class _TotalsCard extends StatelessWidget {
  const _TotalsCard(
      {required this.rent, required this.deposit, required this.dueNow});

  final int rent;
  final int deposit;
  final int dueNow;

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
      key: const Key('cart-totals'),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.outline),
      ),
      child: Column(
        children: [
          row(l.cartTotalRent, formatMoney(rent)),
          row(l.cartTotalDeposit, formatMoney(deposit)),
          const Divider(height: 18),
          row(l.cartGrandTotal, formatMoney(rent + deposit), bold: true),
          row(l.priceDueAtHandover, formatMoney(dueNow)),
        ],
      ),
    );
  }
}
