import 'dart:io';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:equatable/equatable.dart';
import 'package:uuid/uuid.dart';

import '../../core/di/providers.dart';
import '../../domain/entities/entities.dart';
import '../../domain/enums/enums.dart';

/// Scanning workflow step
enum ScanStep {
  camera, // Taking photo
  preview, // Preview captured image
  processing, // Running OCR + classification
  review, // Review extracted fields
  saving, // Saving to database
  complete, // Done
}

/// State for the scanning workflow
class ScanState extends Equatable {
  /// Current step in the workflow
  final ScanStep step;

  /// Front image path (captured from camera)
  final String? frontImagePath;

  /// Back image path (optional)
  final String? backImagePath;

  /// OCR result for front
  final ExtractionResult? frontExtractionResult;

  /// OCR result for back
  final ExtractionResult? backExtractionResult;

  /// Extracted fields
  final List<CardField> extractedFields;

  /// Is currently processing
  final bool isProcessing;

  /// Processing progress message
  final String? progressMessage;

  /// Error message
  final String? error;

  /// Whether we're capturing the back side
  final bool isCapturingBack;

  /// Saved card ID after successful save
  final String? savedCardId;

  /// Extracted card ready for review
  final BusinessCard? extractedCard;

  /// Processing status for UI
  String? get processingStatus => progressMessage;

  const ScanState({
    this.step = ScanStep.camera,
    this.frontImagePath,
    this.backImagePath,
    this.frontExtractionResult,
    this.backExtractionResult,
    this.extractedFields = const [],
    this.isProcessing = false,
    this.progressMessage,
    this.error,
    this.isCapturingBack = false,
    this.savedCardId,
    this.extractedCard,
  });

  ScanState copyWith({
    ScanStep? step,
    String? frontImagePath,
    String? backImagePath,
    bool clearBackImage = false,
    ExtractionResult? frontExtractionResult,
    ExtractionResult? backExtractionResult,
    List<CardField>? extractedFields,
    bool? isProcessing,
    String? progressMessage,
    bool clearProgress = false,
    String? error,
    bool clearError = false,
    bool? isCapturingBack,
    String? savedCardId,
    BusinessCard? extractedCard,
  }) {
    return ScanState(
      step: step ?? this.step,
      frontImagePath: frontImagePath ?? this.frontImagePath,
      backImagePath: clearBackImage
          ? null
          : (backImagePath ?? this.backImagePath),
      frontExtractionResult:
          frontExtractionResult ?? this.frontExtractionResult,
      backExtractionResult: backExtractionResult ?? this.backExtractionResult,
      extractedFields: extractedFields ?? this.extractedFields,
      isProcessing: isProcessing ?? this.isProcessing,
      progressMessage: clearProgress
          ? null
          : (progressMessage ?? this.progressMessage),
      error: clearError ? null : (error ?? this.error),
      isCapturingBack: isCapturingBack ?? this.isCapturingBack,
      savedCardId: savedCardId ?? this.savedCardId,
      extractedCard: extractedCard ?? this.extractedCard,
    );
  }

  /// Whether back image has been captured
  bool get hasBackImage => backImagePath != null;

  /// Whether OCR has been run
  bool get hasOcrResults => frontExtractionResult != null;

  /// Overall confidence of extraction
  double get overallConfidence {
    if (extractedFields.isEmpty) return 0.0;
    return extractedFields.map((f) => f.confidence).reduce((a, b) => a + b) /
        extractedFields.length;
  }

  /// Fields that need review (low confidence)
  List<CardField> get fieldsNeedingReview =>
      extractedFields.where((f) => f.needsReview).toList();

  @override
  List<Object?> get props => [
    step,
    frontImagePath,
    backImagePath,
    frontExtractionResult,
    backExtractionResult,
    extractedFields,
    isProcessing,
    progressMessage,
    error,
    isCapturingBack,
    savedCardId,
    extractedCard,
  ];
}

/// Notifier for managing the scanning workflow
class ScanNotifier extends StateNotifier<ScanState> {
  final Ref _ref;
  final _uuid = const Uuid();

