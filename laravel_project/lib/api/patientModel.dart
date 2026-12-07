class Patient {
  int? id;
  String firstName;
  String lastName;
  String sex;
  String groupS;
  String address;
  String civilization;
  String email;
  String phone;

  Patient({
    this.id,
    required this.firstName,
    required this.lastName,
    required this.sex,
    required this.groupS,
    required this.address,
    required this.civilization,
    required this.email,
    required this.phone,
  });

  String get fullName => '$firstName $lastName'.trim();

  factory Patient.fromJson(Map<String, dynamic> json) {
    return Patient(
      id: json['id'] is int ? json['id'] : int.tryParse('${json['id']}'),
      firstName: json['firstName']?.toString() ?? '',
      lastName: json['lastName']?.toString() ?? '',
      sex: json['sex']?.toString() ?? '',
      groupS: json['groupS']?.toString() ?? '',
      address: json['address']?.toString() ?? '',
      civilization: json['civilization']?.toString() ?? '',
      email: json['email']?.toString() ?? '',
      phone: json['phone']?.toString() ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'firstName': firstName,
      'lastName': lastName,
      'sex': sex,
      'groupS': groupS,
      'address': address,
      'civilization': civilization,
      'email': email,
      'phone': phone,
    };
  }
}
