class UserModel {
  final String uid;
  final String nama;
  final String email;

  const UserModel({
    required this.uid,
    required this.nama,
    required this.email,
  });

  Map<String, dynamic> toFirestore() {
    return {
      'nama': nama,
      'email': email,
    };
  }

  factory UserModel.fromFirestore(String uid, Map<String, dynamic> data) {
    return UserModel(
      uid: uid,
      nama: data['nama'] as String? ?? '',
      email: data['email'] as String? ?? '',
    );
  }
}