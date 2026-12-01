<!--
SPDX-FileCopyrightText: 2026-Present Odango contributors

SPDX-License-Identifier: AGPL-3.0-or-later
-->

# Push notifications (operator guide)

Odango registers a Matrix pusher with `app_id` `de.swovo.odango.<deviceId>` and the URL of a push gateway. The homeserver posts every new event for that user to the gateway, the gateway sends a Firebase Cloud Messaging (FCM) message, and the app wakes up and fetches the event. Android and iOS both use FCM: on iOS Firebase forwards to APNs, so the gateway needs no Apple credentials.

The default gateway is `https://push.swovo.de/_matrix/push/v1/notify` (`AppSettings.pushNotificationsGatewayUrl`). The MDM key `pushNotificationsGatewayUrl` replaces it. The web `config.json` cannot change it.

## 1. Firebase project (`odango-6b874`)

1. Add the Android app `de.swovo.odango` and the iOS app `de.swovo.odango`.
2. iOS: upload the APNs authentication key (`.p8`, Apple Developer, *Keys*, *Apple Push Notifications service*) in *Project settings*, *Cloud Messaging*, with its key id and team id.
3. Apple Developer: enable *Push Notifications* for the App IDs `de.swovo.odango` and `de.swovo.odango.Notification-Service-Extension`. Recreate the `match` profiles if they were made without it.
4. Download `google-services.json` and `GoogleService-Info.plist`.
5. *Project settings*, *Service accounts*, *Generate new private key* for the gateway. Never commit this file.

## 2. GitHub secrets

| Secret | Content |
|---|---|
| `GOOGLE_SERVICES_JSON` | `base64 -w0 google-services.json` (must list `de.swovo.odango`) |
| `GOOGLE_SERVICE_INFO_PLIST` | `base64 -w0 GoogleService-Info.plist` (`BUNDLE_ID` must be `de.swovo.odango`) |

The release workflows stop with an error when the file inside the secret is for another app id. The repository carries a placeholder `ios/Runner/GoogleService-Info.plist` only so builds without Firebase compile; the release job replaces it.

## 3. Sygnal at `push.swovo.de`

`sygnal.yaml` (the app id ends in `.*` because the device id is appended):

```yaml
log:
  setup:
    version: 1
    formatters:
      normal:
        format: "%(asctime)s [%(process)d] %(levelname)-5s %(name)s %(message)s"
    handlers:
      file:
        class: logging.handlers.TimedRotatingFileHandler
        formatter: normal
        filename: /var/log/sygnal/sygnal.log
        when: midnight
        backupCount: 7
    loggers:
      sygnal.access:
        propagate: false
        handlers: [file]
    root:
      handlers: [file]
      level: INFO
  access:
    x_forwarded_for: true

http:
  bind_addresses: ["127.0.0.1"]
  port: 5000

apps:
  de.swovo.odango.*:
    type: fcm
    api_version: v1
    project_id: odango-6b874
    service_account_file: /etc/sygnal/odango-firebase-sa.json
```

Run it with the official image (`matrixdotorg/sygnal`) or `pip install matrix-sygnal` and `python -m sygnal.sygnal` under systemd, and put a TLS reverse proxy for `push.swovo.de` in front of port 5000 (`proxy_pass http://127.0.0.1:5000;`, forward `X-Forwarded-For`). Keep the service-account file readable by the Sygnal user only (`chmod 600`). Check the Sygnal documentation for the options of your version.

## 4. Local release build

Push only works in a build that has Firebase wired in. `google-services.json` alone is not enough: `add-firebase-messaging.sh` enables the FCM code, which is commented out in the repository. The script edits tracked files, so undo it after the build:

```sh
cp google-services.json android/app/google-services.json
./scripts/add-firebase-messaging.sh
flutter build apk --release
git checkout -- pubspec.yaml pubspec.lock lib android
```

Desktop (Linux, Windows, macOS, web) has no remote push; notifications only show while the app is running. On Linux and Windows, closing the window hides Odango to the system tray instead of quitting, so notifications keep arriving until you choose Quit in the tray menu. On Linux, Settings > Notifications > Start at login starts it hidden in the tray after you sign in. GNOME shows the tray icon only with the AppIndicator extension (Ubuntu enables it).

## 5. Check it works

- `curl -i -X POST https://push.swovo.de/_matrix/push/v1/notify -H 'Content-Type: application/json' -d '{}'` answers `400`, so the gateway is up.
- Sign in on a device. `GET /_matrix/client/v3/pushers` shows a pusher with `app_id` `de.swovo.odango.<deviceId>` and the gateway URL.
- Close the app, send a message from another account, and watch `sygnal.log` for the push and the FCM answer. The notification appears on the device.

If no pusher shows up, look for `[Push]` lines in the app log: *no push gateway or token configured* means the gateway URL is not a valid `https` URL or the build has no Firebase.
