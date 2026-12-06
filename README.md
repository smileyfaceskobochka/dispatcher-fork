# Модель диспетчера задач операционной системы

[![Linux build](https://github.com/smileyfaceskobochka/dispatcher-fork/actions/workflows/linux.yml/badge.svg)](https://github.com/smileyfaceskobochka/dispatcher-fork/actions/workflows/linux.yml)

Программная модель диспетчера задач для лабораторной работы по дисциплине "Операционные системы"

Руководство пользователя: [HTML](https://alirzaev.github.io/dispatcher/user-manual), [PDF](https://alirzaev.github.io/dispatcher/user-manual.pdf)

Сборки оригинала: https://github.com/alirzaev/dispatcher/releases/latest

# О форке

Это поддерживаемый форк [alirzaev/dispatcher](https://github.com/alirzaev/dispatcher).
Оригинальный репозиторий архивирован и больше не принимает изменения, поэтому
исправления сборочных зависимостей живут здесь.

Цель форка - собрать проект на современной системе: Qt 6, Botan 3, C++20, GCC 13+.
Алгоритмы диспетчеризации и формат файла задания **не изменены**. Изменены только
сборочные зависимости и несовместимые с новыми компиляторами части сторонних
библиотек. Теги форка начинаются с `v0.8.0`; `v0.7.0` и ниже принадлежат
оригиналу.

Проверено на Arch Linux / CachyOS (GCC 16, CMake 4, Qt 6.12, Botan 3.14).
Windows собирается и тестируется в CI (MSYS2 UCRT64); macOS не проверялся -
для него проще использовать сборки из
[релизов оригинала](https://github.com/alirzaev/dispatcher/releases/latest).

# Релизы

Релиз собирается по тегу:

```sh
git tag v0.8.0
git push origin v0.8.0
```

GitHub Actions соберёт:

- `dispatcher-linux-x86_64` — AppImage для `dispatcher` и `taskbuilder`, `SHA256SUMS-linux`;
- `dispatcher-windows-x86_64` — `dispatcher-windows-x86_64.zip` с обоими `.exe`,
  Qt/Botan/MinGW DLL, `SHA256SUMS-windows`.

Windows-сборка идёт через MSYS2 (UCRT64), Linux — через Qt 6, Botan 3 и
`linuxdeploy`.

## Что изменено

- **Botan 3 вместо 2.x.** В `qtutils/cryptography.h` переписаны вызовы, удалённые
  в Botan 3: `HashFunction::create` → `create_or_throw`,
  `get_cipher_mode(name, ENCRYPTION)` → `Cipher_Mode::create_or_throw(name, Cipher_Dir::Encryption)`,
  `process()` теперь принимает `span`, а не `std::string`.

- **`cmake/Modules/FindBotan.cmake`.** Botan 3 убрал umbrella-заголовок
  `botan/botan.h`, поэтому исходный поиск ничего не находил. Теперь ищется
  `botan/cipher_mode.h` в `botan-3`/`botan-2`.

- **Qt 6 вместо Qt 5.** Цели CMake переведены на `Qt6::Core`, `Qt6::Gui`,
  `Qt6::Widgets`. Удалён `QDesktopWidget` (его больше нет в Qt 6), DPI берётся у
  виджета; убран `Qt::AA_DisableWindowContextHelpButton`, также удалённый в
  Qt 6.

- **Удалены устаревшие конструкции C++.** Лямбды с неявным захватом `this`
  (`[=]`) заменены на `[this]`; обновлён встроенный `nlohmann::json` до 3.12.0,
  который больше не использует устаревшие `std::is_pod` и `<ciso646>`.

- **C++20 вместо C++17** во всех таргетах - Botan 3 требует C++20.

- **`3rdparty/tl/optional.hpp`.** `optional<T&>::emplace()` вызывал
  несуществующий `construct()`. Код не используется (в проекте только
  `optional` со значениями), но GCC 13+ отвергает его через `-Wtemplate-body`.
  Переписано на привязку ссылки.

- **`tests/CMakeLists.txt`.** Catch2 2.12.2 считает `MINSIGSTKSZ` константой
  времени компиляции, что перестало быть верным начиная с glibc 2.34.
  Определён `CATCH_CONFIG_NO_POSIX_SIGNALS`.

## Формат файла задания не изменён

Файлы `.ejson` шифруются AES-256/CBC/PKCS7 ключом из SHA-256 от Ф. И. О.
студента, перед шифротекстом записывается 16-байтовый вектор инициализации.
Формат не изменился, поэтому файлы, сохранённые этой сборкой, читаются
исходной программой, и наоборот. Совместимость проверена расшифровкой
сторонней реализацией (openssl).

# Структура проекта

- qtutils - Библиотека со вспомогательными функциями

- schedulers - Библиотека с алгоритмами работы диспетчера задач

- tests - Тесты

- generator - Библиотека для генерации заданий

- dispatcher - Программная модель с графическим интерфейсом

- taskbuilder - Конструктор заданий

- widgets - Библиотека с UI-компонентами

# Файл задания

Структуру файла задания можно найти [здесь](docs/TASK.md)

# Сборка приложений

## Необходимые компоненты

### Windows

- CMake 3.16 или новее

- Qt 6.2 или новее

- Botan (криптографическая библиотека) 3.x

- Visual Studio 2019 или новее со следующими компонентами:

  - Разработка классических приложений на C++

  - Debugging Tools for Windows

vcpkg:

```
vcpkg install qtbase botan
```

> В этом форке требуется Botan 3 и C++20. Если vcpkg ставит Botan 2,
> соберите Botan 3 из исходников и укажите префикс через
> `-DCMAKE_PREFIX_PATH`. Форк на Windows не проверялся.

### macOS

- Минимальная версия macOS - 10.13

- CMake 3.16 или новее

- Qt 6.2 или новее

- Botan (криптографическая библиотека) 3.x

- Xcode 12 (Command Line Tools)

Homebrew:

```sh
brew install cmake qt botan
```

> В этом форке требуется Botan 3 и C++20. Форк на macOS не проверялся.

### Linux (Arch / CachyOS)

- CMake 3.16 или новее

- Qt 6.2 или новее

- Botan (криптографическая библиотека) **3.x**

- g++ 10 или новее с поддержкой C++20

```sh
sudo pacman -S --needed base-devel cmake ninja qt6-base botan
```

### Linux (Ubuntu / Debian)

- Минимальная версия Ubuntu - 20.04

- CMake 3.16 или новее

- Qt 6.2 или новее

- Botan (криптографическая библиотека) **3.x**

- g++ 10 или новее с поддержкой C++20

```sh
sudo apt install build-essential cmake ninja-build qt6-base-dev \
                 qt6-base-dev-tools qmake6
```

> В дистрибутивах, где в репозитории лежит только Botan 2, требуется сборка
> Botan 3 из исходников в отдельный префикс:
>
> ```sh
> git clone --depth 1 --branch 3.14.1 https://github.com/randombit/botan
> cd botan
> python3 configure.py --prefix="$HOME/.local/botan3" \
>       --without-documentation --build-targets=static
> make -j"$(nproc)" && make install
> cd ..
> ```
>
> ```sh
> cmake -S . -B build -GNinja -DCMAKE_PREFIX_PATH="$HOME/.local/botan3"
> ```

## Используемые сторонние библиотеки

- [Catch2 2.12.2](https://github.com/catchorg/Catch2)
- [nlohmann::json 3.12.0](https://github.com/nlohmann/json)
- [Mapbox Variant 1.1.6](https://github.com/mapbox/variant)
- [TartanLlama optional 1.0.0](https://github.com/TartanLlama/optional)

## Используемые сторонние шрифты

- [Microsoft Cascadia Code 1911.21](https://github.com/microsoft/cascadia-code)

## Сборка

Проект собирается штатными средствами Qt: либо открываем `CMakeLists.txt` через QtCreator, либо
собираем с помощью CMake:

```sh
mkdir build
cd build
cmake -DCMAKE_PREFIX_PATH="<Qt root dir>/lib/cmake" -DDISPATCHER_DEBUG=1 ..
make
```

`DISPATCHER_DEBUG=1` - включение дополнительной отладочной информации.

Вариант с Ninja (проверенный на Linux):

```sh
cmake -S . -B build -GNinja -DCMAKE_BUILD_TYPE=Release
cmake --build build
```

Получаем три исполняемых файла:

- `build/dispatcher/dispatcher` - программная модель диспетчера (то, что нужно для лабораторной работы)

- `build/taskbuilder/taskbuilder` - конструктор заданий

- `build/tests/tests` - тесты алгоритмов

Тесты можно запустить отдельно:

```sh
./build/tests/tests
```

При первом запуске программа спрашивает Ф. И. О. студента. Оно используется как
ключ шифрования файлов задания, поэтому менять его после начала работы нельзя:
сохранённые с другим именем файлы не откроются.

## Тесты

```sh
./build/tests/tests
```

Тесты проверяют алгоритмы диспетчеризации и не требуют Qt-приложения.

# Сборка руководства пользователя

## Необходимые компоненты

- Asciidoctor 2.0 или новее

- Asciidoctor PDF 1.5 или новее (для сборки руководства в PDF)

- Pandoc 2.9 или новее (для сборки руководства в другие форматы)

## Сборка

```sh
cd docs/user-manual

# HTML

asciidoctor -o index.html index.adoc

# PDF

asciidoctor-pdf -a pdf-theme=theme.yml -o user-manual.pdf index.adoc

# Другие форматы (fb2, epub, docx и пр.)

asciidoctor -b docbook5 -o user-manual.docbook index.adoc
pandoc -f docbook -t <output format> -o <output file> index.docbook
```

# В случае возникновения проблем

Задания, которые генерируются самой программой, сохраняются в файл `dispatcher.json` во временной папке пользователя.
Открыть данную папку в стандартном файловом менеджере можно через меню программной модели:
"Справка" > "Устранение неполадок" > "Открыть временную папку".
При составлении [issue](https://github.com/smileyfaceskobochka/dispatcher-fork/issues), пожалуйста, прикрепите этот файл тоже.

# Лицензия

У оригинального проекта нет файла лицензии. Этот форк не меняет правовой статус
кода и не даёт дополнительных прав на распространение бинарников. Если нужен
публичный релиз или перенос изменений в другой проект, сначала свяжитесь с
автором оригинала.
