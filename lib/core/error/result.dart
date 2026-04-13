/// Result wrapper for handling success/error states
/// Alternative to dartz package for simpler dependency management
class Result<T> {
  final T? data;
  final String? error;

  const Result.success(this.data) : error = null;
  const Result.error(this.error) : data = null;

  bool get isSuccess => data != null;
  bool get isError => error != null;

  R when<R>({
    required R Function(T data) success,
    required R Function(String error) error,
  }) {
    if (isSuccess) {
      return success(data as T);
    }
    return error(this.error ?? 'حدث خطأ غير معروف');
  }
}
