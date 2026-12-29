# mpv Update on Exit

Обновление [сборок shinchiro](https://github.com/shinchiro/mpv-winbuild-cmake/releases)
для **Windows x64**. После просмотра mpv проверяет срок обновления при
выходе. По умолчанию раз в неделю проверяются mpv и FFmpeg. Во время
просмотра нет сетевых запросов от этого плагина.

**[Скачать ZIP](https://github.com/vyragosa/mpv-update-on-exit/releases/latest/download/mpv-update-on-exit.zip)** · [Настройки](windows/settings.xml) · [Сценарий обновления](windows/update-mpv.ps1)

## Установка

Используйте отдельную папку со сборкой mpv x86_64, в которую у вас есть
право записи. Нужны Windows PowerShell, системные `curl.exe` и `tar.exe`
с поддержкой 7z. Для установки через менеджер пакетов оставьте обновление
менеджеру. В [готовом профиле](https://github.com/vyragosa/mpv-config)
этот плагин уже есть при установке с `-PlayerDir`.

1. Закройте плеер. Распакуйте архив в отдельную папку, изучите
   [установщик](install.ps1) и откройте PowerShell в этой папке.
2. Подставьте путь к папке с `mpv.exe`. Сначала посмотрите план,
   затем выполните установку.

   ```powershell
   powershell.exe -NoProfile -ExecutionPolicy RemoteSigned -File .\install.ps1 -PlayerDir 'D:\mpv' -WhatIf
   powershell.exe -NoProfile -ExecutionPolicy RemoteSigned -File .\install.ps1 -PlayerDir 'D:\mpv'
   ```

3. Если уже есть другой `updater.bat` или изменённый скрипт, сравните
   файлы. Для замены с резервной копией добавьте `-Replace`.
   Существующий `settings.xml` сохраняется.
4. Запустите проверку без замены файлов из папки плеера.

   ```powershell
   powershell.exe -NoProfile -ExecutionPolicy RemoteSigned -File .\update-mpv.ps1 -CheckOnly
   ```

[Lua-скрипт](scripts/player-update.lua) устанавливается в `scripts` внутри
существующей `portable_config` или в `%APPDATA%\mpv\scripts`. Остальные три
файла из `windows` устанавливаются рядом с `mpv.exe`. В режиме `--config-dir`
путь `~~exe_dir/` может быть пустым, тогда автоматическая проверка пропускается.
Для ручного запуска используйте `updater.bat` в папке плеера.

## Настройки и запуск

| Параметр в `settings.xml` | По умолчанию | Назначение |
|---|---|---|
| `channel` | `weekly` | Интервал между проверками. `daily` означает раз в день |
| `arch` | `x86_64` | Поддерживаемая архитектура |
| `getffmpeg` | `true` | Обновлять `tools\ffmpeg.exe` в профиле mpv. `false` отключает |
| `autodelete` | `true` | Удалять скачанные архивы. `false` оставляет копии рядом с mpv |

Для внеплановой проверки можно добавить строку в `input.conf`.

```text
F10 script-binding player_update/check
```

Повторное нажатие до закрытия плеера отменяет внеплановый запрос.
Проверка по расписанию сохраняется. При ручном запуске из переносной
установки укажите `-ToolsDir '.\portable_config\tools'` для `update-mpv.ps1`,
иначе для FFmpeg используется `%APPDATA%\mpv\tools`.

## Что изменяется

Версия определяется по дате файла в UTC и тегу последнего релиза. Перед
распаковкой сценарий сравнивает SHA-256 архива с опубликованной суммой.
Заменяются только файлы сборки, её документация и выбранный FFmpeg.
Если плеер или инструменты заняты, установка откладывается. При ошибке
копирования сценарий пытается восстановить прежние файлы.

Срок следующей проверки и результат последней находятся в `.mpv-update-status`
рядом с плеером. После ошибки обновления повтор планируется через день.

Для отключения удалите `scripts\player-update.lua` и привязку F10, если
добавляли её. Если при установке заменяли прежний обновлятор, верните его
из резервной копии. Удаление скрипта не откатывает установленную версию mpv.

[MIT](LICENSE) · vyragosa
