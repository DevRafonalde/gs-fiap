/// Papeis de usuario, espelhando o backend.
enum UserRole { citizen, civilDefense }

UserRole roleFromApi(String v) =>
    v == 'civil_defense' ? UserRole.civilDefense : UserRole.citizen;

String roleToApi(UserRole r) =>
    r == UserRole.civilDefense ? 'civil_defense' : 'citizen';

class AppUser {
  final int id;
  final String name;
  final String email;
  final UserRole role;
  final int points;

  const AppUser({
    required this.id,
    required this.name,
    required this.email,
    required this.role,
    required this.points,
  });

  bool get isCivilDefense => role == UserRole.civilDefense;

  factory AppUser.fromJson(Map<String, dynamic> j) => AppUser(
        id: j['id'] as int,
        name: j['name'] as String,
        email: j['email'] as String,
        role: roleFromApi(j['role'] as String),
        points: (j['points'] ?? 0) as int,
      );
}
