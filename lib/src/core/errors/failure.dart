import 'package:equatable/equatable.dart';

class Failure extends Equatable {
  final String userMessage;
  final String? technicalMessage;

  const Failure({required this.userMessage, this.technicalMessage});

  @override
  List<Object?> get props => [userMessage, technicalMessage];
}
