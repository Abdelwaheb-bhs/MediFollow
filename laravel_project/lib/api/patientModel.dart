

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

  factory Patient.fromJson(Map<String, dynamic> json) {
    return Patient(
      id: json['id'],
      firstName: json['firstName'],
      lastName: json['lastName'],
      sex: json['sex'],
      groupS: json['groupS'],
      address: json['address'],
      civilization: json['civilization'],
      email: json['email'],
      phone: json['phone'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'firstName':firstName,
        'lastName':lastName,
        'sex':sex,
        'groupS':groupS,
        'address':address,
        'civilization':civilization,
        'email':email,
        'phone':phone,
    };
  }
}