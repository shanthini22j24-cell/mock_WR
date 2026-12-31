class Journey {
  const Journey({
    required this.id,
    required this.origin,
    required this.destination,
    required this.departureAt,
    required this.notes,
  });

  final String id;
  final String origin;
  final String destination;
  final DateTime departureAt;
  final String notes;

  Map<String, Object> toJson() => {
    'id': id,
    'origin': origin,
    'destination': destination,
    'departureAt': departureAt.toIso8601String(),
    'notes': notes,
  };

  factory Journey.fromJson(Map<String, dynamic> json) {
    final id = json['id'];
    final origin = json['origin'];
    final destination = json['destination'];
    final departureAtValue = json['departureAt'];
    final notes = json['notes'];

    if (id is! String || id.isEmpty) {
      throw const FormatException('Journey id must be a non-empty string.');
    }
    if (origin is! String || origin.isEmpty) {
      throw const FormatException('Journey origin must be a non-empty string.');
    }
    if (destination is! String || destination.isEmpty) {
      throw const FormatException(
        'Journey destination must be a non-empty string.',
      );
    }
    if (departureAtValue is! String) {
      throw const FormatException('Journey departure time must be a string.');
    }
    if (notes is! String) {
      throw const FormatException('Journey notes must be a string.');
    }

    final departureAt = DateTime.tryParse(departureAtValue);
    if (departureAt == null) {
      throw const FormatException('Journey departure time is invalid.');
    }

    return Journey(
      id: id,
      origin: origin,
      destination: destination,
      departureAt: departureAt,
      notes: notes,
    );
  }
}
