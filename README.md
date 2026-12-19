<!--
SPDX-FileCopyrightText: 2019-Present Christian Kußowski
SPDX-FileCopyrightText: 2019-Present Contributors to FluffyChat

SPDX-License-Identifier: AGPL-3.0-or-later
-->

<div align="center">
  <a href="https://odango.swovo.de">
    <img src="assets/logo/mini/logo_mini.png" width="150" alt="Odango — three smiling dango on a cherry blossom" />
  </a>
  <h1>Odango 🍡</h1>
  <p><strong>A little sweeter. A lot more connected.</strong></p>
  <p>A cute, powerful and privacy-conscious messenger for the open Matrix network.</p>
  <p>
    <a href="https://odango.swovo.de">Website</a> ·
    <a href="https://github.com/kinan9011/odango/releases">Downloads</a> ·
    <a href="#-features">Features</a> ·
    <a href="https://github.com/kinan9011/odango/issues">Report an issue</a>
  </p>
  <p>
    <a href="LICENSE"><img alt="License: AGPL-3.0-or-later" src="https://img.shields.io/badge/license-AGPL--3.0--or--later-9271C5?style=flat-square" /></a>
    <a href="https://matrix.org"><img alt="Matrix" src="https://img.shields.io/badge/Matrix-decentralized-535B66?style=flat-square&logo=matrix" /></a>
    <a href="https://flutter.dev"><img alt="Built with Flutter" src="https://img.shields.io/badge/Flutter-cross--platform-5BA9D9?style=flat-square&logo=flutter&logoColor=white" /></a>
    <a href="https://github.com/kinan9011/odango/stargazers"><img alt="GitHub stars" src="https://img.shields.io/github/stars/kinan9011/odango?style=flat-square&color=E8A2B8" /></a>
    <a href="https://github.com/kinan9011/odango/releases"><img alt="GitHub releases" src="https://img.shields.io/github/v/release/kinan9011/odango?style=flat-square&color=83B69B&include_prereleases" /></a>
  </p>
  <sub>Android · iOS · Web · Linux · macOS · Windows</sub>
</div>

---

## 🌸 Meet Odango

Messaging should feel effortless, personal and a little joyful — without giving up control over your conversations.

