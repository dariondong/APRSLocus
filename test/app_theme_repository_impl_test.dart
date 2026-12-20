import 'package:aprslocus/domain/repositories/app_theme_repository.dart';
import 'package:aprslocus/ui/theme/app_theme_repository_impl.dart';
import 'package:aprslocus/ui/theme/theme.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('AppThemeRepositoryImpl 管理深色模式并应用主题回调', () {
    var persisted = 0;
    var notified = 0;
    final repo = AppThemeRepositoryImpl(
      material: () => UiMaterial.glass,
      layout: () => UiLayout.sheet,
      liteMode: () => true,
      lightMode: () => false,
      primary: () => null,
      onPersist: () => persisted++,
      onNotify: () => notified++,
    );
    var changed = 0;
    repo.addListener(() => changed++);
    expect(repo.darkMode, isFalse);
    repo.darkMode = true;
    expect(repo.darkMode, isTrue);
    repo.applySavedTheme();
    expect(C.material, UiMaterial.glass);
    expect(C.layout, UiLayout.sheet);
    expect(C.liteMode, isTrue);
    expect(C.lightMode, isFalse);
    repo.persist();
    expect(persisted, 1);
    repo.notifyChanged();
    expect(notified, 1);
    expect(changed, 1);
    repo.loadDarkMode(false);
    expect(repo.darkMode, isFalse);
    repo.darkMode = true;
    repo.reset();
    expect(repo.darkMode, isFalse);
    repo.dispose();
  });
}
