enum RoomType {
  standard,
  deluxe,
  suite,
}

extension RoomTypeExtension on RoomType {
  String get label {
    switch (this) {
      case RoomType.standard:
        return 'Standard Room';
      case RoomType.deluxe:
        return 'Deluxe Room';
      case RoomType.suite:
        return 'Suite';
    }
  }
}
