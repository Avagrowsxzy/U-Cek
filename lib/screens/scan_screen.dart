import 'package:camera/camera.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';

import '../theme/icons.dart';
import '../utils/receipt_ocr.dart';
import '../utils/receipt_parser.dart';

class ReceiptResult {
  final String? imagePath;
  final String rawText;
  final ReceiptData data;

  const ReceiptResult({this.imagePath, required this.rawText, required this.data});
}

Future<ReceiptResult?> openScanFlow(BuildContext context) => Navigator.of(context).push<ReceiptResult>(
      MaterialPageRoute(builder: (_) => const ScanScreen()),
    );

/// Layar "Pindai struk": kamera dengan bingkai panduan, atau ambil dari galeri.
class ScanScreen extends StatefulWidget {
  const ScanScreen({super.key});

  @override
  State<ScanScreen> createState() => _ScanScreenState();
}

class _ScanScreenState extends State<ScanScreen> with WidgetsBindingObserver {
  CameraController? _cam;
  bool _busy = false;
  String? _error;
  bool _torch = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _initCamera();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _cam?.dispose();
    super.dispose();
  }

  Future<void> _initCamera() async {
    try {
      final cams = await availableCameras();
      if (cams.isEmpty) return;
      final back = cams.firstWhere(
        (c) => c.lensDirection == CameraLensDirection.back,
        orElse: () => cams.first,
      );
      final ctrl = CameraController(back, ResolutionPreset.high, enableAudio: false);
      await ctrl.initialize();
      if (!mounted) {
        await ctrl.dispose();
        return;
      }
      setState(() => _cam = ctrl);
    } catch (e) {
      debugPrint('camera: $e');
    }
  }

  Future<void> _process(String path) async {
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      final text = await ReceiptOcr.recognize(path);
      final data = parseReceipt(text);
      if (!mounted) return;
      if (text.trim().isEmpty) {
        setState(() {
          _busy = false;
          _error = 'Teks tidak terbaca. Coba potret ulang atau isi manual.';
        });
        return;
      }
      Navigator.of(context).pop(ReceiptResult(imagePath: path, rawText: text, data: data));
    } catch (e) {
      debugPrint('ocr: $e');
      if (mounted) {
        setState(() {
          _busy = false;
          _error = 'Teks tidak terbaca. Coba potret ulang atau isi manual.';
        });
      }
    }
  }

  Future<void> _shoot() async {
    if (_busy) return;
    HapticFeedback.mediumImpact();
    final cam = _cam;
    if (cam == null || !cam.value.isInitialized) {
      _gallery();
      return;
    }
    try {
      final file = await cam.takePicture();
      await _process(file.path);
    } catch (_) {
      setState(() => _error = 'Gagal mengambil foto. Coba galeri.');
    }
  }

  Future<void> _gallery() async {
    if (_busy) return;
    final picker = ImagePicker();
    final file = await picker.pickImage(source: ImageSource.gallery, imageQuality: 92);
    if (file == null) return;
    await _process(file.path);
  }

  @override
  Widget build(BuildContext context) {
    const bg = Color(0xFF0D1B1F);
    const amber = Color(0xFFE09F3E);
    const pale = Color(0xFFFFF3B0);
    final cam = _cam;
    final hasCam = cam != null && cam.value.isInitialized;

    return Scaffold(
      backgroundColor: bg,
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
              child: Row(
                children: [
                  SizedBox(
                    width: 44,
                    height: 44,
                    child: IconButton(
                      padding: EdgeInsets.zero,
                      onPressed: () => Navigator.of(context).pop(),
                      icon: const Text('×', style: TextStyle(color: Colors.white, fontSize: 28, height: 1)),
                    ),
                  ),
                  const Expanded(
                    child: Center(
                      child: Text('Pindai struk',
                          style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.w800)),
                    ),
                  ),
                  SizedBox(
                    width: 44,
                    height: 44,
                    child: IconButton(
                      padding: EdgeInsets.zero,
                      onPressed: hasCam
                          ? () async {
                              _torch = !_torch;
                              await cam.setFlashMode(_torch ? FlashMode.torch : FlashMode.off);
                              setState(() {});
                            }
                          : null,
                      icon: AppIcon('bolt', size: 24, color: hasCam ? Colors.white : Colors.white38),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 8),
            Expanded(
              child: SingleChildScrollView(
                child: Column(
                  children: [
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 40),
                      child: AspectRatio(
                        aspectRatio: 310 / 500,
                        child: Container(
                          decoration: BoxDecoration(
                            color: const Color(0xFF12262B),
                            borderRadius: BorderRadius.circular(24),
                            border: Border.all(color: amber, width: 3),
                          ),
                          clipBehavior: Clip.antiAlias,
                          child: Stack(
                            fit: StackFit.expand,
                            children: [
                              if (hasCam)
                                _CameraPreview(controller: cam)
                              else
                                Center(
                                  child: Container(
                                    width: 230,
                                    padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 20),
                                    transform: Matrix4.rotationZ(-2 * 3.14159265 / 180),
                                    color: const Color(0xFFFFFDF2),
                                    child: Column(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        const Text('WARUNG BU SARI',
                                            style: TextStyle(
                                                color: Color(0xFF26363A),
                                                fontWeight: FontWeight.w800,
                                                fontSize: 15)),
                                        const SizedBox(height: 10),
                                        const Text('23/12/2026 12:14',
                                            style: TextStyle(color: Color(0xFF26363A), fontSize: 12)),
                                        const _DashedDivider(),
                                        _receiptLine('Nasi ayam geprek', '18.000'),
                                        _receiptLine('Es teh manis', '5.000'),
                                        _receiptLine('Kerupuk', '2.000'),
                                        const _DashedDivider(),
                                        Row(
                                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                          children: const [
                                            Text('TOTAL',
                                                style: TextStyle(
                                                    color: Color(0xFF26363A),
                                                    fontWeight: FontWeight.w800,
                                                    fontSize: 14)),
                                            Text('25.000',
                                                style: TextStyle(
                                                    color: Color(0xFF26363A),
                                                    fontWeight: FontWeight.w800,
                                                    fontSize: 14)),
                                          ],
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              if (_busy)
                                Container(
                                  color: const Color(0xAA0D1B1F),
                                  child: const Center(child: CircularProgressIndicator(color: amber)),
                                ),
                            ],
                          ),
                        ),
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.fromLTRB(24, 18, 24, 0),
                      child: Text(
                        _error ?? 'Posisikan seluruh struk di dalam bingkai',
                        textAlign: TextAlign.center,
                        style: TextStyle(color: _error == null ? Colors.white : const Color(0xFFFFA585), fontSize: 13),
                      ),
                    ),
                    const SizedBox(height: 14),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        SizedBox(
                          width: 120,
                          child: Center(
                            child: OutlinedButton(
                              onPressed: _busy ? null : _gallery,
                              style: OutlinedButton.styleFrom(
                                foregroundColor: pale,
                                side: const BorderSide(color: pale, width: 1.5),
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                                minimumSize: const Size(68, 44),
                                padding: const EdgeInsets.symmetric(horizontal: 16),
                              ),
                              child: const Text('Galeri',
                                  style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700)),
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        GestureDetector(
                          onTap: _shoot,
                          child: Container(
                            width: 76,
                            height: 76,
                            decoration: BoxDecoration(
                              color: amber,
                              shape: BoxShape.circle,
                              border: Border.all(color: pale, width: 5),
                            ),
                          ),
                        ),
                        const SizedBox(width: 120 + 12),
                      ],
                    ),
                    const SizedBox(height: 16),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  static Widget _receiptLine(String a, String b) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 4),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(a, style: const TextStyle(color: Color(0xFF26363A), fontSize: 12)),
            Text(b, style: const TextStyle(color: Color(0xFF26363A), fontSize: 12)),
          ],
        ),
      );
}

class _DashedDivider extends StatelessWidget {
  const _DashedDivider();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: LayoutBuilder(
        builder: (context, c) => Row(
          children: [
            for (double x = 0; x < c.maxWidth; x += 7)
              Container(width: 4, height: 1, color: const Color(0xFF8A9896)),
          ],
        ),
      ),
    );
  }
}

class _CameraPreview extends StatelessWidget {
  final CameraController controller;
  const _CameraPreview({required this.controller});

  @override
  Widget build(BuildContext context) {
    final size = controller.value.previewSize;
    if (size == null) return const SizedBox();
    // Potong preview agar memenuhi bingkai (cover).
    return FittedBox(
      fit: BoxFit.cover,
      child: SizedBox(
        width: size.height,
        height: size.width,
        child: CameraPreview(controller),
      ),
    );
  }
}
