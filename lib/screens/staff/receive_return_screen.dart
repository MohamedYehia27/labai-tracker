import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../app/services.dart';
import '../../data/reservation_repository.dart';
import '../../domain/format.dart';
import '../../data/catalog_repository.dart';
import '../../domain/jerusalem_time.dart';
import '../../domain/pricing_rules.dart';
import '../../domain/reservation_rules.dart';
import '../../l10n/l10n.dart';
import '../../models/app_user.dart';
import '../../models/reservation.dart';
import '../../theme/app_colors.dart';
import '../../widgets/messages.dart';
import '../../widgets/primary_cta_button.dart';
import '../../widgets/skeleton.dart';
import '../../widgets/reservation_widgets.dart';
import '../../widgets/status_badge.dart';
import '../../models/item_component.dart';

/// Whole shekels typed by the staff, also with Arabic digits; 0 if empty.
int parseCharge(String text) => int.tryParse(westernDigits(text.trim())) ?? 0;

enum _Box { ok, check, missing }

/// Return check (dark screen). The student confirms each component and the
/// boxes on the preview follow: lime = found, yellow = reported as existing
/// damage (needs a staff check), red dashed = missing.
///
/// The photo + YOLO detection (FR-9 to FR-11) plugs in through
/// `ReturnDetector` in `data/return_detector.dart` in a later sprint; the
/// outcome rules (`LoanRules.evaluateReturn`) stay the same.
class ReceiveReturnScreen extends StatefulWidget {
  const ReceiveReturnScreen(
      {super.key, required this.user, required this.reservationId});

  final AppUser user;
  final String reservationId;

  @override
  State<ReceiveReturnScreen> createState() => _ReceiveReturnScreenState();
}

class _ReceiveReturnScreenState extends State<ReceiveReturnScreen> {
  final _damage = TextEditingController();
  final _note = TextEditingController();

  @override
  void dispose() {
    _damage.dispose();
    _note.dispose();
    super.dispose();
  }

  int get _damageCharge => parseCharge(_damage.text);

  late final Future<_ReturnData> _data = _load();
  final Set<String> _confirmed = {};
  bool _busy = false;

  Future<_ReturnData> _load() async {
    final reservation = await Services.reservations.get(widget.reservationId);
    if (reservation == null || !reservation.isActive) {
      throw ReservationException(reservation == null
          ? ReservationError.reservationNotFound
          : ReservationError.notActive);
    }
    final components = await componentsOf(reservation.modelId);
    final reported = await Services.damage
        .reportedComponents(reservationId: reservation.id);
    return _ReturnData(
        reservation: reservation, components: components, reported: reported);
  }

  _Box _state(_ReturnData data, String name) {
    if (!_confirmed.contains(name)) return _Box.missing;
    return data.reported.contains(name) ? _Box.check : _Box.ok;
  }

  /// Display names for component keys, in the current language.
  String _names(_ReturnData data, List<String> keys, String lang) => keys
      .map((k) => data.components
          .where((c) => c.name == k)
          .map((c) => c.labelFor(lang))
          .firstOrNull ?? k)
      .join(', ');

