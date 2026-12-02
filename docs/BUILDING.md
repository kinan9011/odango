<!--
SPDX-FileCopyrightText: 2026 Odango Contributors
SPDX-License-Identifier: AGPL-3.0-or-later
-->

# Building with Task

Install [Task](https://taskfile.dev), Flutter at the version pinned in `.fvmrc`,
and Rust. Put Flutter's `bin` directory on `PATH` so both `flutter` and `dart`
use that SDK. Run `flutter doctor` to check your platform's toolchain.

Run `task` to list commands. Each build installs Dart dependencies first.

| Command | Build output | Build host |
| --- | --- | --- |
| `task build:apk` | `build/app/outputs/flutter-apk/app-release.apk` | Android SDK host |
| `task build:appbundle` | `build/app/outputs/bundle/release/app-release.aab` | Android SDK host |
| `task build:ios` | `build/ios/iphoneos/Runner.app` (unsigned) | macOS |
| `task build:macos` | `build/macos/Build/Products/Release/Odango.app` | macOS |
| `task build:windows` | `build/windows/x64/runner/Release/` | Windows |
| `task build:linux` | `build/linux/x64/release/bundle/` | Linux |
| `task build:web` | `build/web/` | Linux, macOS, or Windows with Git Bash tools on PATH |

Paths above use the default desktop architecture. Flutter selects the host
architecture; pass additional Flutter flags after `--`, for example:

```sh
task build:apk -- --split-per-abi
task build:web -- --base-href /chat/ --source-maps
task build:linux -- --target-platform linux-arm64
```

Desktop builds need the matching operating system and toolchain. Building a
different desktop architecture can require a matching host or a configured
cross-compilation toolchain. `task clean` removes build output; `task get`
installs Dart dependencies without building.

## Platform prerequisites

- **Android:** install the Android SDK, the Java version required by the Android
  Gradle plugin, and the SDK/NDK versions requested by Gradle. Both release tasks
  require your existing keystore and an ignored `android/key.properties` file:

  ```properties
  storeFile=/absolute/path/to/release.keystore
  storePassword=your-store-password
  keyAlias=your-key-alias
  keyPassword=your-key-password
  ```

  Use forward slashes in Windows paths. Relative `storeFile` paths resolve from
  `android/app`. Keep the keystore and passwords out of Git. These tasks use the
  existing Gradle signing configuration.
- **iOS and macOS:** install Xcode and CocoaPods. The iOS task disables signing;
  distributing an IPA requires Apple signing and provisioning through the
  existing Xcode/Fastlane workflow. macOS uses the project's signing settings.
- **Windows:** install Visual Studio with **Desktop development with C++** and
  the Windows SDK.
- **Linux:** install the native build dependencies used by the release workflow.
  On Debian/Ubuntu:

  ```sh
  sudo apt-get install clang cmake ninja-build pkg-config libgtk-3-dev libblkid-dev liblzma-dev libjsoncpp-dev cmake-data libsecret-1-dev librhash1 libssl-dev libwebkit2gtk-4.1-dev
  ```

- **Web:** install Git, curl, unzip and `yq` (supporting expressions such as
  `yq '.packages.vodozemac.version'`). On macOS, also install GNU sed with
  `brew install gnu-sed`. On Windows, put Git Bash's Unix tools on `PATH`.
  The task runs `scripts/prepare-web.sh` on every build to download the
  Vodozemac and imaging assets and compile the database and LiveKit encryption
  workers. It needs network access and can update the asset version entries in
  `pubspec.yaml` and `lib/config/app_config.dart` to match resolved dependencies.

These commands build local release artifacts. Installer packaging and store
uploads remain in the existing packaging scripts and release workflows.
