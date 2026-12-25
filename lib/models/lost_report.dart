import 'dart:io';

class LostReport {
  final String fullName;
  final String faculty;
  final String yearOfStudy;
  final String lostItemName;
  final String description;
  final String mobileNumber;
  final File? oldPhoto;

  LostReport({
    required this.fullName,
    required this.faculty,
    required this.yearOfStudy,
    required this.lostItemName,
    required this.description,
    required this.mobileNumber,
    this.oldPhoto,
  });
}
