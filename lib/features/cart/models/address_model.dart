class Address {
  final String city;
  final String lane;
  final String building;
  final String? additionalInfo;

  Address({
    required this.city,
    required this.lane,
    required this.building,
    this.additionalInfo,
  });

  factory Address.fromJson(Map<String, dynamic> json) {
    return Address(
      city: json['city'] as String,
      lane: json['lane'] as String,
      building: json['building'] as String,
      additionalInfo: json['additional_info'] as String?,
    );
  }

  Map<String, dynamic> toJson() => {
        'city': city,
        'lane': lane,
        'building': building,
        'additional_info': additionalInfo,
      };

  // <-- Add this helper method
  String fullAddress() {
    final parts = [building, lane, city];
    if (additionalInfo != null && additionalInfo!.isNotEmpty) {
      parts.add(additionalInfo!);
    }
    return parts.join(', ');
  }
}
