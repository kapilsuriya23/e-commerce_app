class UserModel {
  final String id;
  final String name;
  final String email;
  final String? avatarUrl;
  final String? phone;
  final List<String> wishlist;
  final List<String> orderHistory;

  UserModel({
    required this.id,
    required this.name,
    required this.email,
    this.avatarUrl,
    this.phone,
    this.wishlist = const [],
    this.orderHistory = const [],
  });

  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      id: json['id'],
      name: json['name'],
      email: json['email'],
      avatarUrl: json['avatarUrl'],
      phone: json['phone'],
      wishlist: List<String>.from(json['wishlist'] ?? []),
      orderHistory: List<String>.from(json['orderHistory'] ?? []),
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'email': email,
    'avatarUrl': avatarUrl,
    'phone': phone,
    'wishlist': wishlist,
    'orderHistory': orderHistory,
  };

  UserModel copyWith({
    String? id,
    String? name,
    String? email,
    String? avatarUrl,
    String? phone,
    List<String>? wishlist,
    List<String>? orderHistory,
  }) {
    return UserModel(
      id: id ?? this.id,
      name: name ?? this.name,
      email: email ?? this.email,
      avatarUrl: avatarUrl ?? this.avatarUrl,
      phone: phone ?? this.phone,
      wishlist: wishlist ?? this.wishlist,
      orderHistory: orderHistory ?? this.orderHistory,
    );
  }
}
