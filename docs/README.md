# myMoldcell Maestro ATF — starter structure

Стартовый каркас Automated Testing Framework (ATF) для UI-тестирования myMoldcell с помощью Maestro.

## 1. Структура проекта

```text
myMoldcell-maestro-atf/
├── .maestro/
│   ├── config.yaml                 # Обнаружение тестовых Flow и порядок выполнения
│   ├── flows/
│   │   ├── smoke/                  # Быстрые проверки перед/после сборки
│   │   │   └── app/
│   │   │       └── verify_app_launch.yaml
│   │   └── regression/             # Полная функциональная регрессия
│   │       ├── auth/
│   │       ├── account/
│   │       ├── services/
│   │       ├── payments/
│   │       ├── family_group/
│   │       ├── megogo/
│   │       └── settings/
│   ├── subflows/                   # Переиспользуемые шаги; не запускаются отдельно
│   │   ├── common/
│   │   └── auth/
│   ├── templates/                  # Заготовки; не запускаются автоматически
│   └── data/                       # Правила и описания тестовых данных
├── scripts/
│   ├── run-smoke.sh
│   ├── run-regression.sh
│   └── run-all.sh
├── artifacts/maestro/              # Локальное место для будущих отчетов
├── .gitignore
└── README.md
```

## 2. Что уже добавлено

- `config.yaml` включает только `flows/smoke/**` и `flows/regression/**`. Поэтому файлы из `subflows/` и `templates/` не будут случайно распознаны как самостоятельные тесты.
- `verify_app_launch.yaml` — минимальный технический smoke-flow: запускает debug-сборку через общий subflow. Это проверка запуска приложения, а не полноценная проверка бизнес-функциональности.
- `subflows/common/launch_app.yaml` и `relaunch_app.yaml` — примеры повторно используемых последовательностей.
- `templates/` содержит шаблоны для будущих тестов. Перед копированием в `flows/` замените все `REPLACE_...` и `TODO` на реальные accessibility ID, тексты и ожидаемые результаты приложения.
- Скрипты запускают тесты по тегам `smoke` и `regression`.

## 3. Запуск

Предварительные условия:
1. Установлен Maestro CLI.
2. Android Emulator или реальное Android-устройство подключено и доступно через ADB.
3. Debug APK установлен на устройство.
4. Package name установленной сборки соответствует `md.moldcell.selfservice.debug`.

Из корня проекта:

```bash
# Smoke
./scripts/run-smoke.sh

# Regression
./scripts/run-regression.sh

# Все найденные тесты
./scripts/run-all.sh
```

Можно также запустить отдельный flow:

```bash
maestro test .maestro/flows/smoke/app/verify_app_launch.yaml
```

## 4. Как добавлять тесты

1. Выберите функциональную папку, например `.maestro/flows/regression/family_group/`.
2. Скопируйте подходящий файл из `.maestro/templates/`.
3. Назовите файл по проверяемому поведению, например `verify_member_can_be_removed.yaml`.
4. Укажите один основной бизнес-сценарий на Flow.
5. Добавьте корректные `name` и `tags` (`regression` и тег функции).
6. Общие последовательности (открытие приложения, авторизация, переходы) выносите в `subflows/` через `runFlow`.
7. Добавьте явные проверки ожидаемого результата через `assertVisible`, `assertNotVisible` и другие подходящие assertions.

## 5. Правила проекта

- Имена тестов и `name` должны начинаться с `Verify`.
- Один Flow — один основной бизнес-сценарий.
- Предпочитайте стабильные accessibility ID / resource ID вместо координат и хрупких текстовых локаторов.
- Не дублируйте одинаковые шаги: выносите общую логику в subflows.
- Тестовые данные отделяйте от тестовых шагов.
- Не храните реальные пароли, OTP, токены и персональные данные в репозитории.
- Не используйте PROD для destructive-тестов; для таких проверок выделяйте STG-аккаунты и согласованные данные.
- Не добавляйте flow в `flows/`, пока в нём не заменены все шаблонные локаторы и ожидаемые результаты.

## 6. Что нужно адаптировать под проект

- Если package name изменится, обновите `appId` во всех Flow.
- Для iOS потребуется отдельный `appId` (Bundle ID) и проверка системных диалогов на iOS Simulator/устройстве.
- Login/OTP/biometric subflows нужно реализовать после фиксации реального пользовательского пути и тестовых условий.
- CI/CD (GitHub Actions, GitLab CI или корпоративный runner) добавляется отдельным этапом после того, как локальные Smoke и Regression стабильно запускаются.

## 7. Скриншоты и диагностика в CI

Maestro сохраняет скриншоты и другие материалы запуска в каталог, указанный через `--test-output-dir`. В GitHub Actions smoke-тесты складывают их в `artifacts/maestro-results/` вместе с JUnit-отчётом и логом Maestro. Шаг загрузки артефактов выполняется даже при ошибке теста.

Чтобы посмотреть экран в момент ошибки: откройте завершённый запуск workflow в GitHub Actions, скачайте артефакт `maestro-smoke-results` и найдите PNG-файлы скриншотов рядом с `report.xml`. Для системных логов Android скачайте `android-emulator-diagnostics`.

## 8. Документация Maestro

- Workspace configuration: https://docs.maestro.dev/maestro-flows/workspace-management/project-configuration
- Test discovery and tags: https://docs.maestro.dev/maestro-flows/workspace-management/test-discovery-and-tags
- `runFlow`: https://docs.maestro.dev/reference/commands-available/runflow
