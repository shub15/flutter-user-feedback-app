import 'package:equatable/equatable.dart';

import '../../data/models/owner.dart';

sealed class ExportEvent extends Equatable {
  const ExportEvent();

  @override
  List<Object?> get props => const <Object?>[];
}

class ExportRequested extends ExportEvent {
  const ExportRequested({required this.owner});

  final Owner owner;

  @override
  List<Object?> get props => <Object?>[owner];
}

class ExportCountRequested extends ExportEvent {
  const ExportCountRequested({required this.ownerUid});

  final String ownerUid;

  @override
  List<Object?> get props => <Object?>[ownerUid];
}

class ExportReset extends ExportEvent {
  const ExportReset();
}
