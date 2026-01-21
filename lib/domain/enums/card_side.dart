/// Represents which side of a business card an image or field came from.
enum CardSide {
  /// Front side (typically contains primary contact info)
  front('Front'),

  /// Back side (may contain additional info, maps, etc.)
  back('Back');

  const CardSide(this.displayName);

  final String displayName;

  /// Returns the opposite side
  CardSide get opposite => switch (this) {
    CardSide.front => CardSide.back,
    CardSide.back => CardSide.front,
  };
}
