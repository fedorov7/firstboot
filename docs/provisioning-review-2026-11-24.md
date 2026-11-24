# Ревью установок firstboot от 24 ноября 2026

Обновление охватывает Ansible для Arch Linux, Bash и Homebrew для macOS, PowerShell и WinGet для Windows. Основные изменения касаются воспроизводимости установки, сохранения пользовательского состояния и скорости штатных рабочих процессов.

| Область | Изменения и проверенные зависимости |
| --- | --- |
| База, пакеты и выбор модулей | Arch обновляется через полный системный upgrade, затем ставит пакеты ролей. Homebrew и WinGet устанавливают недостающие пакеты. Bootstrap проверяет явный список модулей перед выполнением. Windows регистрирует также `embedded`, `uefi` и `security_tools`. |
| Shell, Git и SSH | `z` и `zi` работают через zoxide в zsh и PowerShell. zsh включает каталоги пользовательских CLI в PATH. macOS пропускает повторное копирование идентичных dotfiles. SSH-ключи и Git identity остаются пользовательскими настройками. [zoxide](https://github.com/ajeetdsouza/zoxide#installation) |
| Neovim | Повторный запуск сохраняет существующий негитовый конфиг. AstroNvim клонируется при пустом назначении и обновляется из существующего checkout. На macOS используются XDG-каталоги, при их отсутствии действуют стандартные пути. Очистка включается явным параметром. |
| Node.js и Lua | Новый nvm ставится с тега **v0.41.0**, переход с существующего — по `nvm_update_enabled=true` или `--nvm-update`. Node продолжает выбираться из LTS через nvm/fnm. Windows проверяет завершение команд fnm. Lua берётся из системного менеджера пакетов. [Релиз nvm](https://github.com/nvm-sh/nvm/releases/tag/v0.41.0) · [Линии Node.js](https://nodejs.org/en/about/previous-releases) |
| Python и ML | Обычный модуль ставит Python **3.14** через uv, версия настраивается на всех трёх ОС. `ty` доступен рядом с Pyright и mypy. Отдельное ML-окружение использует 3.12 по умолчанию. Windows предлагает опциональный `torch-auto` для подбора индекса PyTorch по драйверу. [Выпуски Python](https://www.python.org/downloads/) · [Подбор PyTorch backend](https://docs.astral.sh/uv/guides/integration/pytorch/#automatic-backend-selection) |
| Rust и CLI | Arch получает nextest, Bacon и Taplo из пакетов. macOS ставит поддерживаемые утилиты через Homebrew и использует Bacon или watchexec для наблюдения за изменениями. На macOS и Windows проверка cargo-edit ищет `cargo-upgrade`. Обычный `cargo add` входит в Cargo. [cargo-edit](https://github.com/killercup/cargo-edit) · [cargo-watch](https://github.com/watchexec/cargo-watch) · [nextest в Homebrew](https://formulae.brew.sh/formula/cargo-nextest) |
| C/C++ и отладка | Arch-пакет `clang` уже содержит clangd и clang-tidy. Убрана ссылка на отсутствующий `clang-tools-extra`. На Windows vcpkg восстанавливает бинарник после незавершённого bootstrap и сообщает об ошибках клонирования, обновления и установки. [Состав пакета Clang](https://archlinux.org/packages/extra/x86_64/clang/files/) |
| Embedded, UEFI и безопасность | Тяжёлые наборы остаются явным выбором. Подготовка debug-probe доступа зависит от платформы. Binwalk v3 берётся из пакетов Arch и Homebrew, для Windows можно использовать upstream-сборку внутри WSL. Сканеры зависимостей, секретов и лицензий устанавливаются через `security_tools`. [Binwalk v3](https://github.com/ReFirmLabs/binwalk) |
| Windows и WSL | `dev_settings` настраивает длинные пути и Explorer. WSL, Dev Drive trust и Sudo выбираются явными параметрами. Arch внутри WSL распознаёт системное ядро даже при отключённой регистрации WSLInterop. [Параметры WSL](https://learn.microsoft.com/en-us/windows/wsl/wsl-config) |
| Codex и Claude | Codex использует профили GPT-6.2 и пресеты из предыдущей актуализации. Свежий Claude устанавливается нативно, на macOS через официальный cask. Существующий `settings.json` сохраняется. Модуль ставит недостающие плагины и настраивает официальный HTTP GitHub MCP со ссылкой на переменную окружения для PAT. [Аудит Codex](codex/configuration-audit-2026-09-08.md#актуализация-2026-11-24) · [Настройка Claude Code](https://code.claude.com/docs/en/setup) · [Установка плагинов](https://code.claude.com/docs/en/plugins/install) · [GitHub MCP для Claude](https://github.com/github/github-mcp-server/blob/main/docs/installation-guides/install-claude.md) |
| CI | Сборки используют checkout 7, setup-python 7 и Gitleaks Action 3 с Node 24. Linux запускает Ansible 2.21 с `community.general` 14 и `community.crypto` 3.5+, тесты сценариев и проверки execpolicy с Codex 0.172.0. macOS проверяет Bash bootstrap, Windows запускает тесты на PowerShell. [checkout](https://github.com/actions/checkout/releases/tag/v7.0.1) · [setup-python](https://github.com/actions/setup-python/releases/tag/v7.1.0) · [Gitleaks](https://github.com/gitleaks/gitleaks-action/releases/tag/v3.0.0) · [community.general](https://github.com/ansible-collections/community.general/releases/tag/14.0.1) · [community.crypto](https://github.com/ansible-collections/community.crypto/releases/tag/3.5.0) |

## Применение обновлений

Установка Python 3.14 добавляет интерпретатор через uv. Проект продолжает выбирать версию через `requires-python` или `.python-version`. При переходе ML-окружения на другой интерпретатор или backend используйте новый путь окружения и проверьте зависимости старого ноутбука перед переключением.

Для Node.js обновите nvm выбранным параметром и переустановите глобальные npm-пакеты в нужной линии Node, если меняете эту линию. Для существующего Claude используйте механизм обновления его установки. В macOS при наличии старого Binwalk в uv проверьте `command -v binwalk` и `binwalk --version`, чтобы увидеть, какой бинарник выбирает shell.

## Проверка

- Ansible 2.21.5 загрузил playbook с `community.general` 14.0.1 и `community.crypto` 3.5.0. Все 116 имён пакетов Arch разрешились по локальной базе pacman.
- Изолированные прогоны подтвердили повторное применение Neovim и Codex с `changed=0`, явное обновление nvm и буквальную передачу ссылки на GitHub PAT в аргументах конфигурации Claude.
- С Codex 0.172.0 проверены 144 решения execpolicy. Bash-тесты и ShellCheck для изменённых модулей прошли.
- PowerShell 7.7.0 на Linux выполнил все 16 тестов и разобрал 22 скрипта Windows. Нативное развёртывание на macOS и Windows требует запуска на целевых ОС.

Сценарии запуска и параметры находятся в [README](../README.md).
