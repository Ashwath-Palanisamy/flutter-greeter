# Flutter greetd

A Linux desktop greeter built with Flutter and [greetd](https://github.com/kennylevinsen/greetd).
It provides a screensaver-style welcome screen, account and Wayland session
selection, password authentication through greetd, and system power controls.

## Features

- Lists login accounts using `getent passwd`.
- Discovers Wayland sessions from `/usr/share/wayland-sessions` and
  `/usr/local/share/wayland-sessions`.
- Authenticates and starts the chosen session over the `GREETD_SOCK` socket.
- Remembers the last successfully started account and session.
- Offers shutdown, restart, sleep, and hibernate controls through `systemctl`.

The welcome screen is revealed with a key press; press `Escape` to return to
the screensaver. The greeter requires a running greetd instance to authenticate
users and start sessions.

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

Configure greetd to launch the built application as its greeter. The process
must receive the `GREETD_SOCK` environment variable from greetd for
authentication to work. Power controls also require the greeter account to
have permission to perform the requested `systemctl` actions.

## Remembering the last login

After greetd accepts the `start_session` request, the greeter saves the selected
username and session name to:

```text
/var/lib/flutter_greetd/state.json
```

The file is not written for a rejected password or a session that greetd fails
to start. Missing or malformed state is ignored; if a remembered account or
session is no longer available, the first available option is selected instead.
Only the username and session name are stored; passwords are never persisted.

Create the state directory during installation or system setup, substituting
the actual account and group that run the greeter:

```sh
sudo install -d -o greeter -g greeter -m 0750 /var/lib/flutter_greetd
```

The application does not need elevated privileges to access the state file.
If saving state fails, the filesystem error is logged and the successful login
continues.

## Project layout

- `lib/screens/` contains the screensaver and login interface.
- `lib/components/` contains reusable interface elements such as the clock and
  power controls.
- `lib/services/login_service.dart` implements the greetd protocol and account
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
