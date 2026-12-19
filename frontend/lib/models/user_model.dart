
class UserModel {
  final String id;
  final String nama;
  final String email;
  final String role;
  final String? noTelepon;

  const UserModel({
    required this.id,
    required this.nama,
    required this.email,
    required this.role,
    this.noTelepon,
  });

  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      id: json['id']?.toString() ?? '',
      nama: json['nama']?.toString() ?? 'Pengguna',
      email: json['email']?.toString() ?? '',
      role: json['role']?.toString() ?? '',
      noTelepon: json['no_telepon']?.toString(),
    );
  }
}
