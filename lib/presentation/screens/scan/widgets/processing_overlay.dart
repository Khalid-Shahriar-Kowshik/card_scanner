import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';

/// Processing overlay shown during OCR
class ProcessingOverlay extends StatelessWidget {
  final String status;

  const ProcessingOverlay({super.key, required this.status});

  @override
  Widget build(BuildContext context) {
    return Container(
      color: Colors.black.withOpacity(0.85),
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Animated scanner icon
            Container(
              width: 120,
              height: 120,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Theme.of(
                  context,
                ).colorScheme.primaryContainer.withOpacity(0.2),
              ),
              child: Stack(
                alignment: Alignment.center,
                children: [
                  // Scanning line animation
                  ClipOval(
                    child: SizedBox(
                      width: 100,
                      height: 100,
                      child: Stack(
                        children: [
                          Container(
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              border: Border.all(
                                color: Theme.of(
                                  context,
                                ).colorScheme.primary.withOpacity(0.3),
                                width: 2,
                              ),
                            ),
                          ),
                          // Scanning line
                          Positioned(
                                left: 10,
                                right: 10,
                                child: Container(
                                  height: 3,
                                  decoration: BoxDecoration(
                                    gradient: LinearGradient(
                                      colors: [
                                        Colors.transparent,
                                        Theme.of(context).colorScheme.primary,
                                        Colors.transparent,
                                      ],
                                    ),
                                    borderRadius: BorderRadius.circular(2),
                                  ),
                                ),
                              )
                              .animate(
                                onPlay: (controller) => controller.repeat(),
                              )
                              .moveY(
                                begin: 10,
                                end: 80,
                                duration: const Duration(milliseconds: 1500),
                                curve: Curves.easeInOut,
                              ),
                        ],
                      ),
                    ),
                  ),
                  // Card icon
                  Icon(
                        Icons.credit_card,
                        size: 48,
                        color: Theme.of(context).colorScheme.primary,
                      )
                      .animate(
                        onPlay: (controller) =>
                            controller.repeat(reverse: true),
                      )
                      .scale(
                        begin: const Offset(1, 1),
                        end: const Offset(1.1, 1.1),
                        duration: const Duration(milliseconds: 800),
                      ),
                ],
              ),
            ),

            const SizedBox(height: 32),

            // Status text
            Text(
                  status,
                  style: Theme.of(
                    context,
                  ).textTheme.titleMedium?.copyWith(color: Colors.white),
                )
                .animate(
                  onPlay: (controller) => controller.repeat(reverse: true),
                )
                .fadeIn(duration: const Duration(milliseconds: 500)),

            const SizedBox(height: 16),

            // Progress indicator
            SizedBox(
              width: 200,
              child: LinearProgressIndicator(
                borderRadius: BorderRadius.circular(4),
                backgroundColor: Colors.white24,
              ),
            ),

            const SizedBox(height: 24),

            // Processing steps
            _ProcessingSteps(currentStatus: status),
          ],
        ),
      ),
    );
  }
}

class _ProcessingSteps extends StatelessWidget {
  final String currentStatus;

  const _ProcessingSteps({required this.currentStatus});

  @override
  Widget build(BuildContext context) {
    final steps = [
      ('Analyzing image', Icons.image_search),
      ('Extracting text', Icons.text_fields),
      ('Detecting language', Icons.language),
      ('Classifying fields', Icons.category),
    ];

    int currentStep = 0;
    if (currentStatus.contains('Extracting')) currentStep = 1;
    if (currentStatus.contains('Detecting') ||
        currentStatus.contains('language')) {
      currentStep = 2;
    }
    if (currentStatus.contains('Classifying') ||
        currentStatus.contains('field')) {
      currentStep = 3;
    }

    return Column(
      children: steps.asMap().entries.map((entry) {
        final index = entry.key;
        final (label, icon) = entry.value;
        final isCompleted = index < currentStep;
        final isCurrent = index == currentStep;

        return Padding(
          padding: const EdgeInsets.symmetric(vertical: 4),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 24,
                height: 24,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: isCompleted
                      ? Colors.green
                      : isCurrent
                      ? Theme.of(context).colorScheme.primary
                      : Colors.white24,
                ),
                child: Icon(
                  isCompleted ? Icons.check : icon,
                  size: 14,
                  color: Colors.white,
                ),
              ),
              const SizedBox(width: 12),
              Text(
                label,
                style: TextStyle(
                  color: isCurrent || isCompleted
                      ? Colors.white
                      : Colors.white54,
                  fontWeight: isCurrent ? FontWeight.w600 : FontWeight.normal,
                ),
              ),
            ],
          ),
        ).animate().fadeIn(
          delay: Duration(milliseconds: 100 * index),
          duration: const Duration(milliseconds: 300),
        );
      }).toList(),
    );
  }
}
