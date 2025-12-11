class Passenger {
  int id;
  String name;
  String destination;
  String seat;
  String? createdAt;

  Passenger({
    required this.id,
    required this.name,
    required this.destination,
    required this.seat,
    this.createdAt,
  });

  factory Passenger.fromJson(Map<String, dynamic> json) {
    return Passenger(
      id: json['id'],
      name: json['name'],
      destination: json['destination'],
      seat: json['seat'],
      createdAt: json['created_at'],
    );
  }

  Map<String, dynamic> toJson() {
    return {'id': id, 'name': name, 'destination': destination, 'seat': seat};
  }
}
