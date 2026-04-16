enum AppUserRole { consumer, farmer }

class AppUser {
  const AppUser({
    required this.id,
    required this.fullName,
    required this.email,
    required this.phone,
    required this.location,
    required this.role,
    this.farmName,
    this.isGuest = false,
  });

  final String id;
  final String fullName;
  final String email;
  final String phone;
  final String location;
  final AppUserRole role;
  final String? farmName;
  final bool isGuest;

  AppUser copyWith({
    String? id,
    String? fullName,
    String? email,
    String? phone,
    String? location,
    AppUserRole? role,
    String? farmName,
    bool? isGuest,
  }) {
    return AppUser(
      id: id ?? this.id,
      fullName: fullName ?? this.fullName,
      email: email ?? this.email,
      phone: phone ?? this.phone,
      location: location ?? this.location,
      role: role ?? this.role,
      farmName: farmName ?? this.farmName,
      isGuest: isGuest ?? this.isGuest,
    );
  }
}

class RegisterPayload {
  const RegisterPayload({
    required this.fullName,
    required this.email,
    required this.phone,
    required this.location,
    required this.password,
    required this.role,
    this.farmName,
  });

  final String fullName;
  final String email;
  final String phone;
  final String location;
  final String password;
  final AppUserRole role;
  final String? farmName;
}
