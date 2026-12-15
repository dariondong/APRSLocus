import 'package:aprslocus/data/platform/serial_win32.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('COM 路径规范化', () {
    test('裸 COM 名补上设备命名空间前缀', () {
      expect(windowsComPath('COM3'), r'\\.\COM3');
      expect(windowsComPath('COM10'), r'\\.\COM10');
    });

    test('已有前缀的原样返回（不会重复叠加）', () {
      expect(windowsComPath(r'\\.\COM7'), r'\\.\COM7');
    });

    test('两端空白会被去掉', () {
      expect(windowsComPath('  COM5 '), r'\\.\COM5');
    });
  });

  group('Win32 错误码转可读文字', () {
    test('常见错误都有明确说明', () {
      expect(win32ErrorText(5), contains('ACCESS_DENIED'));
      expect(win32ErrorText(5), contains('占用'));
      expect(win32ErrorText(2), contains('没有这个串口'));
      expect(win32ErrorText(1167), contains('未连接'));
    });

    test('没登记的错误码也带上原始数字，便于上报', () {
      expect(win32ErrorText(12345), contains('12345'));
    });
  });
}
