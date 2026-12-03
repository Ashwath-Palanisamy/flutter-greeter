# Flutter greetd

A Linux desktop greeter built with Flutter that lets users choose an account and
Wayland session, authenticate through greetd, and start that session.

**Status:** Completed; improvements and bug fixes may be made as needed.

## Tech stack

- Dart and Flutter (Linux desktop)
- greetd for authentication and session startup
- Linux `getent` and Wayland `.desktop` session files for account and session
  discovery
- `systemctl` for power controls

## Features

- Lists login accounts with UIDs from 1000 through 65533.
- Discovers Wayland sessions from `/usr/share/wayland-sessions` and
  `/usr/local/share/wayland-sessions`.
- Authenticates and starts the selected session through the greetd Unix socket.
- Remembers the last successfully started account and session.
- Offers shutdown, restart, sleep, and hibernate controls.
- Shows a screensaver-style welcome screen; press a key to reveal the login
  form, or press `Escape` to return to the screensaver.

## Architecture

The Flutter UI loads accounts with `getent passwd` and reads available
Wayland-session desktop entries. On sign-in, it sends authentication and
session-start requests to greetd over the socket named by `GREETD_SOCK`. After
a successful start, it saves the selected account and session name locally.
Power actions run through `systemctl`.

## Build and run

Install Flutter with Linux desktop support and the system dependencies required
by Flutter's Linux desktop toolchain. Then run:

```sh
flutter pub get
flutter run -d linux
```

To create a release build:

```sh
flutter build linux --release
```

For authentication and session startup, configure greetd to launch the built
application and provide its `GREETD_SOCK` environment variable. Running the
application outside an active greetd session is useful for UI development, but
sign-in will not work without that socket. Power controls also require the
greeter account to have permission to perform the requested `systemctl`
actions.

## Remembering the last login

After greetd accepts the `start_session` request, the greeter saves the selected
username and session name to:

```text
/var/lib/flutter_greetd/state.json
```

Passwords are never persisted. If the state is missing or malformed, the
greeter uses the first available account and session. Create a writable state
directory during installation or system setup, substituting the actual account
and group that run the greeter:

```sh
sudo install -d -o greeter -g greeter -m 0750 /var/lib/flutter_greetd
```

The greeter needs write permission to this directory to save login state. If
saving fails, the filesystem error is logged and the successful login
continues.

## Limitations

- Linux only; the app depends on Linux commands, a greetd Unix socket, and
  Wayland session files.
- Authentication and session startup require a running greetd instance.
- Power controls depend on the host's `systemctl` permissions and
  configuration.

## Project layout

- `lib/screens/` contains the screensaver and login interface.
- `lib/components/` contains reusable interface elements such as the clock and
  power controls.
- `lib/services/login_service.dart` implements greetd communication and account
  lookup.
- `lib/services/wayland_session_service.dart` discovers installed Wayland
  sessions.
- `lib/services/greeter_state_store.dart` reads and writes the last successful
  account and session.
- `assets/` contains the background image and clock font.

## Checks

```sh
flutter analyze
flutter test
```
