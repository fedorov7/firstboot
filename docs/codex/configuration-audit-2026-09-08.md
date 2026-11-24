# Codex: аудит и настройка от 2026-09-08

> Актуализация 2026-11-24. Предыдущие результаты сохранены ниже.

## Актуализация 2026-11-24

Локально проверен Codex CLI **0.171.0**. В релизе **0.172.0** добавили
автодополнение аргументов slash-команд, навигацию по ссылкам на чаты и
отложенный запуск необязательных stdio MCP с кэшированным списком инструментов.
Последнее полезно для CLI-сессий, где вспомогательный MCP нужен лишь иногда.
[Релиз 0.172.0](https://github.com/openai/codex/releases/tag/rust-v0.172.0)

| Сценарий | Настройки firstboot |
| --- | --- |
| Новая конфигурация | GPT-6.2 Sol, `medium` |
| `--profile deep`, reviewer и architect | GPT-6.2 Sol, `high` |
| `--profile lean` и лёгкие агенты Linux/macOS | GPT-6.1 Terra, `medium` |
| `--profile lean` и лёгкие агенты Windows | GPT-6 Luna, `high` |
| `--profile astra` на Linux | GPT-6.2 Astra, `medium` |

Sol используется для повседневной разработки, а Astra доступна для сложных
задач по явному выбору. На macOS и Windows Astra можно выбрать через
`codex -m gpt-6.2-astra` или `/model`. Для новых настроек рекомендуется CLI
0.171.0 или новее. Доступность зависит от аккаунта и workspace.
[Модели Codex](https://learn.chatgpt.com/docs/models)

README теперь отражает фактическое поведение provisioning. Профили
наследуют состояние MCP из базовой конфигурации, поэтому `deep` не включает
отключённые серверы. Linux и macOS используют `auto_review` для новых
настроек, Windows использует `user`. Повторный запуск с обычными параметрами
сохраняет личный выбор модели и слотов.

### Пресеты для повседневных задач

Все платформы устанавливают один общий
[`firstboot-dev.config.toml`](../../codex/firstboot-dev.config.toml), если
включено управление профилями. После `codex --profile firstboot-dev`
меню `/presets` показывает `1` для ревью, `2` для запуска выборочных
проверок, `3` для диагностики сбоя из текущего чата. Профиль накладывает
слоты 1–3 на настройки текущего запуска. Личные слоты в остальных позициях
также доступны. Пресеты появились в 0.164.0 и используют обычные подсказки и
slash-команды. Можно сохранить текущий выбор модели или разрешений через
меню, которое запишет соответствующую slash-команду в слот.
[Релиз с пресетами](https://github.com/openai/codex/releases/tag/rust-v0.164.0),
[справочник команд](https://learn.chatgpt.com/docs/developer-commands#reuse-prompts-and-commands-with-presets)

### Возможности для следующих задач

| Возможность | Где использовать |
| --- | --- |
| `/worktree` и `codex --worktree` | Параллельная работа или проба альтернативного исправления в отдельном Git worktree. |
| `/goal` | Длительные миграции с проверяемым результатом. Например, обновить зависимость и добиться успешного прогона конкретного набора тестов. |
| Экспериментальный `prevent_idle_sleep` | Длинная сборка на ноутбуке, который иначе может уснуть. Включать на нужный запуск через `codex --enable prevent_idle_sleep` или через `/experimental`. |
| Проектные hooks | Пилот для короткой, детерминированной проверки конкретного репозитория. Хук следует проверять вместе с командой и её политикой доверия. |
| Beta permission profiles и экспериментальный `network_proxy` | Пилот для проекта, которому нужен доступ к нескольким известным реестрам пакетов. Профили требуют миграции с legacy `sandbox_mode`, а прокси фильтрует сеть команд. |

[Команды CLI](https://learn.chatgpt.com/docs/developer-commands),
[флаги конфигурации](https://learn.chatgpt.com/docs/config-file/config-reference),
[hooks](https://learn.chatgpt.com/docs/hooks),
[permission profiles](https://learn.chatgpt.com/docs/permissions)

Экспериментальные флаги оставлены выключенными по умолчанию. Новые пресеты
используют действующие sandbox, approval policy и MCP текущей сессии.

### Проверки

- Ansible `--syntax-check`, план задач `--tags codex` и изолированное применение
  config-задач для новой и существующей конфигурации. Повтор даёт `changed=0`.
- Отображение трёх пресетов в меню TUI Codex 0.171.0 вместе с отдельным личным
  слотом проверен на временном `CODEX_HOME`. Модельные запросы не выполнялись.
- Bash-тесты defaults, TOML-транзакций и 142 решения правил execpolicy.
  Проверены macOS helpers в Bash на Linux. Нативное выполнение PowerShell
  и полный provisioning рабочих станций остались за пределами этих проверок.
- `test_policy_hardening.sh` останавливается на ожидании старой macOS-миграции
  правила `git gc --prune`. Та же ошибка воспроизводится на исходном HEAD.

## Актуализация 2026-10-13

Проверен установленный Codex CLI **0.158.0**. Сопоставлены последние коммиты
`b917ef0` / `a995567` и официальные
[изменения продукта](https://learn.chatgpt.com/docs/changelog),
[справочник конфигурации](https://learn.chatgpt.com/docs/config-file/config-reference),
[модели](https://learn.chatgpt.com/docs/models),
[профили](https://learn.chatgpt.com/docs/config-file/config-advanced#profiles) и
[Auto-review](https://learn.chatgpt.com/docs/sandboxing/auto-review).

GPT-6.1 Sol появился в changelog 29 сентября, Ultrafast — 8 октября.
Доступность зависит от аккаунта и клиента. Ultrafast не включён: это отдельный
выбор скорости и расхода. Terra пока поддерживается, поэтому lean и лёгкие
субагенты сохраняют её. Основной preset новых установок Linux/macOS и deep
обновлены до `gpt-6.1-sol`; Windows уже использует его.

Последние Windows-изменения правильно сохраняют существующие предпочтения и
убирают устаревший `sandbox_private_desktop`. Найденное расхождение устранено
для Linux/macOS: повторное provisioning сохраняет существующий `config.toml`
(включая намеренно отсутствующие параметры) и пользовательские rules.
Linux выполняет точечную очистку некорректно размещённых параметров и retired
`features.steer`; последний подтверждён как `removed` через `codex features list`.

Для намеренного повторного применения defaults используются
`-e codex_manage_existing_config=true` в Ansible и
`CODEX_MANAGE_EXISTING_CONFIG=1` в macOS bootstrap. Это также включает управление
MCP и app preferences. На существующей macOS-конфигурации флаги `--codex-model`
и другие параметры defaults нужно сочетать с этой переменной окружения.
Сброс rules — отдельный opt-in: `codex_reset_rules=true` / `CODEX_RESET_RULES=1`.
Это параметры provisioning, а не новые требования подтверждения действий агента.
Модельные profiles и определения custom agents остаются управляемыми файлами.

Все модельные profiles теперь содержат только модель, reasoning и verbosity.
Они наследуют разрешения, service tier, web search и MCP из основной конфигурации.
macOS deep больше не включает отключённые MCP и не меняет app permissions.
Новые Linux/macOS defaults используют `workspace-write`, `on-request` и
`auto_review`, включая reviewer для Apps. Существующие app settings сохраняются.
Новые `prompt`-правила, hooks и инструкции с дополнительными подтверждениями
не добавлены; сеть и writable roots не расширены.

### Применено к текущей Linux-установке

- Основная модель **Astra/medium**, `service_tier=default`, permissions, MCP,
  skills и rules сохранены.
- Удалён неработающий `features.steer`; `unified_exec` сохранён.
- Из lean/deep/astra убраны переопределения разрешений, service tier и поиска.
- Deep, reviewer-deep и architect-deep используют **GPT-6.1 Sol/high**.
- Сохранены два вспомогательных потока и `max_depth=1`.
- Шесть изменённых файлов скопированы в резервный каталог
  `~/.codex/backups/config-review-20261013-124037` перед заменой.

### Проверки актуализации

- `ANSIBLE_LOCAL_TEMP=/tmp/firstboot-ansible ansible-playbook site.yml --syntax-check`.
- `python3 tests/shell/test_codex_local_preferences.py`: изолированное применение
  Linux config-задач, fresh/existing, повтор `changed=0`, явное применение defaults;
  выполнение macOS profile helper и проверка пропуска записи существующего config.
  Тест запускался вне sandbox, поскольку локальный RPC Ansible внутри него не стартует.
- `python3 tests/shell/test_codex_platform_rules.py` и
  `bash tests/shell/test_codex_rules.sh`: 142 решения execpolicy без исполнения команд.
- `bash tests/shell/test_codex_config_transaction.sh` и
  `bash tests/shell/test_codex_token_budget_defaults.sh`.
- `bash -n macos/modules/codex.sh macos/bootstrap.sh`;
  `shellcheck -S warning macos/modules/codex.sh`.
  Проверка bootstrap дополнительно выявила два прежних предупреждения
  SC2034 (`REPO_ROOT`) и SC2155 (`backup`); эти строки не менялись.
- Реальный `codex app-server --strict-config` с `config/read` подтвердил основную
  конфигурацию. Каждый profile загружен через `codex --profile NAME mcp list`;
  его модельные overrides отдельно проверены через app-server `-c` и `config/read`
  (app-server сам не принимает `--profile`). Модельные запросы не выполнялись.
- Повторное локальное применение подготовленных файлов: `changed=0`.

Полное provisioning с установкой внешних skills и пакетов не запускалось.
Нативные Windows/macOS sandbox и доступность модели через inference не проверялись.

---


Проверена локальная установка Codex CLI 0.153.4. Изменения относятся к Linux-роли
и текущему `~/.codex`; Windows/macOS provisioning не изменяется.

## Модели и лимиты

| Запуск | Модель | Reasoning | Назначение |
| --- | --- | --- | --- |
| `codex` / `codex --profile lean` | gpt-5.6-terra | medium | Обычная разработка и отладка |
| `codex --profile deep` | gpt-5.6-sol | high | Сложный анализ и review |
| `codex --profile astra` | gpt-6-astra | medium | Наиболее сложные задачи через несколько этапов |

Terra выбрана пользователем как основная. Astra остаётся доступна отдельным
профилем. По умолчанию ответы краткие, `service_tier = "default"`.
Профили моделей больше не включают memory, sequential-thinking, fetch и
Context7 автоматически. Два документационных MCP остаются включены.

Начинать с одного вспомогательного агента только при наличии независимой задачи.
Настроен предел двух одновременно открытых вспомогательных потоков; основная
ветка в этот предел не входит. Разведка, документация и тесты — Terra; сложное
review и архитектура — Sol/high. Глобальные инструкции запрещают рекурсивное
делегирование и автоматический этап knowledge-curator для каждой задачи.

Это уменьшает необязательные вызовы и контекст, но не обещает определённый процент
экономии: расход зависит от задачи, reasoning, тарифа и активных настроек клиента.
Auto-review тоже выполняет отдельную работу; документация не устанавливает здесь
универсальную стоимость одного рассмотрения.

Официальные основания: [модели](https://developers.openai.com/codex/models),
[настройки](https://learn.chatgpt.com/docs/config-file/config-reference).

## Автономность и правила: уточнённый профиль

После обратной связи пользователя строгая база из восьми правил заменена
профилем доверенной разработки с широким набором `allow`:

- Git: чтение, `add`, обычный `commit`, `fetch`.
- SSH и передача файлов: `ssh`, `sshpass`, `scp`, `sftp`, `rsync`.
- Сборки и тесты: Make/Just/Ninja/CMake, Cargo, npm/pnpm/yarn, pytest, west build.
- Компиляторы, редактирование и копирование файлов, установка утилит через
  пользовательские пакетные менеджеры и конкретные команды `sudo ... install` /
  `sudo pacman -S`.
- Исследование: GDB/LLDB, strace/ltrace, perf, Valgrind, binutils и диагностика
  процессов; `uv run` для проектных аналитических утилит.

`prompt` оставлен для удаления (`rm` и аналоги), rebase/reset/clean и других
опасных Git-операций, публикации, удаления пакетов, опасных системных действий
и записи/сброса аппаратуры. `git commit --amend` с флагом сразу после подкоманды
также направляется на review. `prompt` обрабатывает настроенный auto-review.
Sandbox `workspace-write` и `approvals_reviewer = "auto_review"` сохранены.

Это профиль доверия инструментам, а не строгая защита от произвольного кода:
GDB, Perl, сборочные сценарии и Git hooks могут выполнять команды. SSH получает
целиком удалённую строку: локальное правило `rm` её не проверяет. Поздний флаг
`git commit -m message --amend` тоже нельзя надёжно отфильтровать одним префиксом.
AGENTS.md требует проверять полный смысл действия, включая `rsync --delete`,
удалённое удаление и переписывание истории, и получать недостающую авторизацию.
Эти ограничения явно покрыты тестами как ограничения формата, а не как гарантии.

Для Git агент использует `workdir` вместо `git -C`; общего `allow git` нет.
Обычное редактирование, установка утилит и исследование в рамках задачи не требуют
повторного согласования. Доступные allow действуют вне sandbox, поэтому агент
должен соблюдать границы задачи даже при технически доступной записи.
Skills и AGENTS.md сами по себе не меняют разрешения среды.

Linux provisioning управляет `default.rules` целиком с резервной копией.
Дополнительные пользовательские `.rules` также загружаются; backup не должен
оканчиваться на `.rules`. Новые rules не содержат паролей. Настройки разрешений
текущего диалога могут сохраняться до начала новой сессии.

Основания: [правила](https://developers.openai.com/codex/rules),
[auto-review](https://learn.chatgpt.com/docs/sandboxing/auto-review).

## Skills

Сохраняются предметные навыки C++, Rust, Python, pandas/ML pipelines, SQL, MCP/API,
документации, DevOps, безопасной реализации, PDF, Playwright, Jupyter, CLI,
а также systematic-debugging, verification-before-completion и receiving-code-review.
Пользовательский `mik32-debugging` сохраняется.

Отключаются 10 пересекающихся или узких skills: test-driven-development,
requesting-code-review, writing-skills, karpathy-guidelines, database-optimizer,
security-reviewer, legacy-modernizer, spec-miner, fine-tuning-expert, winui-app.
Причина — обязательные цепочки процедур, дублирование активных навыков либо отсутствие
потребности в повседневной Linux/embedded-разработке. Это выбор стартового набора,
а не утверждение о низком качестве этих skills.

В текущей установке используются `[[skills.config]] enabled = false`, без удаления
исходников. Для повторного включения удалить путь из `codex_disabled_skill_paths`
и вернуть название в соответствующий список установки в `group_vars/all.yml`.
При следующем provisioning исключённые управляемые symlink могут быть удалены;
репозитории источников при этом сохраняются. Системные и plugin skills не редактируются.
Текст сторонних skills не обновляется вслепую из HEAD: в рамках изменения
актуализирован выбор активных skills, а не версии всех внешних репозиториев.

Не установлен искусственно маленький лимит каталога: он может скрыть полезный skill.
Codex использует progressive disclosure: в начальный контекст попадают метаданные,
полный текст читается при применении. Сокращение процедурных skills уменьшает прежде
всего ненужные загрузки и цепочки действий.
[Официальное описание skills](https://developers.openai.com/codex/skills).

## Проверки

- `ANSIBLE_LOCAL_TEMP=/tmp/firstboot-ansible ansible-playbook site.yml --syntax-check`
- `bash tests/shell/test_codex_token_budget_defaults.sh`
- `bash tests/shell/test_codex_rules.sh` — 56 проверок реального execpolicy, без исполнения команд.
- Изолированное применение изменённых config-задач роли через Ansible и повтор для idempotency.
- TOML parsing и `codex app-server --strict-config` с `config/read`, без запроса к модели.

Полная роль `--tags codex` устанавливает/обновляет внешние skill-репозитории и может
менять другие настройки. Для этой миграции проверяются и применяются конкретные
изменённые конфигурационные задачи, без полного provisioning рабочей станции.

## Первоначальное применение (до уточнения allow)

Применены семь файлов в `~/.codex`: `config.toml`, `lean.config.toml`,
`deep.config.toml`, `astra.config.toml`, `config.permissions.example.toml`,
`AGENTS.md`, `rules/default.rules`. Резервная копия:
`~/.codex/backups/config-review-20260908-072120` (каталог `0700`, файлы `0600`).

Реальный `config/read` подтвердил Terra/medium, `auto_review`, `workspace-write`,
два вспомогательных потока и `max_depth = 1`. `skills/list` сообщил об отключении
всех десяти выбранных навыков, без ошибок обнаружения; `mik32-debugging` существует.
Повторное применение подготовленных файлов не изменило состояние.
Изолированный повтор Ansible: `ok=8 changed=0 failed=0`.
Проверена также миграция старого `agents.max_threads` в актуальный параметр.

Полная автономная модельная сессия с внешними операциями не запускалась:
проверены конфигурация, загрузка skills и решения rules, а не гарантированное
одобрение reviewer всех будущих действий. Изменения firstboot оставлены локально,
без commit/push. Репозиторный `AGENTS.md` изменён локально, но исключён существующим
`.gitignore`; воспроизводимый глобальный текст находится в Linux-роли.