  ScanNotifier(this._ref) : super(const ScanState());

  /// Reset to initial state
  void reset() {
    state = const ScanState();
  }

  /// Set front image after capture
  void setFrontImage(String path) {
    state = state.copyWith(
      frontImagePath: path,
      step: ScanStep.preview,
      isCapturingBack: false,
    );
  }

  /// Set back image after capture
  void setBackImage(String path) {
    state = state.copyWith(
      backImagePath: path,
      step: ScanStep.preview,
      isCapturingBack: false,
    );
  }

  /// Start capturing back image
  void startBackCapture() {
    state = state.copyWith(step: ScanStep.camera, isCapturingBack: true);
  }

  /// Skip back image
  void skipBackImage() {
    state = state.copyWith(step: ScanStep.preview, clearBackImage: true);
  }

  /// Process captured images with OCR
  Future<void> processImages() async {
    if (state.frontImagePath == null) {
      state = state.copyWith(error: 'No image to process');
      return;
    }

    state = state.copyWith(
      step: ScanStep.processing,
      isProcessing: true,
      progressMessage: 'Extracting text from front...',
      clearError: true,
    );

    final ocrService = _ref.read(ocrServiceProvider);
    final classifier = _ref.read(classifierServiceProvider);

    try {
      // Process front image
      final frontResult = await ocrService.processImage(
        imagePath: state.frontImagePath!,
        side: CardSide.front,
      );

      ExtractionResult? frontExtraction;
      List<CardField> frontFields = [];

      await frontResult.fold(
        (failure) async {
          state = state.copyWith(error: 'OCR failed: ${failure.message}');
        },
        (result) async {
          frontExtraction = result;

          // Classify front fields
          final classifyResult = await classifier.classifyFields(
            extractionResult: result,
          );

          classifyResult.fold(
            (failure) => null, // Continue even if classification fails
            (fields) => frontFields = fields,
          );
        },
      );

      if (state.error != null) return;

      // Process back image if present
      ExtractionResult? backExtraction;
      List<CardField> backFields = [];

      if (state.backImagePath != null) {
        state = state.copyWith(progressMessage: 'Extracting text from back...');

        final backResult = await ocrService.processImage(
          imagePath: state.backImagePath!,
          side: CardSide.back,
        );

        await backResult.fold(
          (failure) async {
            // Back image failure is not critical
            state = state.copyWith(
              progressMessage: 'Back image processing failed, continuing...',
            );
          },
          (result) async {
            backExtraction = result;

            final classifyResult = await classifier.classifyFields(
              extractionResult: result,
              existingFields: frontFields,
            );

            classifyResult.fold(
              (failure) => null,
              (fields) => backFields = fields,
            );
          },
        );
      }

      // Merge fields from front and back
      state = state.copyWith(progressMessage: 'Organizing extracted data...');

      List<CardField> mergedFields;
      if (backFields.isNotEmpty) {
        final mergeResult = await classifier.mergeFields(
          frontFields: frontFields,
          backFields: backFields,
        );

        mergedFields = mergeResult.fold(
          (failure) => [...frontFields, ...backFields],
          (fields) => fields,
        );
      } else {
        mergedFields = frontFields;
      }

      state = state.copyWith(
        step: ScanStep.review,
        isProcessing: false,
        clearProgress: true,
        frontExtractionResult: frontExtraction,
        backExtractionResult: backExtraction,
        extractedFields: mergedFields,
      );
    } catch (e) {
      state = state.copyWith(
        isProcessing: false,
        error: 'Processing failed: ${e.toString()}',
      );
    }
  }

  /// Update a field (user edit)
  void updateField(String fieldId, CardField updatedField) {
    final updatedFields = state.extractedFields.map((f) {
      return f.id == fieldId ? updatedField.markAsEdited() : f;
    }).toList();
    state = state.copyWith(extractedFields: updatedFields);
  }

  /// Add a new field manually
  void addField(CardField field) {
    state = state.copyWith(extractedFields: [...state.extractedFields, field]);
  }

