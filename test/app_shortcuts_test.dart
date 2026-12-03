import 'package:flutter_test/flutter_test.dart';
import 'package:lekas/domain/app_shortcuts.dart';

void main() {
  test('lekas scheme shortcuts resolve, tasks win, unknown is none', () {
    expect(appShortcutRoute('lekas://task/abc-1'), AppShortcutTarget.task);
    expect(appShortcutRoute('lekas://today'), AppShortcutTarget.today);
    expect(appShortcutRoute('lekas://cards'), AppShortcutTarget.cards);
    expect(appShortcutRoute('lekas://quickadd'), AppShortcutTarget.quickAdd);
    expect(appShortcutRoute('lekas://other'), AppShortcutTarget.none);
    expect(appShortcutRoute('https://example.com'), AppShortcutTarget.none);
    expect(appShortcutRoute('not a uri'), AppShortcutTarget.none);
  });
}
