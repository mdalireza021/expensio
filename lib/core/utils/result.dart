import '../errors/failure.dart';

sealed class Result<S, F extends Failure> {
  const Result();

  bool get isSuccess => this is Success<S, F>;
  bool get isFailure => this is FailureResult<S, F>;

  S get success => (this as Success<S, F>).value;
  F get failure => (this as FailureResult<S, F>).value;

  T fold<T>(T Function(S success) onSuccess, T Function(F failure) onFailure) {
    if (this is Success<S, F>) {
      return onSuccess((this as Success<S, F>).value);
    } else {
      return onFailure((this as FailureResult<S, F>).value);
    }
  }
}

class Success<S, F extends Failure> extends Result<S, F> {
  final S value;
  const Success(this.value);
}

class FailureResult<S, F extends Failure> extends Result<S, F> {
  final F value;
  const FailureResult(this.value);
}
