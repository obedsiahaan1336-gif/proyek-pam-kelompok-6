class Doctor {
  final int id;
  final String name;
  final int? specializationId;
  final String? specialization;
  final double consultationFee;
  final double? rating;
  final int reviewCount;
  final String? bio;

  const Doctor({
    required this.id,
    required this.name,
    this.specializationId,
    this.specialization,
    required this.consultationFee,
    this.rating,
    this.reviewCount = 0,
    this.bio,
  });

  factory Doctor.fromJson(Map<String, dynamic> json) {
    return Doctor(
      id: json['id'] as int,
      name: json['name'] as String? ?? '-',
      specializationId: json['specialization_id'] as int?,
      specialization: json['specialization'] as String?,
      consultationFee: (json['consultation_fee'] as num?)?.toDouble() ?? 0,
      rating: (json['rating'] as num?)?.toDouble(),
      reviewCount: json['review_count'] as int? ?? 0,
      bio: json['bio'] as String?,
    );
  }
}
