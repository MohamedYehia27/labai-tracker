import 'package:flutter/material.dart';
import 'package:mobile_scanner/mobile_scanner.dart';

import '../l10n/l10n.dart';
import '../theme/app_colors.dart';

/// S-5: camera QR scanner with manual code entry as a fallback
/// (no camera permission, damaged sticker, or an emulator without a camera).
/// Pops with the raw code text.
class ScanScreen extends StatefulWidget {
  const ScanScreen({super.key, this.title, this.hint});

  /// Optional texts for special scans (e.g. the staff scanning a device).
  final String? title;
  final String? hint;

  @override
  State<ScanScreen> createState() => _ScanScreenState();
}

class _ScanScreenState extends State<ScanScreen> {
  final MobileScannerController _controller = MobileScannerController(
    detectionSpeed: DetectionSpeed.noDuplicates,
  );
  bool _done = false;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _finish(String code) {
    if (!mounted || _done || code.trim().isEmpty) return;
    _done = true;
    Navigator.of(context).pop(code.trim());
  }

  void _onDetect(BarcodeCapture capture) {
    for (final barcode in capture.barcodes) {
      final value = barcode.rawValue;
      if (value != null && value.isNotEmpty) {
        _finish(value);
        return;
      }
    }
  }

  Future<void> _manualEntry() async {
    var typed = '';
    final code = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(context.l10n.enterCodeTitle),
        content: TextField(
          onChanged: (v) => typed = v,
          autofocus: true,
          textCapitalization: TextCapitalization.characters,
          textDirection: TextDirection.ltr,
          decoration: InputDecoration(
            labelText: context.l10n.itemCodeLabel,
            hintText: context.l10n.itemCodeHint,
          ),
          onSubmitted: (v) => Navigator.of(context).pop(v),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: Text(context.l10n.cancel),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(typed),
            child: Text(context.l10n.continueAction),
          ),
        ],
      ),
    );
    if (code != null) _finish(code);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(widget.title ?? context.l10n.scanCodeTitle)),
      body: Column(
        children: [
          Expanded(
            child: Stack(
              alignment: Alignment.center,
              children: [
                MobileScanner(controller: _controller, onDetect: _onDetect),
                Container(
                  width: 240,
                  height: 240,
                  decoration: BoxDecoration(
                    border: Border.all(color: AppColors.sand, width: 4),
                    borderRadius: BorderRadius.circular(24),
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                Text(widget.hint ?? context.l10n.pointCamera,
                    textAlign: TextAlign.center,
                    style: const TextStyle(fontWeight: FontWeight.w600)),
                const SizedBox(height: 8),
                OutlinedButton.icon(
                  onPressed: _manualEntry,
                  icon: const Icon(Icons.keyboard_alt_outlined),
                  label: Text(context.l10n.enterManually),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
