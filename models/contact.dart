import 'relation.dart';

class Contact {
  int? id;
  int userId;
  String name;
  String? email;
  String? phone;
  String? profilePic;
  Relation? relation; 

  Contact({
    this.id,
    required this.userId,
    required this.name,
    this.email,
    this.phone,
    this.profilePic,
    this.relation,
  });

  factory Contact.fromJson(Map<String, dynamic> json) => Contact(
        id: json['id'],
        userId: json['user_id'],
        name: json['name'],
        email: json['email'],
        phone: json['phone'],
        profilePic: json['profile_pic'],
        relation: json['relation'] != null
            ? Relation(
                id: json['relation_id'] ?? 0,
                userId: json['user_id'],
                contactId: json['id'],
                type: json['relation'],
              )
            : null,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'user_id': userId,
        'name': name,
        'email': email,
        'phone': phone,
        'profile_pic': profilePic,
        'relation': relation?.toJson(),
      };
}
