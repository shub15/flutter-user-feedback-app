import 'package:equatable/equatable.dart';

/// A point-in-time description of the device that produced the feedback.
class DeviceSnapshot extends Equatable {
  const DeviceSnapshot({required this.model, required this.os});

  final String model;
  final String os;

  String get summary => '$model · $os';

  @override
  List<Object?> get props => <Object?>[model, os];
}
