import 'enums.dart';

class Address {
  Address({
    required this.id,
    required this.fullName,
    required this.phone,
    required this.house,
    required this.street,
    required this.village,
    required this.mandal,
    required this.district,
    required this.state,
    required this.pincode,
    this.landmark = '',
    this.saveAs = SaveAsLabel.home,
    this.tier = ServiceTier.tier2,
  });

  final String id;
  String fullName;
  String phone;
  String house;
  String street;
  String village;
  String mandal;
  String district;
  String state;
  String pincode;
  String landmark;
  SaveAsLabel saveAs;
  ServiceTier tier;

  /// Compact single-line summary for cards.
  String get shortLine {
    final parts = [village, mandal, district].where((p) => p.trim().isNotEmpty);
    return parts.join(', ');
  }

  String get fullLine {
    final parts = [
      house,
      street,
      if (landmark.trim().isNotEmpty) 'near $landmark',
      village,
      mandal,
      district,
      state,
      pincode,
    ].where((p) => p.trim().isNotEmpty);
    return parts.join(', ');
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'fullName': fullName,
        'phone': phone,
        'house': house,
        'street': street,
        'village': village,
        'mandal': mandal,
        'district': district,
        'state': state,
        'pincode': pincode,
        'landmark': landmark,
        'saveAs': saveAs.name,
        'tier': tier.name,
      };

  factory Address.fromJson(Map<String, dynamic> json) => Address(
        id: json['id'] as String,
        fullName: json['fullName'] as String? ?? '',
        phone: json['phone'] as String? ?? '',
        house: json['house'] as String? ?? '',
        street: json['street'] as String? ?? '',
        village: json['village'] as String? ?? '',
        mandal: json['mandal'] as String? ?? '',
        district: json['district'] as String? ?? '',
        state: json['state'] as String? ?? '',
        pincode: json['pincode'] as String? ?? '',
        landmark: json['landmark'] as String? ?? '',
        saveAs: SaveAsLabel.values
            .firstWhere((s) => s.name == json['saveAs'], orElse: () => SaveAsLabel.home),
        tier: ServiceTier.values
            .firstWhere((t) => t.name == json['tier'], orElse: () => ServiceTier.tier2),
      );
}
