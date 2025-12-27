class Relation {
  int? id;
  int userId;
  int contactId;
  String type; 
  Relation({
    this.id,
    required this.userId,
    required this.contactId,
    required this.type,
  });

  factory Relation.fromJson(Map<String, dynamic> json) => Relation(
        id: json['id'],
        userId: json['user_id'],
        contactId: json['contact_id'],
        type: json['relation'],
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'user_id': userId,
        'contact_id': contactId,
        'relation': type,
      };
}