  /// Remove a field
  void removeField(String fieldId) {
    state = state.copyWith(
      extractedFields: state.extractedFields
          .where((f) => f.id != fieldId)
          .toList(),
    );
  }

  /// Save the scanned card
  Future<BusinessCard?> saveCard({String? title, String? notes}) async {
    if (state.frontImagePath == null) {
      state = state.copyWith(error: 'No image to save');
      return null;
    }

    state = state.copyWith(
      step: ScanStep.saving,
      isProcessing: true,
      progressMessage: 'Saving card...',
    );

    try {
      final imageRepo = _ref.read(imageRepositoryProvider);
      final cardRepo = _ref.read(cardRepositoryProvider);

      final cardId = _uuid.v4();
      final now = DateTime.now();

      // Save front image
      final frontImageResult = await imageRepo.saveImageFromFile(
        file: File(state.frontImagePath!),
        side: CardSide.front,
        cardId: cardId,
      );

      CardImage? frontImage;
      frontImageResult.fold(
        (failure) => state = state.copyWith(error: 'Failed to save image'),
        (image) => frontImage = image,
      );

      if (frontImage == null) return null;

      // Save back image if present
      CardImage? backImage;
      if (state.backImagePath != null) {
        final backImageResult = await imageRepo.saveImageFromFile(
          file: File(state.backImagePath!),
          side: CardSide.back,
          cardId: cardId,
        );

        backImageResult.fold(
          (failure) => null, // Back image save failure is not critical
          (image) => backImage = image,
        );
      }

      // Determine title from extracted name or use provided/default
      final nameField = state.extractedFields.firstWhere(
        (f) => f.type == FieldType.name,
        orElse: () => CardField(
          id: '',
          value: '',
          normalizedValue: '',
          type: FieldType.unknown,
          confidence: 0,
          source: CardSide.front,
        ),
      );

      final cardTitle =
          title ??
          (nameField.value.isNotEmpty ? nameField.value : 'Untitled Card');

      // Determine languages
      final languages = <DetectedLanguage>{};
      if (state.frontExtractionResult != null) {
        languages.addAll(state.frontExtractionResult!.allLanguages);
      }
      if (state.backExtractionResult != null) {
        languages.addAll(state.backExtractionResult!.allLanguages);
      }
      if (languages.isEmpty) {
        languages.add(DetectedLanguage.english);
      }

      // Create card entity
      final card = BusinessCard(
        id: cardId,
        title: cardTitle,
        notes: notes,
        frontImage: frontImage!,
        backImage: backImage,
        fields: state.extractedFields,
        primaryLanguage: languages.first,
        detectedLanguages: languages,
        createdAt: now,
        updatedAt: now,
        overallConfidence: state.overallConfidence,
      );

      // Save to database
      final saveResult = await cardRepo.saveCard(card);

      return saveResult.fold(
        (failure) {
          state = state.copyWith(
            isProcessing: false,
            error: 'Failed to save: ${failure.message}',
          );
          return null;
        },
        (savedCard) {
          state = state.copyWith(
            step: ScanStep.complete,
            isProcessing: false,
            clearProgress: true,
            savedCardId: savedCard.id,
          );
          return savedCard;
        },
      );
    } catch (e) {
      state = state.copyWith(
        isProcessing: false,
        error: 'Save failed: ${e.toString()}',
      );
      return null;
    }
  }

  /// Clear error
  void clearError() {
    state = state.copyWith(clearError: true);
  }

  /// Go back to previous step
  void goBack() {
    switch (state.step) {
      case ScanStep.preview:
        if (state.isCapturingBack) {
          state = state.copyWith(
            step: ScanStep.preview,
            isCapturingBack: false,
          );
        } else {
          state = state.copyWith(step: ScanStep.camera);
        }
        break;
      case ScanStep.review:
        state = state.copyWith(step: ScanStep.preview);
        break;
      default:
        break;
    }
  }
}

/// Provider for scan state
final scanProvider = StateNotifierProvider<ScanNotifier, ScanState>((ref) {
  return ScanNotifier(ref);
});
