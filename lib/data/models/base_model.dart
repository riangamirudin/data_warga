import 'package:equatable/equatable.dart';
import '../../domain/entities/base_entity.dart';

abstract class BaseModel<T extends BaseEntity> extends Equatable {
  const BaseModel();
  
  T toEntity();
  
  @override
  List<Object?> get props => [];
}

