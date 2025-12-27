class Favorite {
  int? id;
  int userId;
  int contactId;

  Favorite({this.id, required this.userId, required this.contactId});

  factory Favorite.fromJson(Map<String, dynamic> json) => Favorite(
        id: json['id'],
        userId: json['user_id'],
        contactId: json['contact_id'],
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'user_id': userId,
        'contact_id': contactId,
      };
}
