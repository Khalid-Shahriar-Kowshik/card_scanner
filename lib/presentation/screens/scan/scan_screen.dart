import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:camera/camera.dart';
import 'package:image_picker/image_picker.dart';
import 'package:flutter_animate/flutter_animate.dart';

import '../../../domain/enums/enums.dart';
import '../../providers/scan_provider.dart';
import '../../../app/router.dart';
import 'widgets/camera_overlay.dart';
import 'widgets/processing_overlay.dart';
import 'widgets/review_sheet.dart';

/// Scan screen with camera, gallery picker, and review
class ScanScreen extends ConsumerStatefulWidget {
  const ScanScreen({super.key});

  @override
  ConsumerState<ScanScreen> createState() => _ScanScreenState();
}

class _ScanScreenState extends ConsumerState<ScanScreen>
    with WidgetsBindingObserver {
  CameraController? _cameraController;
  bool _isCameraInitialized = false;
  bool _isFlashOn = false;
  CardSide _currentSide = CardSide.front;
  String? _frontImagePath;
  String? _backImagePath;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _initializeCamera();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _cameraController?.dispose();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (_cameraController == null || !_cameraController!.value.isInitialized) {
      return;
    }

    if (state == AppLifecycleState.inactive) {
      _cameraController?.dispose();
    } else if (state == AppLifecycleState.resumed) {
      _initializeCamera();
    }
  }

  Future<void> _initializeCamera() async {
    try {
      final cameras = await availableCameras();
      if (cameras.isEmpty) {
        _showError('No cameras available');
        return;
      }

      final camera = cameras.first;
      _cameraController = CameraController(
        camera,
        ResolutionPreset.high,
        enableAudio: false,
        imageFormatGroup: ImageFormatGroup.jpeg,
      );

      await _cameraController!.initialize();
      if (mounted) {
        setState(() => _isCameraInitialized = true);
      }
    } catch (e) {
      _showError('Failed to initialize camera: $e');
    }
  }

  void _showError(String message) {
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(message),
          backgroundColor: Theme.of(context).colorScheme.error,
        ),
      );
    }
  }

  Future<void> _captureImage() async {
    if (_cameraController == null || !_cameraController!.value.isInitialized) {
      return;
    }

    try {
      final image = await _cameraController!.takePicture();

      if (_currentSide == CardSide.front) {
        setState(() {
          _frontImagePath = image.path;
          _currentSide = CardSide.back;
        });
        _showBackSidePrompt();
      } else {
        setState(() {
          _backImagePath = image.path;
        });
        _processImages();
      }
    } catch (e) {
      _showError('Failed to capture image: $e');
    }
  }

  void _showBackSidePrompt() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        title: const Text('Front captured!'),
        content: const Text('Would you like to scan the back of the card?'),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              _processImages(); // Process with just front
            },
            child: const Text('Skip'),
          ),
          FilledButton(
            onPressed: () {
              Navigator.pop(context);
              // Continue to scan back
            },
            child: const Text('Scan Back'),
          ),
        ],
      ),
    );
  }

  Future<void> _pickFromGallery() async {
    final picker = ImagePicker();

    try {
      final images = await picker.pickMultiImage(
        imageQuality: 90,
        maxWidth: 2000,
        maxHeight: 2000,
      );

      if (images.isEmpty) return;

      setState(() {
        _frontImagePath = images.first.path;
        if (images.length > 1) {
          _backImagePath = images[1].path;
        }
      });

      _processImages();
    } catch (e) {
      _showError('Failed to pick images: $e');
    }
  }

  void _processImages() {
    if (_frontImagePath == null) return;

    // Set images in provider state first
    ref.read(scanProvider.notifier).setFrontImage(_frontImagePath!);
    if (_backImagePath != null) {
      ref.read(scanProvider.notifier).setBackImage(_backImagePath!);
    }
    // Then process
    ref.read(scanProvider.notifier).processImages();
  }

  Future<void> _toggleFlash() async {
    if (_cameraController == null) return;

    try {
      final newMode = _isFlashOn ? FlashMode.off : FlashMode.torch;
      await _cameraController!.setFlashMode(newMode);
      setState(() => _isFlashOn = !_isFlashOn);
    } catch (e) {
      _showError('Failed to toggle flash');
    }
  }

  @override
  Widget build(BuildContext context) {
    final scanState = ref.watch(scanProvider);

    // Listen for state changes
    ref.listen<ScanState>(scanProvider, (previous, next) {
      if (next.step == ScanStep.complete && next.savedCardId != null) {
        // Navigate to the saved card
        context.goToCardDetail(next.savedCardId!);
      } else if (next.error != null && previous?.error != next.error) {
        _showError(next.error!);
      }
    });

    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        fit: StackFit.expand,
        children: [
          // Camera preview
          if (_isCameraInitialized && _cameraController != null)
            CameraPreview(controller: _cameraController!)
          else
            const Center(child: CircularProgressIndicator(color: Colors.white)),

          // Scan overlay
          if (scanState.step == ScanStep.camera)
            CameraOverlay(
              currentSide: _currentSide,
              frontCaptured: _frontImagePath != null,
            ),

          // Top controls
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  // Close button
                  IconButton.filledTonal(
                    onPressed: () => context.goBackOrHome(),
                    icon: const Icon(Icons.close),
                    style: IconButton.styleFrom(
                      backgroundColor: Colors.black54,
                      foregroundColor: Colors.white,
                    ),
                  ),
                  const Spacer(),
                  // Flash toggle
                  if (_isCameraInitialized)
                    IconButton.filledTonal(
                      onPressed: _toggleFlash,
                      icon: Icon(_isFlashOn ? Icons.flash_on : Icons.flash_off),
                      style: IconButton.styleFrom(
                        backgroundColor: Colors.black54,
                        foregroundColor: Colors.white,
                      ),
                    ),
                ],
              ),
            ),
          ),

          // Bottom controls
          if (scanState.step == ScanStep.camera)
            Positioned(
              bottom: 0,
              left: 0,
              right: 0,
              child: Container(
                padding: EdgeInsets.only(
                  bottom: MediaQuery.of(context).padding.bottom + 24,
                  top: 24,
                ),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.bottomCenter,
                    end: Alignment.topCenter,
                    colors: [Colors.black.withOpacity(0.8), Colors.transparent],
                  ),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    // Gallery button
                    IconButton.filledTonal(
                      onPressed: _pickFromGallery,
                      icon: const Icon(Icons.photo_library),
                      style: IconButton.styleFrom(
                        backgroundColor: Colors.white24,
                        foregroundColor: Colors.white,
                        minimumSize: const Size(56, 56),
                      ),
                    ),

                    // Capture button
                    GestureDetector(
                          onTap: _captureImage,
                          child: Container(
                            width: 80,
                            height: 80,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              border: Border.all(color: Colors.white, width: 4),
                            ),
                            padding: const EdgeInsets.all(4),
                            child: Container(
                              decoration: const BoxDecoration(
                                color: Colors.white,
                                shape: BoxShape.circle,
                              ),
                            ),
                          ),
                        )
                        .animate(
                          onPlay: (controller) =>
                              controller.repeat(reverse: true),
                        )
                        .scale(
                          begin: const Offset(1, 1),
                          end: const Offset(1.05, 1.05),
                          duration: const Duration(seconds: 1),
                        ),

                    // Placeholder for symmetry
                    const SizedBox(width: 56),
                  ],
                ),
              ),
            ),

          // Processing overlay
          if (scanState.step == ScanStep.processing)
            ProcessingOverlay(
              status: scanState.processingStatus ?? 'Processing...',
            ),

          // Review sheet
          if (scanState.step == ScanStep.review &&
              scanState.extractedCard != null)
            ReviewSheet(
              card: scanState.extractedCard!,
              onSave: () {
                ref.read(scanProvider.notifier).saveCard();
              },
              onRetake: () {
                ref.read(scanProvider.notifier).reset();
                setState(() {
                  _frontImagePath = null;
                  _backImagePath = null;
                  _currentSide = CardSide.front;
                });
              },
            ),

          // Saving overlay
          if (scanState.step == ScanStep.saving)
            Container(
              color: Colors.black54,
              child: Center(
                child: Card(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const CircularProgressIndicator(),
                        const SizedBox(height: 16),
                        Text(
                          'Saving card...',
                          style: Theme.of(context).textTheme.titleMedium,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// Camera preview widget
class CameraPreview extends StatelessWidget {
  final CameraController controller;

  const CameraPreview({super.key, required this.controller});

  @override
  Widget build(BuildContext context) {
    return ClipRect(
      child: OverflowBox(
        alignment: Alignment.center,
        child: FittedBox(
          fit: BoxFit.cover,
          child: SizedBox(
            width: controller.value.previewSize?.height ?? 0,
            height: controller.value.previewSize?.width ?? 0,
            child: CameraPreview(controller: controller),
          ),
        ),
      ),
    );
  }
}
