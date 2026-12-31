// Camera with two modes: food photo (FP-23) and barcode (FP-19, FP-20).
import 'dart:async';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:supabase_flutter/supabase_flutter.dart' show PostgrestException;

import '../common/app_scope.dart';
import '../common/messages.dart';
import '../data/tables.dart';
import '../premium/premium_page.dart';
import '../theme/app_theme.dart';
import '../theme/icons.dart';
import '../theme/layout.dart';
import 'entry_page.dart';
import 'estimate_page.dart';
import 'nutrition.dart';
import 'photo.dart';
import 'product_form_page.dart';
import 'product_repository.dart';

Future<void> openScanner(BuildContext context,
    {DateTime? day, Meal? meal, bool barcode = false, bool replace = false}) {
  final now = DateTime.now();
  final route = MaterialPageRoute<void>(
    fullscreenDialog: true,
    builder: (_) =>
        ScanPage(day: day ?? dayOnly(now), meal: meal ?? Meal.at(now), barcode: barcode),
  );
  final nav = Navigator.of(context);
  return replace ? nav.pushReplacement(route) : nav.push(route);
}

class ScanPage extends StatefulWidget {
  const ScanPage({super.key, required this.day, required this.meal, this.barcode = false});
  final DateTime day;
  final Meal meal;
  final bool barcode;

  @override
  State<ScanPage> createState() => _ScanPageState();
}

class _ScanPageState extends State<ScanPage> {
  final _repo = ProductRepository();
  final _note = TextEditingController();
  late bool _barcode = widget.barcode;
  bool _busy = false;
  Uint8List? _photo;
  MobileScannerController? _camera;

  @override
  void initState() {
    super.initState();
    if (_barcode) _startScanner();
  }

  void _startScanner() => _camera = MobileScannerController(
      formats: const [BarcodeFormat.ean13, BarcodeFormat.ean8, BarcodeFormat.upcA]);

  @override
  void dispose() {
    _camera?.dispose();
    _note.dispose();
    super.dispose();
  }

  void _setMode(bool barcode) {
    if (barcode == _barcode || _busy) return;
    final old = _camera;
    setState(() {
      _barcode = barcode;
      _camera = null;
      if (barcode) _startScanner();
    });
    unawaited(old?.dispose());
  }

  // ------------------------------------------------------------------ barcode

  Future<void> _onCode(String code) async {
    if (_busy) return;
    final l = context.l10n;
    if (!isValidBarcode(code)) {
      showSnack(context, l.errBarcode);
      return;
    }
    setState(() => _busy = true);
    final data = context.dataNow;
    final cached = data
        .rows(T.products)
        .where((r) => r['barcode'] == code)
        .map(Product.fromRow)
        .firstOrNull;
    try {
      final r = await _repo.byBarcode(code);
      if (!mounted) return;
      if (r.product != null) {
        await openProduct(context, r.product!, day: widget.day, meal: widget.meal, replace: true);
      } else {
        await openProductForm(context,
            day: widget.day,
            meal: widget.meal,
            initial: {...?r.partial, 'barcode': code},
            notice: l.msgBarcodeNotFound(code),
            replace: true);
      }
    } catch (e) {
      if (!mounted) return;
      if (cached != null) {
        await openProduct(context, cached, day: widget.day, meal: widget.meal, replace: true);
        return;
      }
      if (e is ScanException && e.problem == ScanProblem.notReady) {
        // The outside database can't be asked; the user can still add it.
        await openProductForm(context,
            day: widget.day,
            meal: widget.meal,
            initial: {'barcode': code},
            notice: l.msgBarcodeNotFound(code),
            replace: true);
        return;
      }
      showSnack(
          context,
          e is ScanException || e is TimeoutException || e is PostgrestException
              ? l.errServer
              : l.msgNeedsInternet);
      setState(() => _busy = false);
    }
  }

  Future<void> _typeCode() async {
    final code = await showDialog<String>(context: context, builder: (_) => const _CodeDialog());
    if (code != null && mounted) await _onCode(code);
  }

  // -------------------------------------------------------------------- photo

  Future<void> _pick(ImageSource source) async {
    final l = context.l10n;
    final language = Localizations.localeOf(context).languageCode;
    try {
      final file = await ImagePicker().pickImage(source: source);
      if (file == null || !mounted) return;
      setState(() => _busy = true);
      final jpeg = await preparePhoto(await file.readAsBytes());
      if (!mounted) return;
      if (jpeg == null) {
        _fail(l.errPhotoFormat);
        return;
      }
      setState(() => _photo = jpeg);
      final estimate = await _repo.recognise(jpeg, language, _note.text.trim());
      if (!mounted) return;
      await Navigator.of(context).pushReplacement(MaterialPageRoute<void>(
          builder: (_) => EstimatePage(
              estimate: estimate,
              photo: jpeg,
              day: widget.day,
              meal: widget.meal,
              repository: _repo)));
    } on ScanException catch (e) {
      if (e.problem == ScanProblem.limit) {
        _fail(null);
        if (mounted) showAiLimit(context, e.limit);
        return;
      }
      _fail(switch (e.problem) {
        ScanProblem.limit => l.errAiLimit('${e.limit ?? ''}'),
        ScanProblem.notRecognised => l.errNotRecognised,
        ScanProblem.notReady => l.aiNotReady,
        ScanProblem.server => l.errServer,
      });
    } on TimeoutException {
      _fail(l.errServer);
    } catch (e) {
      _fail('$e'.contains('camera_access') ? l.cameraDenied : l.msgNeedsInternet);
    }
  }

