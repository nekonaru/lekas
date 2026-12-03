/// A small typed failure instead of `catch (_)`. The UI can tell "nothing
/// there yet", "the file is broken", "a permission was denied" and "something
/// went wrong on the network" apart, so it can show a useful message instead
/// of one generic snackbar.
library;

sealed class AppFailure {
  const AppFailure(this.message);

  /// Human readable, not shown raw; the UI maps the type to localized copy.
  final String message;
}

/// The requested data does not exist (a missing task, an empty deck).
class AppNotFound extends AppFailure {
  const AppNotFound(super.message);
}

/// A file or payload is corrupt, truncated or not in the expected format.
class AppInvalidData extends AppFailure {
  const AppInvalidData(super.message);
}

/// The app or user lacks permission (notifications, exact alarm, files).
class AppPermissionDenied extends AppFailure {
  const AppPermissionDenied(super.message);
}

/// Storage or a platform call failed.
class AppStorageFailure extends AppFailure {
  const AppStorageFailure(super.message);
}

/// Anything not modelled above.
class AppUnknownFailure extends AppFailure {
  const AppUnknownFailure(super.message);
}

/// Wraps a thrown object as a typed [AppFailure], keeping a known type.
AppFailure asAppFailure(Object error) {
  if (error is AppFailure) return error;
  return AppUnknownFailure(error.toString());
}

/// A tiny result wrapper so callers do not throw across layer boundaries.
sealed class AppResult<T> {
  const AppResult();
}

class AppOk<T> extends AppResult<T> {
  const AppOk(this.value);

  final T value;
}

class AppErr<T> extends AppResult<T> {
  const AppErr(this.failure);

  final AppFailure failure;
}

/// Runs [body], converting a thrown object to [AppErr]. Rethrows nothing.
Future<AppResult<T>> runCatching<T>(Future<T> Function() body) async {
  try {
    return AppOk(await body());
  } on AppFailure catch (failure) {
    return AppErr<T>(failure);
  } catch (error) {
    return AppErr<T>(asAppFailure(error));
  }
}
