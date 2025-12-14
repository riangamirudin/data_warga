import '../errors/exceptions.dart';
import '../errors/failures.dart';

extension ExceptionToFailure on Exception {
  Failure toFailure() {
    if (this is ServerException) {
      return ServerFailure((this as ServerException).message);
    } else if (this is NetworkException) {
      return NetworkFailure((this as NetworkException).message);
    } else if (this is CacheException) {
      return CacheFailure((this as CacheException).message);
    } else if (this is UnauthorizedException) {
      return UnauthorizedFailure((this as UnauthorizedException).message);
    } else {
      return ServerFailure(toString());
    }
  }
}

