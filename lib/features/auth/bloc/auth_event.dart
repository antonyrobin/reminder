import 'package:equatable/equatable.dart';

abstract class AuthEvent extends Equatable {
  const AuthEvent();
  @override
  List<Object?> get props => [];
}

class AuthCheckRequested extends AuthEvent {}

class AuthSignInWithGoogle extends AuthEvent {}

class AuthSignInWithEmail extends AuthEvent {
  final String email;
  final String password;
  const AuthSignInWithEmail(this.email, this.password);
  @override
  List<Object?> get props => [email, password];
}

class AuthSignInWithApple extends AuthEvent {}

class AuthSignInAsGuest extends AuthEvent {}

class AuthSignOutRequested extends AuthEvent {}
