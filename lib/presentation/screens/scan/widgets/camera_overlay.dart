import 'package:flutter/material.dart';
import '../../../../domain/enums/enums.dart';

/// Camera overlay with card frame guide
class CameraOverlay extends StatelessWidget {
  final CardSide currentSide;
  final bool frontCaptured;

  const CameraOverlay({
    super.key,
    required this.currentSide,
    required this.frontCaptured,
  });

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;

    // Card aspect ratio (standard business card: 3.5 x 2 inches)
    const cardAspectRatio = 3.5 / 2.0;
    final cardWidth = size.width * 0.85;
    final cardHeight = cardWidth / cardAspectRatio;

    return Stack(
      children: [
        // Darkened overlay with cutout
        ColorFiltered(
          colorFilter: ColorFilter.mode(
            Colors.black.withOpacity(0.6),
            BlendMode.srcOut,
          ),
          child: Stack(
            children: [
              Container(
                decoration: const BoxDecoration(
                  color: Colors.black,
                  backgroundBlendMode: BlendMode.dstOut,
                ),
              ),
              Center(
                child: Container(
                  width: cardWidth,
                  height: cardHeight,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                  ),
                ),
              ),
            ],
          ),
        ),

        // Card frame border
        Center(
          child: Container(
            width: cardWidth,
            height: cardHeight,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: Colors.white, width: 3),
            ),
            child: Stack(
              children: [
                // Corner indicators
                ..._buildCornerIndicators(),
              ],
            ),
          ),
        ),

        // Instruction text
        Positioned(
          top: (size.height - cardHeight) / 2 - 80,
          left: 0,
          right: 0,
          child: Center(
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              decoration: BoxDecoration(
                color: Colors.black54,
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(
                currentSide == CardSide.front
                    ? 'Position the FRONT of the card'
                    : 'Position the BACK of the card',
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 16,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
          ),
        ),

        // Side indicator
        if (frontCaptured)
          Positioned(
            bottom: (size.height - cardHeight) / 2 + cardHeight + 20,
            left: 0,
            right: 0,
            child: Center(
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: Colors.green.withOpacity(0.8),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: const Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.check_circle, color: Colors.white, size: 18),
                    SizedBox(width: 6),
                    Text(
                      'Front captured',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 14,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
      ],
    );
  }

  List<Widget> _buildCornerIndicators() {
    const cornerSize = 24.0;
    const cornerThickness = 4.0;
    const color = Colors.white;

    return [
      // Top-left
      Positioned(
        top: 0,
        left: 0,
        child: _CornerIndicator(
          size: cornerSize,
          thickness: cornerThickness,
          color: color,
          corner: _Corner.topLeft,
        ),
      ),
      // Top-right
      Positioned(
        top: 0,
        right: 0,
        child: _CornerIndicator(
          size: cornerSize,
          thickness: cornerThickness,
          color: color,
          corner: _Corner.topRight,
        ),
      ),
      // Bottom-left
      Positioned(
        bottom: 0,
        left: 0,
        child: _CornerIndicator(
          size: cornerSize,
          thickness: cornerThickness,
          color: color,
          corner: _Corner.bottomLeft,
        ),
      ),
      // Bottom-right
      Positioned(
        bottom: 0,
        right: 0,
        child: _CornerIndicator(
          size: cornerSize,
          thickness: cornerThickness,
          color: color,
          corner: _Corner.bottomRight,
        ),
      ),
    ];
  }
}

enum _Corner { topLeft, topRight, bottomLeft, bottomRight }

class _CornerIndicator extends StatelessWidget {
  final double size;
  final double thickness;
  final Color color;
  final _Corner corner;

  const _CornerIndicator({
    required this.size,
    required this.thickness,
    required this.color,
    required this.corner,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: CustomPaint(
        painter: _CornerPainter(
          thickness: thickness,
          color: color,
          corner: corner,
        ),
      ),
    );
  }
}

class _CornerPainter extends CustomPainter {
  final double thickness;
  final Color color;
  final _Corner corner;

  _CornerPainter({
    required this.thickness,
    required this.color,
    required this.corner,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = thickness
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    final path = Path();

    switch (corner) {
      case _Corner.topLeft:
        path.moveTo(0, size.height);
        path.lineTo(0, 0);
        path.lineTo(size.width, 0);
        break;
      case _Corner.topRight:
        path.moveTo(0, 0);
        path.lineTo(size.width, 0);
        path.lineTo(size.width, size.height);
        break;
      case _Corner.bottomLeft:
        path.moveTo(0, 0);
        path.lineTo(0, size.height);
        path.lineTo(size.width, size.height);
        break;
      case _Corner.bottomRight:
        path.moveTo(0, size.height);
        path.lineTo(size.width, size.height);
        path.lineTo(size.width, 0);
        break;
    }

    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
