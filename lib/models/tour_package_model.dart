class TourPackageModel {
  final int id;
  final String title;
  final String destination;
  final String description;
  final String included;
  final int durationDays;
  final double price;
  final DateTime startDate;
  final DateTime endDate;

  const TourPackageModel({
    required this.id,
    required this.title,
    required this.destination,
    required this.description,
    required this.included,
    required this.durationDays,
    required this.price,
    required this.startDate,
    required this.endDate,
  });

  factory TourPackageModel.fromMap(Map<String, dynamic> map) {
    return TourPackageModel(
      id: (map['id'] as num).toInt(),
      title: map['title'] ?? '',
      destination: map['destination'] ?? '',
      description: map['description'] ?? '',
      included: map['included'] ?? '',
      durationDays: ((map['durationDays'] ?? map['durationdays']) as num).toInt(),
      price: (map['price'] as num).toDouble(),
      startDate: DateTime.parse((map['startDate'] ?? map['startdate']) as String),
      endDate: DateTime.parse((map['endDate'] ?? map['enddate']) as String),
    );
  }
}