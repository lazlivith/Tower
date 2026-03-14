class LoginDto {
  final String email;
  final String password;

  LoginDto({required this.email, required this.password});
}

class RegisterDto {
  final String name;
  final String email;
  final String password;

  RegisterDto({required this.name, required this.email, required this.password});
}