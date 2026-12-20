sealed class Result<T> {
  const Result();
}

final class Ok<T> extends Result<T> {
  const Ok(this.value);

  final T value;
}

final class Error<T> extends Result<T> {
  const Error(this.error, [this.stackTrace]);

  final Object error;
  final StackTrace? stackTrace;
}
