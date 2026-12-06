class Validators {
  Validators._();

  static String? requiredField(String? v) =>
      (v == null || v.trim().isEmpty) ? 'Required' : null;
}
