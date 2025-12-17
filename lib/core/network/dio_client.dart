import '../utils/common_imports.dart';

class DioClient {
  static Dio create() {
    return Dio(
      BaseOptions(
        baseUrl: 'https://api.exchangerate.host',
        connectTimeout: const Duration(seconds: 10),
      ),
    );
  }
}
