import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../app/services.dart';
import '../domain/format.dart';
import '../domain/loan_rules.dart';
import '../models/app_user.dart';
import '../models/item.dart';
import '../models/loan.dart';
import '../theme/app_colors.dart';
import '../widgets/messages.dart';
import '../widgets/primary_cta_button.dart';
import '../widgets/skeleton.dart';
import '../widgets/status_badge.dart';

enum _Box { ok, check, missing }

/// Return check (dark screen). The student confirms each component and the
/// boxes on the preview follow: lime = found, yellow = reported as existing
/// damage (needs a staff check), red dashed = missing.
///
/// The photo + YOLO detection (FR-9 to FR-11) plugs in through
/// `ReturnDetector` in `data/return_detector.dart` in a later sprint; the
/// outcome rules (`LoanRules.evaluateReturn`) stay the same.
class ReturnScreen extends StatefulWidget {
  const ReturnScreen({super.key, required this.user, required this.loan});

  final AppUser user;
  final Loan loan;

  @override
  State<ReturnScreen> createState() => _ReturnScreenState();
}

class _ReturnScreenState extends State<ReturnScreen> {
  late final Future<_ReturnData> _data = _load();
  final Set<String> _confirmed = {};
  bool _busy = false;

  Future<_ReturnData> _load() async {
    final item = await Services.items.watchItem(widget.loan.itemId).first;
    final reported = await Services.damage.reportedComponents(
      uid: widget.user.uid,
      loanId: widget.loan.id,
    );
    if (item == null) throw StateError('item missing');
    return _ReturnData(item: item, reported: reported);
  }

  _Box _state(_ReturnData data, String name) {
    if (!_confirmed.contains(name)) return _Box.missing;
    return data.reported.contains(name) ? _Box.check : _Box.ok;
  }

