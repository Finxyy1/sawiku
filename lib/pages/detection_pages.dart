import 'dart:io';
import 'dart:math';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:image/image.dart' as img;
import 'package:tflite_flutter/tflite_flutter.dart';

class DetectionPage extends StatefulWidget {
  const DetectionPage({super.key});

  @override
  State<DetectionPage> createState() => _DetectionPageState();
}

class _DetectionPageState extends State<DetectionPage>
    with SingleTickerProviderStateMixin {
  Interpreter? _interpreter;
  File? _image;

  List<Detection> detections = [];
  List<String> labels = [];
  bool _isLoading = false;

  final int inputSize = 640;
  final int numClasses = 3;
  final double confThreshold = 0.1;
  final double iouThreshold = 0.1;

  int originalWidth = 0;
  int originalHeight = 0;

  late AnimationController _animController;
  late Animation<double> _fadeAnim;

  // Warna per kelas deteksi
  static const List<Color> _classColors = [
    Color(0xFFEF473A),
    Color(0xFFF9A825),
    Color(0xFF38EF7D),
  ];

  @override
  void initState() {
    super.initState();
    _animController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    );
    _fadeAnim = CurvedAnimation(parent: _animController, curve: Curves.easeOut);
    loadModel();
  }

  @override
  void dispose() {
    _animController.dispose();
    _interpreter?.close();
    super.dispose();
  }

  Future<void> loadModel() async {
    _interpreter = await Interpreter.fromAsset('assets/best_float32.tflite');
    await loadLabels();
  }

  Future<void> loadLabels() async {
    final data =
        await DefaultAssetBundle.of(context).loadString("assets/labels.txt");
    labels = data.split('\n').where((e) => e.trim().isNotEmpty).toList();
  }

  Future<void> pickImage(ImageSource source) async {
    final picker = ImagePicker();
    final XFile? picked = await picker.pickImage(
      source: source,
      maxWidth: 1280,
      maxHeight: 1280,
      imageQuality: 85,
      preferredCameraDevice: CameraDevice.rear,
    );

    if (picked != null) {
      setState(() {
        _image = File(picked.path);
        detections = [];
        _isLoading = true;
      });

      _animController.reset();

      img.Image decoded = img.decodeImage(_image!.readAsBytesSync())!;
      originalWidth = decoded.width;
      originalHeight = decoded.height;

      await Future.delayed(const Duration(milliseconds: 100));
      runModel(_image!);
    }
  }

  Float32List preprocess(File imageFile) {
    img.Image image = img.decodeImage(imageFile.readAsBytesSync())!;
    img.Image resized =
        img.copyResize(image, width: inputSize, height: inputSize);
    var input = Float32List(1 * inputSize * inputSize * 3);
    int index = 0;
    for (int y = 0; y < inputSize; y++) {
      for (int x = 0; x < inputSize; x++) {
        final pixel = resized.getPixel(x, y);
        input[index++] = pixel.r / 255.0;
        input[index++] = pixel.g / 255.0;
        input[index++] = pixel.b / 255.0;
      }
    }
    return input;
  }

  void runModel(File imageFile) {
    if (_interpreter == null) return;

    var input = preprocess(imageFile);
    var output = List.generate(
      1,
      (_) => List.generate(7, (_) => List.filled(8400, 0.0)),
    );

    _interpreter!.run(input.reshape([1, 640, 640, 3]), output);

    List<Detection> results = [];
    const double thresh = 0.01;

    for (int i = 0; i < 8400; i++) {
      double maxScore = 0;
      int classIndex = -1;
      for (int c = 0; c < numClasses; c++) {
        double classScore = output[0][4 + c][i];
        if (classScore > maxScore) {
          maxScore = classScore;
          classIndex = c;
        }
      }
      if (maxScore > thresh) {
        double x = output[0][0][i] * originalWidth;
        double y = output[0][1][i] * originalHeight;
        double w = output[0][2][i] * originalWidth;
        double h = output[0][3][i] * originalHeight;
        results.add(Detection(
          x: x,
          y: y,
          w: w,
          h: h,
          confidence: maxScore,
          classIndex: classIndex,
        ));
      }
    }

    setState(() {
      detections = nonMaxSuppression(results);
      _isLoading = false;
    });

    _animController.forward();
  }

  List<Detection> nonMaxSuppression(List<Detection> boxes) {
    boxes.sort((a, b) => b.confidence.compareTo(a.confidence));
    List<Detection> finalBoxes = [];
    for (var box in boxes) {
      bool keep = true;
      for (var selected in finalBoxes) {
        if (iou(box, selected) > iouThreshold) {
          keep = false;
          break;
        }
      }
      if (keep) finalBoxes.add(box);
    }
    return finalBoxes;
  }

  double iou(Detection a, Detection b) {
    double x1 = max(a.left, b.left);
    double y1 = max(a.top, b.top);
    double x2 = min(a.right, b.right);
    double y2 = min(a.bottom, b.bottom);
    double interArea = max(0, x2 - x1) * max(0, y2 - y1);
    double unionArea = a.area + b.area - interArea;
    return unionArea == 0 ? 0 : interArea / unionArea;
  }

  Color _colorForClass(int index) {
    if (index < 0 || index >= _classColors.length) return Colors.white;
    return _classColors[index];
  }

  void _showSourceSheet() {
    final size = MediaQuery.of(context).size;
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (_) => Container(
        decoration: const BoxDecoration(
          color: Color(0xFF1B2D3E),
          borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        ),
        padding: EdgeInsets.fromLTRB(20, 16, 20, 28 + MediaQuery.of(context).padding.bottom),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 36,
                height: 4,
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            const SizedBox(height: 20),
            const Text(
              "Pilih Sumber Gambar",
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w700,
                color: Colors.white,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              "Gunakan kamera atau pilih dari galeri",
              style: TextStyle(
                fontSize: 12,
                color: Colors.white.withOpacity(0.45),
              ),
            ),
            const SizedBox(height: 20),
            Row(
              children: [
                Expanded(
                  child: _sourceButton(
                    icon: Icons.camera_alt_outlined,
                    label: "Kamera",
                    color: const Color(0xFF11998E),
                    onTap: () {
                      Navigator.pop(context);
                      pickImage(ImageSource.camera);
                    },
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _sourceButton(
                    icon: Icons.photo_library_outlined,
                    label: "Galeri",
                    color: const Color(0xFF4776E6),
                    onTap: () {
                      Navigator.pop(context);
                      pickImage(ImageSource.gallery);
                    },
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _sourceButton({
    required IconData icon,
    required String label,
    required Color color,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 18),
        decoration: BoxDecoration(
          color: color.withOpacity(0.12),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: color.withOpacity(0.3), width: 1),
        ),
        child: Column(
          children: [
            Icon(icon, color: color, size: 28),
            const SizedBox(height: 8),
            Text(
              label,
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: color,
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    final isSmall = size.height < 680;

    return Scaffold(
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xFF0D1B2A), Color(0xFF1B2D3E), Color(0xFF243B4A)],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: SafeArea(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header
              Padding(
                padding: EdgeInsets.symmetric(
                  horizontal: size.width * 0.055,
                  vertical: 8,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SizedBox(height: isSmall ? 10 : 18),
                    Row(
                      children: [
                        GestureDetector(
                          onTap: () => Navigator.pop(context),
                          child: Container(
                            width: 40,
                            height: 40,
                            decoration: BoxDecoration(
                              color: Colors.white.withOpacity(0.08),
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(
                                color: Colors.white.withOpacity(0.12),
                              ),
                            ),
                            child: const Icon(
                              Icons.arrow_back_ios_new_rounded,
                              color: Colors.white,
                              size: 16,
                            ),
                          ),
                        ),
                        const SizedBox(width: 14),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              "Deteksi Daun",
                              style: TextStyle(
                                fontSize: isSmall ? 20 : 22,
                                fontWeight: FontWeight.w800,
                                color: Colors.white,
                                letterSpacing: -0.3,
                              ),
                            ),
                            Text(
                              "Scan foto daun sawi",
                              style: TextStyle(
                                fontSize: 12,
                                color: Colors.white.withOpacity(0.4),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                    SizedBox(height: isSmall ? 14 : 20),
                  ],
                ),
              ),

              // Image area
              Expanded(
                child: Padding(
                  padding: EdgeInsets.symmetric(horizontal: size.width * 0.055),
                  child: _image == null
                      ? _emptyState()
                      : _imageWithDetections(size),
                ),
              ),

              // Bottom panel
              _bottomPanel(size, isSmall),
            ],
          ),
        ),
      ),
    );
  }

  Widget _emptyState() {
    return Center(
      child: Container(
        width: double.infinity,
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.04),
          borderRadius: BorderRadius.circular(24),
          border: Border.all(
            color: Colors.white.withOpacity(0.08),
            width: 1,
          ),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.06),
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.document_scanner_outlined,
                size: 48,
                color: Colors.white.withOpacity(0.25),
              ),
            ),
            const SizedBox(height: 16),
            Text(
              "Belum ada gambar",
              style: TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w600,
                color: Colors.white.withOpacity(0.4),
              ),
            ),
            const SizedBox(height: 6),
            Text(
              "Ambil foto atau pilih dari galeri\nuntuk memulai deteksi",
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 12,
                color: Colors.white.withOpacity(0.25),
                height: 1.6,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _imageWithDetections(Size size) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(20),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final screenW = constraints.maxWidth;
          final screenH = constraints.maxHeight;
          final scale =
              min(screenW / originalWidth, screenH / originalHeight);
          final imgW = originalWidth * scale;
          final imgH = originalHeight * scale;
          final offsetX = (screenW - imgW) / 2;
          final offsetY = (screenH - imgH) / 2;

          return Stack(
            children: [
              // Gambar
              Center(
                child: Image.file(
                  _image!,
                  width: screenW,
                  height: screenH,
                  fit: BoxFit.contain,
                ),
              ),

              // Loading overlay
              if (_isLoading)
                Container(
                  color: Colors.black.withOpacity(0.55),
                  child: const Center(
                    child: CircularProgressIndicator(
                      color: Color(0xFF56CFB2),
                      strokeWidth: 2.5,
                    ),
                  ),
                ),

              // Bounding boxes
              if (!_isLoading)
                ...detections.map((det) {
                  final color = _colorForClass(det.classIndex);
                  final left = offsetX + det.left * scale;
                  final top = offsetY + det.top * scale;
                  final w = det.w * scale;
                  final h = det.h * scale;

                  return FadeTransition(
                    opacity: _fadeAnim,
                    child: Positioned(
                      left: left,
                      top: top,
                      width: w,
                      height: h,
                      child: Container(
                        decoration: BoxDecoration(
                          border: Border.all(color: color, width: 2),
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Align(
                          alignment: Alignment.topLeft,
                          child: Transform.translate(
                            offset: const Offset(0, -22),
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 8, vertical: 3),
                              decoration: BoxDecoration(
                                color: color,
                                borderRadius: BorderRadius.circular(6),
                              ),
                              child: Text(
                                labels.isNotEmpty &&
                                        det.classIndex < labels.length
                                    ? "${labels[det.classIndex]}  ${(det.confidence * 100).toStringAsFixed(1)}%"
                                    : "${(det.confidence * 100).toStringAsFixed(1)}%",
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 11,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  );
                }).toList(),
            ],
          );
        },
      ),
    );
  }

  Widget _bottomPanel(Size size, bool isSmall) {
    return Container(
      padding: EdgeInsets.fromLTRB(
        size.width * 0.055,
        16,
        size.width * 0.055,
        20 + MediaQuery.of(context).padding.bottom,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Hasil deteksi
          if (detections.isNotEmpty) ...[
            Text(
              "HASIL DETEKSI",
              style: TextStyle(
                fontSize: 10,
                fontWeight: FontWeight.w700,
                color: Colors.white.withOpacity(0.35),
                letterSpacing: 2.0,
              ),
            ),
            const SizedBox(height: 10),
            SizedBox(
              height: 38,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: detections.length,
                separatorBuilder: (_, __) => const SizedBox(width: 8),
                itemBuilder: (_, i) {
                  final det = detections[i];
                  final color = _colorForClass(det.classIndex);
                  final label = labels.isNotEmpty && det.classIndex < labels.length
                      ? labels[det.classIndex]
                      : "Kelas ${det.classIndex}";
                  return Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 12, vertical: 8),
                    decoration: BoxDecoration(
                      color: color.withOpacity(0.13),
                      borderRadius: BorderRadius.circular(20),
                      border:
                          Border.all(color: color.withOpacity(0.35), width: 1),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          width: 7,
                          height: 7,
                          decoration: BoxDecoration(
                            color: color,
                            shape: BoxShape.circle,
                          ),
                        ),
                        const SizedBox(width: 6),
                        Text(
                          "$label  ${(det.confidence * 100).toStringAsFixed(1)}%",
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                            color: color,
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),
            SizedBox(height: isSmall ? 12 : 16),
          ],

          // Tombol scan
          SizedBox(
            width: double.infinity,
            child: GestureDetector(
              onTap: _showSourceSheet,
              child: Container(
                padding: const EdgeInsets.symmetric(vertical: 16),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [Color(0xFF11998E), Color(0xFF38EF7D)],
                    begin: Alignment.centerLeft,
                    end: Alignment.centerRight,
                  ),
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: [
                    BoxShadow(
                      color: const Color(0xFF11998E).withOpacity(0.35),
                      blurRadius: 16,
                      offset: const Offset(0, 8),
                    ),
                  ],
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: const [
                    Icon(Icons.document_scanner_outlined,
                        color: Colors.white, size: 20),
                    SizedBox(width: 10),
                    Text(
                      "Scan Daun Sawi",
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                        color: Colors.white,
                        letterSpacing: 0.2,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class Detection {
  final double x, y, w, h, confidence;
  final int classIndex;

  Detection({
    required this.x,
    required this.y,
    required this.w,
    required this.h,
    required this.confidence,
    required this.classIndex,
  });

  double get left => max(0, x - w / 2);
  double get top => max(0, y - h / 2);
  double get right => x + w / 2;
  double get bottom => y + h / 2;
  double get area => w * h;
}