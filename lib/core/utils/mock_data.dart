import '../../domain/entities/user_entity.dart';

class MockData {
  // User statis untuk development
  static const UserEntity staticUser = UserEntity(
    id: '1',
    name: 'Admin Desa',
    email: 'admin@desa.com',
    phone: '081234567890',
  );
}

