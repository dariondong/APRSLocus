import 'dart:ffi';

String? deviceAbi() {
  final a = Abi.current();
  if (a == Abi.androidArm64) return 'arm64-v8a';
  if (a == Abi.androidArm) return 'armeabi-v7a';
  if (a == Abi.androidX64) return 'x86_64';
  return null;
}
