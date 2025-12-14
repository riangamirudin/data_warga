import 'base_entity.dart';

class UserEntity extends BaseEntity {
  final String id;
  final String name;
  final String email;
  final String? phone;

  const UserEntity({
    required this.id,
    required this.name,
    required this.email,
    this.phone,
  });

  @override
  List<Object?> get props => [id, name, email, phone];
}

