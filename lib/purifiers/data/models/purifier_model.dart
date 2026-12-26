// lib/purifiers/data/models/purifier_model.dart

class Purifier {
  final String id;
  final String macAddress;
  final String firmwareVersion;
  final DateTime claimedAt;
  final String? name;
  final String? description;

  Purifier({
    required this.id,
    required this.macAddress,
    required this.firmwareVersion,
    required this.claimedAt,
    required this.name,
    required this.description,
  });

  factory Purifier.fromJson(Map<String, dynamic> json) {
    return Purifier(
      id: json['id'],
      macAddress: json['mac_address'],
      firmwareVersion: json['firmware_version'],
      claimedAt: DateTime.parse(json['claimed_at'] as String).toLocal() ,
      name: json['name'],
      description: json['description'],
    );
  }
}
