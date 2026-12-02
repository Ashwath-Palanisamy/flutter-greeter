import 'dart:convert';
import 'dart:io';

import 'package:material_ui/material_ui.dart';

class GreeterState {
  final String? lastUser;
  final String? lastSession;

  const GreeterState({this.lastUser, this.lastSession});

  factory GreeterState.fromJson(Map<String, dynamic> json) {
    final user = json['last_user'];
    final session = json['last_session'];

    return GreeterState(
      lastUser: user is String && user.isNotEmpty ? user : null,
      lastSession: session is String && session.isNotEmpty ? session : null,
    );
  }

  Map<String, String> toJson() => {
    'last_user': ?lastUser,
    'last_session': ?lastSession,
  };
}

class GreeterStateStore {
  static const defaultPath = '/var/lib/flutter_greetd/state.json';

  final File _file;

  GreeterStateStore({File? file}) : _file = file ?? File(defaultPath);

  Future<GreeterState?> load() async {
    try {
      if (!await _file.exists()) return null;

      final decoded = jsonDecode(await _file.readAsString());
      if (decoded is! Map<String, dynamic>) {
        debugPrint('Ignoring invalid greeter state in ${_file.path}.');
        return null;
      }

      return GreeterState.fromJson(decoded);
    } on FormatException catch (error) {
      debugPrint('Ignoring malformed greeter state in ${_file.path}: $error');
      return null;
    } on FileSystemException catch (error) {
      debugPrint('Could not read greeter state in ${_file.path}: $error');
      return null;
    }
  }

  Future<void> save(GreeterState state) async {
    final parent = _file.parent;
    await parent.create(recursive: true);

    final temporaryFile = File('${_file.path}.tmp');
    await temporaryFile.writeAsString(
      const JsonEncoder.withIndent('  ').convert(state.toJson()),
      flush: true,
    );
    await temporaryFile.rename(_file.path);
  }
}