  Future<void> _submit(_ReturnData data) async {
    setState(() => _busy = true);
    try {
      final result = await Services.reservations.receiveReturn(
        reservationId: data.reservation.id,
        staffUid: widget.user.uid,
        expected: data.components,
        confirmed: _confirmed,
        reportedPreExisting: data.reported,
        damageCharge: _damageCharge,
        staffNote: _note.text,
      );
      final outcome = result.outcome;
      if (!mounted) return;
      await showDialog<void>(
        context: context,
        builder: (context) => AlertDialog(
          icon: Icon(
              outcome.complete
                  ? Icons.check_circle_outline_rounded
                  : Icons.info_outline_rounded,
              size: 40,
              color: AppColors.teal),
          title: Text(outcome.complete
              ? context.l10n.returnComplete
              : context.l10n.sentToReview),
          content: Text(
              '${outcome.complete ? context.l10n.returnCompleteBody : '${context.l10n.notConfirmed(_names(data, outcome.missing, context.lang))}\n${outcome.charged.isEmpty ? context.l10n.allReportedNote : context.l10n.staffWillDecide}'}\n\n'
              '${context.l10n.refundToStudent(formatMoney(result.settlement.refund))}'
              '${result.settlement.extraOwed > 0 ? '\n${context.l10n.extraOwedNote(formatMoney(result.settlement.extraOwed))}' : ''}'),
          actions: [
            FilledButton(
              onPressed: () => Navigator.of(context).pop(),
              child: Text(context.l10n.close),
            ),
          ],
        ),
      );
      if (mounted) Navigator.of(context).pop();
    } catch (e) {
      if (mounted) showMessage(context, friendlyError(context, e), error: true);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.ink,
      appBar: AppBar(
        foregroundColor: Colors.white,
        title: Text(context.l10n.aiReturnTitle,
            style: const TextStyle(
                color: Colors.white, fontWeight: FontWeight.w800)),
      ),
      body: FutureBuilder<_ReturnData>(
        future: _data,
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return EmptyState(
                icon: Icons.error_outline_rounded,
                message: friendlyError(context, snapshot.error!));
          }
          if (!snapshot.hasData) {
            return const Padding(
              padding: EdgeInsets.all(20),
              child: Column(
                children: [
                  SkeletonBox(height: 240, radius: 24),
                  SizedBox(height: 16),
                  SkeletonBox(height: 300, radius: 24),
                ],
              ),
            );
          }
          return _body(context, snapshot.data!);
        },
      ),
    );
  }

  Widget _body(BuildContext context, _ReturnData data) {
    final r = data.reservation;
    final l = context.l10n;
    final lang = context.lang;
    final comps = data.components;
    final found = comps.where((c) => _confirmed.contains(c.name)).length;
    final total = comps.length;
    final all = found == total;
    final title = all
        ? l.scoreAllSet
        : found / (total == 0 ? 1 : total) >= 0.75
            ? l.scoreAlmost
            : l.scoreMissing;
    final today = JerusalemTime.now();
    final late = ReservationRules.lateDays(r.endDate, dayOf(today));
    final settlement = PricingRules.settle(
        deposit: r.payment.depositAmount,
        dailyPrice: r.dailyPrice,
        lateDays: late,
        damageCharge: _damageCharge);

    return ListView(
      padding: EdgeInsetsDirectional.fromSTEB(
          20, 4, 20, MediaQuery.paddingOf(context).bottom + 24),
      children: [
        Text('${r.titleFor(lang)} · ${r.unitCode} · ${r.userName}',
            style: const TextStyle(
                color: Colors.white, fontSize: 18, fontWeight: FontWeight.w800)),
        const SizedBox(height: 2),
        Text(
            l.returnDueSummary(formatDayYear(r.endDate, lang)) +
                (late > 0 ? ' · ${l.lateDaysNote(late)}' : ''),
            style: const TextStyle(
                color: AppColors.aiMuted,
                fontWeight: FontWeight.w600,
                fontSize: 12)),
        const SizedBox(height: 16),
        Container(
          height: 250,
          decoration: BoxDecoration(
            color: AppColors.aiCard,
            borderRadius: BorderRadius.circular(24),
          ),
          clipBehavior: Clip.antiAlias,
          child: CustomPaint(
            painter: _DetectionPainter([
              for (final c in comps)
                (c.labelFor(lang), _state(data, c.name)),
            ], l.boxMissing, context.isRtl ? TextDirection.rtl : TextDirection.ltr),
            child: Align(
              alignment: AlignmentDirectional.topStart,
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                  decoration: BoxDecoration(
                    color: Colors.black.withValues(alpha: 0.35),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Text(l.manualCheckBadge,
                      style: const TextStyle(
                          color: Colors.white,
                          fontSize: 11,
                          fontWeight: FontWeight.w700)),
                ),
              ),
            ),
          ),
        ),
        const SizedBox(height: 16),
        Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(24),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  _ScoreRing(found: found, total: total),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(title,
                            style: const TextStyle(
                                fontSize: 22, fontWeight: FontWeight.w800)),
                        Text(
                            all
                                ? l.allConfirmed
                                : l.tickEach,
                            style: const TextStyle(
                                color: AppColors.muted,
                                fontWeight: FontWeight.w600,
                                height: 1.3)),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              for (final c in comps)
                _ComponentRow(
                  name: '${c.labelFor(lang)} × ${c.quantity}',
                  state: _state(data, c.name),
                  enabled: !_busy,
                  onTap: () => setState(() {
                    if (!_confirmed.remove(c.name)) _confirmed.add(c.name);
                  }),
                ),
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: AppColors.sand.withValues(alpha: 0.45),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Icon(Icons.info_outline_rounded, size: 20),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        l.graceInfo,
                        style: const TextStyle(
                            fontWeight: FontWeight.w600, fontSize: 13, height: 1.35),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(24),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(l.settlementTitle,
                  style: const TextStyle(
                      fontSize: 18, fontWeight: FontWeight.w800)),
              const SizedBox(height: 10),
              TextField(
                controller: _damage,
                keyboardType: TextInputType.number,
                inputFormatters: [
                  FilteringTextInputFormatter.allow(RegExp('[0-9٠-٩۰-۹]')),
                ],
                enabled: !_busy,
                onChanged: (_) => setState(() {}),
                decoration: InputDecoration(
                    labelText: l.damageChargeLabel, suffixText: '₪'),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: _note,
                enabled: !_busy,
                decoration: InputDecoration(labelText: l.staffNoteLabel),
              ),
              const SizedBox(height: 12),
              DetailRow(
                  icon: Icons.shield_outlined,
                  label: l.priceDeposit,
                  value: formatMoney(settlement.deposit)),
              DetailRow(
                  icon: Icons.schedule_rounded,
                  label: l.lateFeeLabel(late, formatMoney(r.dailyPrice)),
                  value: '− ${formatMoney(settlement.lateFee)}'),
              DetailRow(
                  icon: Icons.build_outlined,
                  label: l.damageChargeLabel,
                  value: '− ${formatMoney(settlement.damageCharge)}'),
              const Divider(height: 18),
              DetailRow(
                  icon: Icons.undo_rounded,
                  label: l.depositRefunded,
                  value: formatMoney(settlement.refund)),
              if (r.payment.unpaidRent > 0)
                Padding(
                  padding: const EdgeInsets.only(top: 8),
                  child: InfoBanner(
                      icon: Icons.account_balance_wallet_outlined,
                      text: l.unpaidRentNote(formatMoney(r.payment.unpaidRent))),
                ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        Row(
          children: [
            Expanded(
              child: OutlinedButton(
                style: OutlinedButton.styleFrom(
                  foregroundColor: AppColors.aiMuted,
                  minimumSize: const Size.fromHeight(58),
                  side: const BorderSide(color: AppColors.aiMuted),
                ),
                onPressed: _busy ? null : () => setState(_confirmed.clear),
                child: Text(l.resetChecks),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              flex: 2,
              child: PrimaryCtaButton(
                label: all ? l.confirmReturn : l.reportAndReturn,
                icon: Icons.assignment_return_outlined,
                busy: _busy,
                onPressed: () => _submit(data),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _ReturnData {
  const _ReturnData(
      {required this.reservation,
      required this.components,
      required this.reported});

  final Reservation reservation;
  final List<ItemComponent> components;
  final Set<String> reported;
}

class _ComponentRow extends StatelessWidget {
  const _ComponentRow({
    required this.name,
    required this.state,
    required this.enabled,
    required this.onTap,
  });

  final String name;
  final _Box state;
  final bool enabled;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final (label, color) = switch (state) {
      _Box.ok => (l.boxOk, AppColors.available),
      _Box.check => (l.boxNeedsCheck, AppColors.lowStock),
      _Box.missing => (l.boxMissing, AppColors.unavailable),
    };
    return Semantics(
      button: true,
      label: l.tapToChange(name, label),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: enabled ? onTap : null,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 48),
          child: Row(
            children: [
              Icon(
                  state == _Box.missing
                      ? Icons.radio_button_unchecked_rounded
                      : Icons.check_circle_rounded,
                  color: color),
              const SizedBox(width: 12),
              Expanded(
                child: Text(name,
                    style: const TextStyle(fontWeight: FontWeight.w700)),
              ),
              StatusBadge(label: label, color: color),
            ],
          ),
        ),
      ),
    );
  }
}

class _ScoreRing extends StatelessWidget {
  const _ScoreRing({required this.found, required this.total});

  final int found;
  final int total;

  @override
  Widget build(BuildContext context) {
    return SizedBox.square(
      dimension: 76,
      child: CustomPaint(
        painter: _RingPainter(total == 0 ? 0 : found / total),
        child: Center(
          child: Text('$found/$total',
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
        ),
      ),
    );
  }
}

class _RingPainter extends CustomPainter {
  _RingPainter(this.value);

  final double value;

  @override
  void paint(Canvas canvas, Size size) {
    const stroke = 9.0;
    final rect = Offset.zero & size;
    final arcRect = rect.deflate(stroke / 2);
    final track = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke
      ..color = AppColors.tint;
    final fill = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke
      ..strokeCap = StrokeCap.round
      ..color = AppColors.teal;
    canvas.drawArc(arcRect, 0, math.pi * 2, false, track);
    canvas.drawArc(arcRect, -math.pi / 2, math.pi * 2 * value, false, fill);
  }

  @override
  bool shouldRepaint(_RingPainter old) => old.value != value;
}

/// Draws one detection box per component on the preview card.
class _DetectionPainter extends CustomPainter {
  _DetectionPainter(this.boxes, this.missingText, this.textDirection);

  final List<(String, _Box)> boxes;
  final String missingText;
  final TextDirection textDirection;

  @override
  void paint(Canvas canvas, Size size) {
    final grid = Paint()
      ..color = Colors.white.withValues(alpha: 0.05)
      ..strokeWidth = 1;
    for (double x = 0; x < size.width; x += 28) {
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), grid);
    }
    for (double y = 0; y < size.height; y += 28) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), grid);
    }
    if (boxes.isEmpty) return;

    final cols = boxes.length <= 4 ? 2 : 3;
    final rows = (boxes.length / cols).ceil();
    const top = 54.0, pad = 14.0, gap = 10.0;
    final cellW = (size.width - pad * 2 - gap * (cols - 1)) / cols;
    final cellH = (size.height - top - pad - gap * (rows - 1)) / rows;

    for (var i = 0; i < boxes.length; i++) {
      final (label, state) = boxes[i];
      final col = i % cols, row = i ~/ cols;
      final rect = Rect.fromLTWH(
        pad + col * (cellW + gap),
        top + row * (cellH + gap),
        cellW,
        cellH,
      );
      final color = switch (state) {
        _Box.ok => AppColors.sand,
        _Box.check => AppColors.honey,
        _Box.missing => AppColors.aiMissing,
      };
      final paint = Paint()
        ..color = color
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.5;
      final rrect = RRect.fromRectAndRadius(rect, const Radius.circular(10));
      if (state == _Box.missing) {
        _dashed(canvas, rrect, paint);
      } else {
        canvas.drawRRect(rrect, paint);
      }
      canvas.drawRRect(
          rrect, Paint()..color = color.withValues(alpha: 0.10));

      final text = state == _Box.missing ? missingText : label;
      final tp = TextPainter(
        text: TextSpan(
          text: text,
          style: TextStyle(
              color: state == _Box.missing ? Colors.white : AppColors.ink,
              fontSize: 11,
              fontWeight: FontWeight.w700),
        ),
        maxLines: 1,
        ellipsis: '…',
        // The preview geometry is not mirrored (it stands for a photo); only
        // the label text follows the language.
        textDirection: textDirection,
      )..layout(maxWidth: math.max(10, cellW - 16));
      final tag = Rect.fromLTWH(
          rect.left, rect.top - 2, tp.width + 12, tp.height + 6);
      canvas.drawRRect(
          RRect.fromRectAndCorners(tag,
              topLeft: const Radius.circular(10),
              bottomRight: const Radius.circular(8)),
          Paint()
            ..color = state == _Box.missing
                ? AppColors.aiMissing
                : color);
      tp.paint(canvas, Offset(tag.left + 6, tag.top + 3));
    }
  }

  void _dashed(Canvas canvas, RRect rrect, Paint paint) {
    final path = Path()..addRRect(rrect);
    for (final metric in path.computeMetrics()) {
      var d = 0.0;
      while (d < metric.length) {
        canvas.drawPath(metric.extractPath(d, d + 7), paint);
        d += 13;
      }
    }
  }

  @override
  bool shouldRepaint(_DetectionPainter old) => true;
}
