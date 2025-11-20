abstract class LoginEvent {}

class LoginSubmitted extends LoginEvent {
  final String corpId;
  final String username;
  final String password;

  LoginSubmitted(this.corpId, this.username, this.password);
}
