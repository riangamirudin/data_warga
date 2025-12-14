import 'package:json_annotation/json_annotation.dart';
import '../../../domain/entities/user_entity.dart';
import 'base_model.dart';

part 'user_model.g.dart';

@JsonSerializable()
class UserModel extends BaseModel<UserEntity> {
  final String id;
  final String name;
  final String email;
  final String? phone;

  const UserModel({
    required this.id,
    required this.name,
    required this.email,
    this.phone,
  });

  factory UserModel.fromJson(Map<String, dynamic> json) =>
      _$UserModelFromJson(json);

  Map<String, dynamic> toJson() => _$UserModelToJson(this);

  @override
  UserEntity toEntity() {
    return UserEntity(
      id: id,
      name: name,
      email: email,
      phone: phone,
    );
  }

  @override
  List<Object?> get props => [id, name, email, phone];
}

