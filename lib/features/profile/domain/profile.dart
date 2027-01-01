import 'package:freezed_annotation/freezed_annotation.dart';

part 'profile.freezed.dart';
part 'profile.g.dart';

@freezed
abstract class Profile with _$Profile {
  const factory Profile({
    required String id,
    required String username,
    @Default(false) bool isPrivate,
    @Default(true) bool notifyReminders,

    /// Whether sport days and shared relapses show on the public profile.
    /// Null until the player was asked.
    bool? historyVisible,
    required DateTime createdAt,
  }) = _Profile;

  factory Profile.fromJson(Map<String, dynamic> json) =>
      _$ProfileFromJson(json);
}
