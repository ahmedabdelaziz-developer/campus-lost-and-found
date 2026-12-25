class ClaimRequest {
  final dynamic itemId;
  final String fullName;
  final String mobileNumber;
  final String faculty;
  final String yearOfStudy;
  final String itemDescription;

  ClaimRequest({
    required this.itemId,
    required this.fullName,
    required this.mobileNumber,
    required this.faculty,
    required this.yearOfStudy,
    required this.itemDescription,
  });

  Map<String, dynamic> toJson() => {
        'itemId': itemId,
        'fullName': fullName,
        'mobileNumber': mobileNumber,
        'faculty': faculty,
        'yearOfStudy': yearOfStudy,
        'itemDescription': itemDescription,
      };
}
