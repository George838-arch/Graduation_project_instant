class UserProfile {
  const UserProfile({
    required this.firstName,
    required this.lastName,
    required this.email,
    required this.phone,
    required this.memberSince,
  });

  final String firstName;
  final String lastName;
  final String email;
  final String phone;
  final String memberSince;

  String get fullName => '$firstName $lastName'.trim();
}

class Address {
  const Address({
    required this.id,
    required this.label,
    required this.governorate,
    required this.city,
    required this.street,
    required this.building,
    required this.phone,
    this.isDefault = false,
  });

  final String id;
  final String label;
  final String governorate;
  final String city;
  final String street;
  final String building;
  final String phone;
  final bool isDefault;

  String get oneLine => '$building, $street, $city, $governorate';

  Address copyWith({
    String? id,
    String? label,
    String? governorate,
    String? city,
    String? street,
    String? building,
    String? phone,
    bool? isDefault,
  }) {
    return Address(
      id: id ?? this.id,
      label: label ?? this.label,
      governorate: governorate ?? this.governorate,
      city: city ?? this.city,
      street: street ?? this.street,
      building: building ?? this.building,
      phone: phone ?? this.phone,
      isDefault: isDefault ?? this.isDefault,
    );
  }
}

const UserProfile kCurrentUser = UserProfile(
  firstName: 'Omar',
  lastName: 'Hassan',
  email: 'omar.hassan@example.com',
  phone: '01012345678',
  memberSince: 'Mar 2024',
);

const List<Address> kMockAddresses = <Address>[
  Address(
    id: 'addr-1',
    label: 'Home',
    governorate: 'Cairo',
    city: 'Zamalek',
    street: '12 El Nil St',
    building: 'Building 4, Apt 7',
    phone: '01012345678',
    isDefault: true,
  ),
  Address(
    id: 'addr-2',
    label: 'Work',
    governorate: 'Cairo',
    city: 'New Cairo',
    street: '90th North St',
    building: 'Office 302',
    phone: '01198765432',
  ),
];

const List<String> kGovernorates = <String>[
  'Cairo',
  'Giza',
  'Alexandria',
  'Qalyubia',
  'Port Said',
  'Dakahlia',
];
