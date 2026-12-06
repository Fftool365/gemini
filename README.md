# Aurora Player

Офлайн-аудиоплеер на Flutter в стиле Apple Music с эффектом Liquid Glass.

## Что внутри
- Сканирование музыки на устройстве через собственный канал `MediaStore` (`android_overlay/MainActivity.kt`), без сторонних плагинов, которые ломали сборку.
- Реальные обложки: миниатюры системы и вшитые в файл картинки, с градиентной заглушкой.
- Liquid Glass: плавающий таб-бар с «жидким» индикатором, стеклянный мини-плеер, стеклянные кнопки и поиск, живой фон в цветах обложки.
- Медиатека, поиск, избранное, полноэкранный плеер (перемотка без заиканий, перемешивание, повтор).

## Сборка APK через GitHub
1. Загрузите содержимое архива в корень репозитория (чтобы `pubspec.yaml` и `.github/` лежали в корне, а не во вложенной папке).
2. Вкладка **Actions → Build APK → Run workflow**.
3. Готовый файл: артефакт **aurora-player-apk** → `app-release.apk`.

Папка `android/` создаётся автоматически скриптом `tool/setup_android.sh`.

## Сборка локально
```bash
bash tool/setup_android.sh
flutter pub get
flutter build apk --release
```
Файл: `build/app/outputs/flutter-apk/app-release.apk`.
На Windows запускайте скрипт из Git Bash или выполните шаги из него вручную.
