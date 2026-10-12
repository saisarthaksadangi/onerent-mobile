

class RentalAgreementView {
  final int status;
  final String message;
  final RentalAgreementData? data; // Make this nullable
  final String error;

  RentalAgreementView({
    required this.status,
    required this.message,
    this.data, // Nullable
    required this.error,
  });


  factory RentalAgreementView.fromJson(Map<String, dynamic> json) {
    return RentalAgreementView(
      status: json['status'] as int? ?? 0, 
      message: json['message'] as String? ?? '', 
      data: json['data'] != null
          ? RentalAgreementData.fromJson(json['data'] as Map<String, dynamic>)
          : null, 
      error: json['error'] as String? ?? '', 
    );
  }


  Map<String, dynamic> toJson() { 
    return {
      'status': status,
      'message': message,
      'data': data?.toJson(),
      'error': error,
    };
  }
}

class RentalAgreementData {
  final String rentalAgreementSubject;
  final String rentalAgreementBody;

  RentalAgreementData({
    required this.rentalAgreementSubject,
    required this.rentalAgreementBody,
  });


  factory RentalAgreementData.fromJson(Map<String, dynamic> json) {
    return RentalAgreementData(
      rentalAgreementSubject: json['rental_agreement_subject'] as String? ?? 'No Subject',
      rentalAgreementBody: json['rental_agreement_body'] as String? ?? 'No Body', 
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'rental_agreement_subject': rentalAgreementSubject,
      'rental_agreement_body': rentalAgreementBody,
    };
  }
}
