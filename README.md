# Финансовый журнал

> **Лабораторная работа по дисциплине «Рефакторинг программного обеспечения»**

## Описание проекта

Flutter-приложение ведёт журнал доходов и расходов. Операции сохраняются в SQLite. Их можно фильтровать по месяцу и категории, просматривать итоги и статистику расходов, а также экспортировать журнал в CSV.

**Цель работы** — восстановить исходную архитектуру, выявить запахи кода и проверить поведение приложения до и после рефакторинга.

## Диаграммы классов

### Было

Диаграмма показывает все 11 классов из `lib/` на первом коммите `41717f9` и основные связи между ними.

```mermaid
classDiagram
    direction TB
    class FinanceApp
    class HomeScreen
    class HomeScreenState["_HomeScreenState"]
    class OperationFormScreen
    class OperationFormScreenState["_OperationFormScreenState"]
    class StatisticsScreen
    class FinanceState
    class FinanceCalculator
    class FinanceRepository
    class FinanceDatabase
    class FinanceOperation

    FinanceApp ..> HomeScreen
    HomeScreen ..> HomeScreenState
    HomeScreenState *-- FinanceState
    HomeScreenState ..> OperationFormScreen
    HomeScreenState ..> StatisticsScreen
    OperationFormScreen ..> OperationFormScreenState
    OperationFormScreen --> FinanceOperation
    OperationFormScreenState ..> FinanceOperation
    StatisticsScreen --> FinanceState
    FinanceState --> FinanceRepository
    FinanceState ..> FinanceCalculator
    FinanceState --> FinanceOperation
    FinanceCalculator ..> FinanceOperation
    FinanceRepository --> FinanceDatabase
    FinanceRepository ..> FinanceOperation
```

`main()` запускает `FinanceApp`. Главный экран открывает форму операций и статистику. `FinanceState` управляет фильтрами и передаёт расчёт итогов в `FinanceCalculator`. Репозиторий преобразует записи SQLite в `FinanceOperation`, а состояние сохраняет выбранную валюту через `SharedPreferences`.

[Исходники диаграммы](https://github.com/wepopbottles/lab8_finance_journal/tree/41717f90f8dedb9ba1cc0d27e8fa0a6cf7905742/lib)

### Стало

Диаграмма показывает все 12 классов, перечисление `OperationType`, каталог категорий, отбор операций и подготовку CSV по коду из `lib/` на коммите `bcc2b88` ветки `final/refactored`.

```mermaid
classDiagram
    direction TB
    class FinanceApp
    class HomeScreen
    class HomeScreenState["_HomeScreenState"]
    class OperationFormScreen
    class OperationFormScreenState["_OperationFormScreenState"]
    class StatisticsScreen
    class FinanceState {
        -_writeAndReload()
    }
    class FinanceCalculator {
        sumByType()
        balance()
        expenseByCategory()
    }
    class FinanceSelection["finance_selection.dart"]
    class FinanceRepository
    class FinanceDatabase
    class FinanceOperation
    class CurrencyPreferences
    class OperationType {
        <<enumeration>>
    }
    class FinanceCategories["finance_categories.dart"] {
        financeCategories
    }
    class FinanceCsvExport["finance_csv_export.dart"] {
        prepareFinanceCsv()
    }

    FinanceApp ..> HomeScreen
    HomeScreen ..> HomeScreenState
    HomeScreenState *-- FinanceState
    HomeScreenState ..> OperationFormScreen : передаёт валюту
    HomeScreenState ..> StatisticsScreen : передаёт валюту
    HomeScreenState ..> FinanceCsvExport
    OperationFormScreen ..> OperationFormScreenState
    OperationFormScreen --> FinanceOperation
    OperationFormScreenState ..> FinanceCategories
    OperationFormScreenState ..> OperationType
    StatisticsScreen --> FinanceState
    FinanceState --> FinanceRepository
    FinanceState ..> FinanceSelection : отбор операций
    FinanceState ..> FinanceCalculator : расчёт статистики
    FinanceState --> FinanceOperation
    FinanceState ..> FinanceCategories
    FinanceState *-- CurrencyPreferences
    FinanceCalculator ..> FinanceOperation
    FinanceRepository --> FinanceDatabase
    FinanceRepository ..> FinanceOperation
    FinanceOperation --> OperationType
    FinanceCsvExport ..> FinanceOperation
```

`FinanceState` делегирует отбор по месяцу и категории функции `selectFinanceOperations()`, а выбор пяти последних операций — `selectRecentFinanceOperations()`. Обе функции находятся в `finance_selection.dart`. По отобранным операциям `FinanceCalculator` считает доходы, расходы, баланс и группирует расходы по категориям.

Добавление, изменение и удаление операций используют приватный метод `FinanceState._writeAndReload()`. Он дожидается успешной записи в репозиторий и затем перечитывает список.

Форма и фильтр журнала используют один каталог категорий. `FinanceState` предоставляет список операций для чтения и делегирует хранение валюты в `CurrencyPreferences`. Главный экран передаёт выбранный символ валюты форме операции и статистике. Он также вызывает `prepareFinanceCsv()` перед отправкой файла. Модель хранит тип операции как `OperationType` и преобразует его в прежнее строковое значение для SQLite.

[Исходники после рефакторинга](https://github.com/wepopbottles/lab8_finance_journal/tree/bcc2b88b7f49c610b9956540280c1f80b9b242e1/lib)

## Запахи кода в исходной версии

Каждая строка соответствует одному будущему Issue. Проявления одного запаха можно показать отдельными блоками с кодом до и после.

| № | Запах | Где проявляется и что можно изменить |
| --- | --- | --- |
| 1 | Одержимость элементарными типами | Тип операции задаётся строками `«Доход»` и `«Расход»` в модели, форме и расчётах. Ввести перечисление и сохранить прежние значения в SQLite и CSV. Строка `«Все категории»` служит подписью и признаком отсутствия фильтра. Отделить эти роли. |
| 2 | Повторяющийся код | `FinanceState` и `_OperationFormScreenState` содержат одинаковый список категорий операций. Задать один каталог категорий, а пункт сброса фильтра добавлять только в фильтре. |
| 3 | Нарушение инкапсуляции | Публичный список `FinanceState.operations` можно заменить или изменить в обход репозитория и уведомлений экрана. Сделать его приватным и сохранить доступ для чтения, в том числе для экспорта. |
| 4 | Смешение обязанностей | `_HomeScreenState.exportCsv()` формирует строки CSV, пишет временный файл и открывает системное меню отправки. Выделить подготовку файла из экрана, сохранив столбцы и кодировку. `FinanceState` также напрямую читает и записывает настройку валюты. Выделить хранение настройки, сохранив ключ и значения. |
| 5 | Длинный метод | `_HomeScreenState.build()` собирает команды экрана и содержимое журнала, включая итоги, фильтры и список операций. Выделить именованные методы для крупных частей экрана. |

В первом коммите форма и статистика показывали рубли даже при выборе другой валюты. Это отдельный дефект поведения. В истории `main` уже есть [исправление отображения валюты](https://github.com/wepopbottles/lab8_finance_journal/commit/ab908a4) и [типизация операций из предыдущего цикла](https://github.com/wepopbottles/lab8_finance_journal/commit/b1f6f63).

## Инструкция по запуску

Нужны Flutter SDK с Dart 3.10 или совместимой версией Dart 3 и устройство или эмулятор с поддержкой `sqflite`.

```bash
flutter pub get
flutter run
```

### Проверка

```bash
flutter test
flutter analyze
```