  Future<void> _submit(_ReturnData data) async {
    setState(() => _busy = true);
    try {
      final outcome = await Services.loans.returnItem(
        loan: widget.loan,
        expected: data.item.components,
        confirmed: _confirmed,
        reportedPreExisting: data.reported,
      );
      if (!mounted) return;
      await showDialog<void>(
        context: context,
        builder: (context) => AlertDialog(
          icon: Icon(
              outcome.complete
                  ? Icons.check_circle_outline_rounded
                  : Icons.info_outline_rounded,
              size: 40,
              color: AppColors.violet),
          title: Text(outcome.complete
              ? 'Return complete'
              : 'Sent to staff review'),
          content: Text(outcome.complete
              ? 'All components were confirmed. The loan is closed and the '
                  'item is available again.'
              : 'Components not confirmed: ${outcome.missing.join(', ')}.\n'
                  '${outcome.charged.isEmpty ? 'All of them were reported as existing damage, so they will not be charged to you.' : 'A staff member will check the item and decide.'}'),
          actions: [
            FilledButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('Close'),
            ),
          ],
        ),
      );
      if (mounted) Navigator.of(context).pop();
    } catch (e) {
      if (mounted) showMessage(context, friendlyError(e), error: true);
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
        title: const Text('AI return check',
            style: TextStyle(color: Colors.white, fontWeight: FontWeight.w800)),
      ),
      body: FutureBuilder<_ReturnData>(
        future: _data,
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return EmptyState(
                icon: Icons.error_outline_rounded,
                message: friendlyError(snapshot.error!));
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
    final loan = widget.loan;
    final comps = data.item.components;
    final found = comps.where((c) => _confirmed.contains(c.name)).length;
    final total = comps.length;
    final all = found == total;
    final title = all
        ? 'All set'
        : found / (total == 0 ? 1 : total) >= 0.75
            ? 'Almost there'
            : 'Items missing';
    final overdue = LoanRules.isOverdue(loan.dueAt, DateTime.now());

    return ListView(
      padding: EdgeInsets.fromLTRB(
          20, 4, 20, MediaQuery.paddingOf(context).bottom + 24),
      children: [
        Text('${loan.itemName} · ${loan.itemCode}',
            style: const TextStyle(
                color: Colors.white, fontSize: 18, fontWeight: FontWeight.w800)),
        const SizedBox(height: 2),
        Text(
            'Borrowed ${formatDateTime(loan.borrowedAt)} · '
            'due ${formatDateTime(loan.dueAt)}'
            '${overdue ? ' · overdue' : ''}',
            style: TextStyle(
                color: Colors.white.withValues(alpha: 0.78),
                fontWeight: FontWeight.w600,
                fontSize: 12)),
        const SizedBox(height: 16),
        Container(
          height: 250,
          decoration: BoxDecoration(
            color: const Color(0xFF2A2447),
            borderRadius: BorderRadius.circular(24),
          ),
          clipBehavior: Clip.antiAlias,
          child: CustomPaint(
            painter: _DetectionPainter([
              for (final c in comps) (c.name, _state(data, c.name)),
            ]),
            child: Align(
              alignment: Alignment.topLeft,
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                  decoration: BoxDecoration(
                    color: Colors.black.withValues(alpha: 0.35),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: const Text('Manual check · photo detection coming soon',
                      style: TextStyle(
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
                                ? 'Every component is confirmed.'
                                : 'Tick each component you are returning.',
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
                  name: '${c.name} × ${c.quantity}',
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
                  color: AppColors.lime.withValues(alpha: 0.45),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: const Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(Icons.info_outline_rounded, size: 20),
                    SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        'Anything you reported as existing damage within the '
                        '24-hour window is not charged to you.',
                        style: TextStyle(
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
        Row(
          children: [
            Expanded(
              child: OutlinedButton(
                style: OutlinedButton.styleFrom(
                  foregroundColor: Colors.white,
                  minimumSize: const Size.fromHeight(58),
                  side: BorderSide(color: Colors.white.withValues(alpha: 0.5)),
                ),
                onPressed: _busy ? null : () => setState(_confirmed.clear),
                child: const Text('Reset checks'),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              flex: 2,
              child: PrimaryCtaButton(
                label: all ? 'Confirm return' : 'Report & return',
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
  const _ReturnData({required this.item, required this.reported});

  final Item item;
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
    final (label, color) = switch (state) {
      _Box.ok => ('OK', AppColors.available),
      _Box.check => ('Needs check', AppColors.lowStock),
      _Box.missing => ('Missing', AppColors.unavailable),
    };
    return Semantics(
      button: true,
      label: '$name, $label. Tap to change.',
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
      ..color = AppColors.violetTint;
    final fill = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke
      ..strokeCap = StrokeCap.round
      ..color = AppColors.violet;
    canvas.drawArc(arcRect, 0, math.pi * 2, false, track);
    canvas.drawArc(arcRect, -math.pi / 2, math.pi * 2 * value, false, fill);
  }

  @override
  bool shouldRepaint(_RingPainter old) => old.value != value;
}

/// Draws one detection box per component on the preview card.
class _DetectionPainter extends CustomPainter {
  _DetectionPainter(this.boxes);

  final List<(String, _Box)> boxes;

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
        _Box.ok => AppColors.lime,
        _Box.check => AppColors.yellow,
        _Box.missing => const Color(0xFFFF6B5E),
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

      final text = state == _Box.missing ? 'Missing' : label;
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
        textDirection: TextDirection.ltr,
      )..layout(maxWidth: math.max(10, cellW - 16));
      final tag = Rect.fromLTWH(
          rect.left, rect.top - 2, tp.width + 12, tp.height + 6);
      canvas.drawRRect(
          RRect.fromRectAndCorners(tag,
              topLeft: const Radius.circular(10),
              bottomRight: const Radius.circular(8)),
          Paint()
            ..color = state == _Box.missing
                ? const Color(0xFFB02A1E)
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