  void _fail(String? message) {
    if (!mounted) return;
    setState(() {
      _busy = false;
      _photo = null;
    });
    if (message != null) showSnack(context, message);
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return Theme(
      data: appTheme(Brightness.dark),
      child: Builder(
        builder: (context) => Scaffold(
          backgroundColor: Colors.black,
          appBar: AppBar(
            backgroundColor: Colors.black,
            leading: const CloseButton(),
            title: FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(_barcode ? l.scanTitleBarcode : l.scanTitleFood)),
            actions: [
              if (_barcode)
                IconButton(
                  tooltip: l.flash,
                  icon: const Icon(Icons.flashlight_on_outlined),
                  onPressed: () => _camera?.toggleTorch(),
                ),
            ],
          ),
          body: SafeArea(
            child: Column(children: [
              Expanded(child: _barcode ? _scanner(context) : _photoView(context)),
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 12),
                child: SegmentedButton<bool>(
                  showSelectedIcon: false,
                  expandedInsets: EdgeInsets.zero,
                  segments: [
                    ButtonSegment(value: false, label: Text(l.scanFood)),
                    ButtonSegment(value: true, label: Text(l.barcode)),
                  ],
                  selected: {_barcode},
                  onSelectionChanged: (s) => _setMode(s.first),
                ),
              ),
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: _barcode
                    ? TextButton(onPressed: _busy ? null : _typeCode, child: Text(l.enterBarcode))
                    : TextButton(
                        onPressed: _busy ? null : () => _pick(ImageSource.gallery),
                        child: Text(l.fromGallery)),
              ),
            ]),
          ),
        ),
      ),
    );
  }

  Widget _scanner(BuildContext context) {
    final l = context.l10n;
    return Stack(fit: StackFit.expand, children: [
      MobileScanner(
        controller: _camera!,
        onDetect: (capture) {
          final code = capture.barcodes.firstOrNull?.rawValue;
          if (code != null) _onCode(code);
        },
        errorBuilder: (context, error) => _Denied(message: l.cameraDenied),
      ),
      IgnorePointer(
        child: Center(
          child: Container(
            width: 280,
            height: 150,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: Colors.white, width: 2),
            ),
          ),
        ),
      ),
      if (_busy) const _Working(),
    ]);
  }

  Widget _photoView(BuildContext context) {
    final l = context.l10n;
    return Stack(fit: StackFit.expand, children: [
      if (_photo != null) Image.memory(_photo!, fit: BoxFit.cover),
      if (_busy)
        _Working(text: l.recognising)
      else
        Center(
          child: SingleChildScrollView(
            padding: pagePadding(context, top: 16, bottom: 16),
            child: Column(mainAxisSize: MainAxisSize.min, children: [
          Semantics(
            button: true,
            label: l.takePhoto,
            child: Material(
              color: context.colors.plate,
              shape: const CircleBorder(),
              clipBehavior: Clip.antiAlias,
              child: InkWell(
                onTap: () => _pick(ImageSource.camera),
                child: Container(
                  width: 148,
                  height: 148,
                  margin: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(color: Colors.white54, width: 2),
                  ),
                  child: const Center(
                      child: GlyphIcon(Glyph.camera, color: Colors.white, size: 56)),
                ),
              ),
            ),
          ),
          const SizedBox(height: 24),
          TextField(
            controller: _note,
            maxLength: 150,
            decoration: InputDecoration(
                labelText: l.photoNote, hintText: l.photoNoteHint, counterText: ''),
          ),
        ])),
        ),
    ]);
  }
}

class _Working extends StatelessWidget {
  const _Working({this.text});
  final String? text;

  @override
  Widget build(BuildContext context) => ColoredBox(
        color: Colors.black54,
        child: Center(
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            const CircularProgressIndicator(color: Colors.white),
            if (text != null)
              Padding(
                padding: const EdgeInsets.only(top: 16),
                child: Text(text!, style: context.text.titleMedium?.copyWith(color: Colors.white)),
              ),
          ]),
        ),
      );
}

class _Denied extends StatelessWidget {
  const _Denied({required this.message});
  final String message;

  @override
  Widget build(BuildContext context) => ColoredBox(
        color: context.colors.bg,
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(mainAxisSize: MainAxisSize.min, children: [
              Text(message, textAlign: TextAlign.center, style: context.text.bodyLarge),
              const SizedBox(height: 12),
              OutlinedButton(onPressed: openAppSettings, child: Text(context.l10n.openSettings)),
            ]),
          ),
        ),
      );
}

class _CodeDialog extends StatefulWidget {
  const _CodeDialog();

  @override
  State<_CodeDialog> createState() => _CodeDialogState();
}

class _CodeDialogState extends State<_CodeDialog> {
  final _code = TextEditingController();
  String? _error;

  @override
  void dispose() {
    _code.dispose();
    super.dispose();
  }

  void _ok() {
    final code = _code.text.trim();
    if (isValidBarcode(code)) {
      Navigator.pop(context, code);
    } else {
      setState(() => _error = context.l10n.errBarcode);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return AlertDialog(
      title: Text(l.enterBarcode),
      content: TextField(
        controller: _code,
        autofocus: true,
        keyboardType: TextInputType.number,
        maxLength: 13,
        decoration: InputDecoration(labelText: l.barcode, errorText: _error),
        onSubmitted: (_) => _ok(),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: Text(l.cancel)),
        FilledButton(onPressed: _ok, child: Text(l.searchProducts)),
      ],
    );
  }
}