**Odango** is a free and open-source [Matrix](https://matrix.org) messenger built with [Flutter](https://flutter.dev). It combines the familiar, Telegram-inspired experience of a modern chat app with the freedom of a decentralized communication network.

Organize conversations into folders, customize your chats, explore communities, schedule messages, and stay connected across your devices. Choose your own Matrix homeserver, including one you host yourself, and talk to friends who use other compatible Matrix clients.

Odango builds on the excellent work of [FluffyChat](https://github.com/krille-chan/fluffychat), with its own design, additional features, and a focus on everyday usability.

## ✨ What makes Odango special?

| | |
| :--- | :--- |
| 🗂️ **Your chats, your way** | Custom folders, space navigation, pinned conversations, archive, and configurable gestures. |
| 💌 **More expressive messaging** | Rich formatting, scheduled and silent messages, edit history, polls, quizzes, and topics. |
| 🔎 **Find what matters** | Global and in-chat search with filters and local search of encrypted conversations. |
| 🎨 **Make it yours** | Personalized accents, wallpapers, text size, per-chat appearance, and light or dark themes. |
| 🔐 **Privacy with choices** | End-to-end encryption, visibility controls, local encrypted search, and opt-in crash reporting. |
| 🌍 **Open by design** | Matrix federation, self-hosting, interoperability, and open-source code. |

## 🍡 Features

### 💬 Messaging & conversations

- One-to-one messaging, private groups, public rooms and announcement-style channels.
- Rich-text composition and formatted messages.
- Replies, quote replies, swipe-to-reply, forwarding, editing and message deletion (redaction).
- View previous versions of edited messages.
- Mentions, emoji reactions and configurable double-tap reactions.
- Schedule messages for later and manage pending scheduled messages.
- Silent sending for messages that should not trigger the usual notification, where supported.
- Disappearing-message timers and room retention settings on compatible homeservers.
- Message drafts, local chat history and slash commands.
- Pinned messages and shared conversation history, subject to room permissions.

### 🗂️ Chat organization & navigation

- A redesigned, Telegram-inspired interface with a floating bottom navigation bar.
- Custom chat folders and quick access to conversations through tabs.
- Matrix Spaces displayed as tabs or through a dedicated space switcher.
- Options for ordering folders and spaces, showing unread counters, and hiding rooms already listed in spaces.
- Pinned conversations, unread indicators, read/unread actions and archived chats.
- Configurable left and right swipe gestures for chat actions or navigation.
- Peek at conversations without marking them as read.
- Optional automatic unarchiving when mentioned.
- Responsive desktop and tablet layouts with a two-column conversation view.

### 🧵 Groups, communities & topics

- Create and join public or private Matrix rooms and Spaces.
- Discover public rooms and Spaces through the server directory.
- Navigate nested Spaces, joined rooms and suggested rooms.
- Organize conversations into named, icon-based topics built around Matrix threads, where supported.
- Switch between topic-based navigation and a unified chat view.
- Thread replies and topic-specific unread information on compatible servers.
- Group member management, multi-user invitations and shareable room links.
- QR codes for profiles and rooms.
- Room names, avatars, descriptions, addresses, access rules and history visibility.
- Moderation tools, including configurable permission levels, kicking, banning, unbanning and reporting.

### 🗳️ Polls & quizzes

- Create polls directly inside a conversation.
- Single-choice or multiple-choice voting.
- Hide poll results in Odango until voting closes.
- Quiz mode with a designated correct answer and feedback after voting.

> Poll votes are visible to room members; hidden results are a presentation feature, not anonymous voting. Other Matrix clients may display Odango quizzes as ordinary polls.

### 📷 Media, files & expression

- Share photos, videos, documents, audio and other attachments.
- Record and send voice messages; play audio within the app.
- Configurable voice and video messaging options.
- Image editing tools, including rotation, mirroring and drawing.
- High-quality media option and removal of supported media metadata before upload.
- Built-in media viewer and access to shared media, files and links.
- Location sharing with configurable map tile settings.
- Custom emoji, stickers, animated emotes and import/export of emote packs.
- Link previews, configurable media thumbnails and animated image playback.

### 🔍 Search & discovery

- Global search across conversations and dedicated in-chat search.
- Search for chats, people, messages and public rooms or Spaces.
- Filter messages by content type, including media, files, links, voice messages and polls.
- Filter for messages that mention you.
- Local indexing for messages from encrypted rooms, with encrypted persistent storage where available and an in-memory fallback.
- Server-side search for unencrypted rooms and public directory discovery.
- Search-index management, including the ability to clear and rebuild the local index.

> Encrypted search covers messages available to the local index, not necessarily every historical message. Directory searches are sent to the selected server.

### 📞 Voice & video calls

- Voice and video communication using MatrixRTC and LiveKit.
- Individual and group calls on compatible infrastructure.
- A dedicated Calls tab on supported servers and active-call indicators in the chat list.
- In-call controls and hand-raising for group conversations.
- Native call integration on supported mobile platforms.

### 🎨 Appearance & accessibility

- Light, dark and system-dependent themes.
- Custom accent colors and adjustable message text size.
- Wallpapers, including personal photos kept on the device.
- Per-chat appearance settings.
- Configurable message previews, thumbnails and animated media.
- Choose how swipes, double taps and keyboard submission behave.
- Localized interface, right-to-left language support and accessibility labels.

### 🔐 Security & privacy

- Matrix end-to-end encryption (E2EE) for encrypted conversations.
- Encrypted key backups, recovery keys and cross-signing.
- Emoji-based verification of users and devices.
- Linked-device and session management, with the ability to revoke unwanted sessions.
- PIN-based app lock and biometric unlock on supported devices.
- Typing indicators, public read receipts and online-status sharing disabled by default; change these in settings.
- Presence controls, including away and appear-offline options, where supported.
- Blocked-user management and configurable key-sharing preferences.
- Local encrypted storage where supported, with warnings when encryption is unavailable.
- No automatic crash-report submission; reporting is a user-initiated action.

### 🔔 Notifications & accounts

- Push notifications for supported builds and platforms, including Firebase and UnifiedPush options.
- Per-room notification preferences and mention notifications.
- Multiple Matrix accounts in one app, with account switching.
- Sign in with an existing Matrix account or register on a homeserver that permits it.
- Homeserver selection and support for compatible single sign-on and native OIDC authentication.
- Profile editing, avatars, status messages and device management.

### 📦 Data, storage & administration

- Export chats as human-readable HTML or structured JSON, with optional media and attachments.
- Data and storage controls and search-index management.
- Homeserver feature inspection: see which capabilities your server supports, including retention, scheduling, threads and calls.
- Mobile Device Management (MDM) on Android and iOS, plus web configuration via `config.json`.
- Configurable branding, homeserver defaults, push infrastructure and repository links.
- Self-hostable web client, with platform-specific release build tasks.

> [!NOTE]
> Some features depend on the Matrix homeserver, platform, available infrastructure or support in other clients. Server-side scheduling requires server support; otherwise scheduled messages are handled by the device. Disappearing messages depend on server retention and do not guarantee that all copies disappear. Chat exports may contain decrypted data — store them securely.

## 📲 Get Odango

Odango targets six platforms from one codebase:

| Platform | Installation and builds |
| :--- | :--- |
| Android | APK and Android release builds |
| iOS | iPhone and iPad builds |
| Web | Browser client and self-hosted web builds |
| Linux | Desktop builds |
| macOS | Desktop builds |
| Windows | Desktop builds |

Visit the [official website](https://odango.swovo.de) and [GitHub Releases](https://github.com/kinan9011/odango/releases) for distribution information and available downloads. If a binary is not yet available for your platform, you can build it from source.

## 🛠️ Build from source

### Prerequisites

- [Flutter](https://flutter.dev), using the version pinned in [`.fvmrc`](.fvmrc).
- [Rust](https://www.rust-lang.org/tools/install) for the Vodozemac cryptographic library.
- Platform-specific Flutter build tools and SDKs.
- [Task](https://taskfile.dev) for the automated release build commands.

```sh
git clone https://github.com/kinan9011/odango.git
cd odango
flutter pub get
flutter run
```

For release builds, run `task` to list the available tasks:

```sh
task
task build:apk
task build:linux
task build:web
```

For platform requirements, signing, build options and output paths, see [Building with Task](docs/BUILDING.md).

### Web build

Prepare the web cryptography and call dependencies before running or building the browser client:

```sh
./scripts/prepare-web.sh
flutter build web
```

The resulting web application can be deployed on your own web server. See the [Dockerfile](Dockerfile) for the container build configuration.

### Testing

```sh
flutter test
flutter analyze
```

For integration tests, install Docker and run the preparation script before each test run:

```sh
./scripts/prepare_integration_test.sh
flutter test integration_test/mobile_test.dart
```

## ⚙️ Configuration & self-hosting

Odango supports managed configurations on Android and iOS, and a `config.json` served alongside the web app. Use [config.sample.json](config.sample.json) as a starting point. Android MDM keys are documented in [app_restrictions.xml](android/app/src/main/res/xml/app_restrictions.xml). All keys are optional.

For example, to configure a default homeserver:

```json
{
  "defaultHomeserver": "matrix.example.org"
}
```

<details>
<summary><strong>Web configuration security</strong></summary>

Because the web configuration file is unauthenticated, Odango applies an allowlist of safe settings. Unknown keys, runtime state and settings that could redirect sensitive data (including push gateway and LiveKit fallback settings) are rejected. Privacy preferences can be tightened, but not weakened, by the web configuration.

Branding links (`website`, `logoUrl`, `privacyPolicy`, `tos`) and donation links (`koFiUrl`, `buyMeACoffeeUrl`) require HTTPS. Empty donation links hide the respective button.

`repositoryUrl` must be a plain `https://github.com/<owner>/<repo>` URL. For a repository you do not own, set `repositoryConfirmed` to `false` to disable automatic repository requests. The built-in Odango repository is confirmed by default.

Android and iOS MDM accept broader configuration, excluding runtime state keys.

</details>

<details>
<summary><strong>Push notifications</strong></summary>

Odango's default push gateway is `https://push.swovo.de/_matrix/push/v1/notify`, using [Sygnal](https://github.com/matrix-org/sygnal). Firebase-enabled Android and iOS builds use the `event_id_only` push format: the gateway receives the device push token and room/event identifiers rather than message content. The client retrieves the event from the homeserver.

The gateway must be configured for the app's own identity. For a custom gateway and Firebase project, use the MDM `pushNotificationsGatewayUrl` setting; an invalid HTTPS endpoint disables push. Source builds without the Firebase configuration do not have Firebase push available. UnifiedPush can use its public Matrix gateway without deploying a separate one.

See the [push gateway operator guide](docs/PUSH.md) for deployment details.

</details>

<details>
<summary><strong>Crash reporting and updates</strong></summary>

Crash reports are not submitted automatically. Users can choose to open a prefilled issue from the reporting dialog. With `repositoryConfirmed` enabled, Odango can query the configured GitHub repository for related issues, recommended homeservers, and (on Windows) daily release checks. `checkForUpdates` controls the update check. Disabling repository confirmation stops these automatic repository requests.

</details>

<details>
<summary><strong>Native Matrix OIDC sign-in</strong></summary>

The native client uses the configured `website` as its OIDC `client_uri` and `de.swovo.odango:/login` as the default redirect URI. When changing the website domain in a custom distribution, also update `AppConfig.appSsoUrlScheme` and the Android manifest scheme to match the reverse-DNS client registration requirements of Matrix Authentication Service.

</details>

## 🤝 Built on FluffyChat, made with love

Odango is a fork of [FluffyChat](https://github.com/krille-chan/fluffychat), created by Christian Kußowski and its contributors. Their work is the foundation of this project, and we are grateful to the people who made it possible.

- Odango retains the upstream AGPL-3.0-or-later license and copyright notices; see [NOTICE.md](NOTICE.md).
- Although the repository is no longer a GitHub fork, upstream changes are monitored daily and integrated after review. See the [upstream maintenance process](docs/UPSTREAM.md).
- Odango is not affiliated with, endorsed by, or supported by the FluffyChat project.
- Please consider [supporting the FluffyChat project directly on Ko-fi](https://ko-fi.com/C1C86VN53). The in-app **Support Odango** dialog also explains the project's commitment to supporting its upstream foundation.

### Coming from a FluffyChat installation?

Odango is installed as a separate application (`de.swovo.odango`) with no migration of the data of a FluffyChat installation. Sign in with your existing Matrix account to access your server-side conversations. To recover encrypted history, verify your new session or restore your encryption keys using your recovery key or another supported verification method. Local-only preferences and data are not automatically transferred.

## 💖 Contributing

Odango is open source, and contributions are welcome. Bug reports, feature suggestions, translations, documentation improvements and code contributions all help make the project better.

- [Report bugs or request features](https://github.com/kinan9011/odango/issues).
- Read the [contribution guidelines](CONTRIBUTING.md) before submitting a pull request.
- Follow the [security policy](SECURITY.md) for responsible vulnerability disclosure.
- See the [changelog](CHANGELOG.md) for project history.
- Give the repository a star if you enjoy using Odango.

## 📚 Project information

| Resource | Link |
| :--- | :--- |
| Website | [odango.swovo.de](https://odango.swovo.de) |
| Source code | [kinan9011/odango](https://github.com/kinan9011/odango) |
| Privacy | [Privacy policy](PRIVACY.md) |
| License | [AGPL-3.0-or-later](LICENSE) |
| Attribution | [NOTICE.md](NOTICE.md) |
| Upstream | [FluffyChat](https://github.com/krille-chan/fluffychat) |
| Protocol | [Matrix](https://matrix.org) |

## 📄 License & acknowledgements

Odango is licensed under the **GNU Affero General Public License, version 3 or later**. See [LICENSE](LICENSE), [NOTICE.md](NOTICE.md) and [LICENSES](LICENSES/) for copyright, attribution and third-party licensing details.

Special thanks to Christian Kußowski, the FluffyChat contributors and translators, the Matrix Foundation for its Apache-2.0-licensed [SAS emoji data](https://github.com/matrix-org/matrix-spec/blob/main/data-definitions/sas-emoji.json), and everyone contributing to the open Matrix ecosystem.

---

<div align="center">
  <img src="assets/logo/mini/logo_mini.png" width="48" alt="Odango" />
  <p><strong>Stay sweet. Stay connected. Stay free. 🍡</strong></p>
  <p><sub>Built with Flutter, powered by Matrix, and made possible by open source.</sub></p>
</div>
