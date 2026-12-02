import 'dart:io';

import 'package:flutter_greetd/components/arrow_keys.dart';
import 'package:flutter_greetd/services/greeter_state_store.dart';
import 'package:flutter_greetd/services/login_service.dart';
import 'package:flutter_greetd/services/wayland_session_service.dart';
import 'package:material_ui/material_ui.dart';

typedef WaylandSession = ({String name, List<String> command});

class Centerpanel extends StatefulWidget {
  const new({super.key});

  @override
  State<Centerpanel> createState() => _CenterpanelState();
}

class _CenterpanelState extends State<Centerpanel>
    with SingleTickerProviderStateMixin {
  final TextEditingController _passwordController = TextEditingController();
  final GreeterStateStore _stateStore = GreeterStateStore();
  late final AnimationController _shakeController = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 420),
  );
  late final Animation<double> _shakeAnimation = TweenSequence<double>([
    TweenSequenceItem(tween: Tween(begin: 0, end: -10), weight: 1),
    TweenSequenceItem(tween: Tween(begin: -10, end: 10), weight: 2),
    TweenSequenceItem(tween: Tween(begin: 10, end: -7), weight: 2),
    TweenSequenceItem(tween: Tween(begin: -7, end: 5), weight: 2),
    TweenSequenceItem(tween: Tween(begin: 5, end: 0), weight: 1),
  ]).animate(CurvedAnimation(parent: _shakeController, curve: Curves.easeOut));

  List<String> _usernames = [];
  int _selectedIndex = 0;
  bool _isLoading = true;
  GreeterState? _savedState;

  List<WaylandSession> _waylandSessions = [];
  int _waylandSelectedIndex = 0;
  bool _isWaylandLoading = true;

  bool _isSubmitting = false;
  bool _authError = false;

  @override
  void initState() {
    super.initState();
    _loadUsernames();
    _loadWaylandSession();
    _loadSavedState();
  }

  @override
  void dispose() {
    _shakeController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  void _loadUsernames() {
    LoginService()
        .loadUsernames()
        .then((value) {
          if (!mounted) return;
          setState(() {
            _usernames = value;
            _selectedIndex = _savedUserIndex;
            _isLoading = false;
          });
        })
        .catchError((Object error) {
          debugPrint('Could not load user accounts: $error');
          if (!mounted) return;
          setState(() {
            _isLoading = false;
          });
        });
  }

  void _loadWaylandSession() {
    WaylandSessionService()
        .loadWaylandSessions()
        .then((value) {
          if (!mounted) return;
          setState(() {
            _waylandSessions = value;
            _waylandSelectedIndex = _savedSessionIndex;
            _isWaylandLoading = false;
          });
        })
        .catchError((Object error) {
          debugPrint('Could not load Wayland sessions: $error');
          if (!mounted) return;
          setState(() {
            _isWaylandLoading = false;
          });
        });
  }

  Future<void> _loadSavedState() async {
    final savedState = await _stateStore.load();
    if (!mounted) return;
    setState(() {
      _savedState = savedState;
      _selectedIndex = _savedUserIndex;
      _waylandSelectedIndex = _savedSessionIndex;
    });
  }

  int get _savedUserIndex {
    final savedUser = _savedState?.lastUser;
    final index = _usernames.indexOf(savedUser ?? '');
    return index < 0 ? 0 : index;
  }

  int get _savedSessionIndex {
    final savedSession = _savedState?.lastSession;
    final index = _waylandSessions.indexWhere(
      (session) => session.name == savedSession,
    );
    return index < 0 ? 0 : index;
  }

  void _selectPreviousUser() {
    if (_usernames.isEmpty) return;
    setState(() {
      _selectedIndex =
          (_selectedIndex - 1 + _usernames.length) % _usernames.length;
    });
  }

  void _selectNextUser() {
    if (_usernames.isEmpty) return;
    setState(() {
      _selectedIndex = (_selectedIndex + 1) % _usernames.length;
    });
  }

  String get _displayedUsername {
    if (_isLoading) return 'Loading...';
    if (_usernames.isEmpty) return 'No users found';
    if (_selectedIndex < 0 || _selectedIndex >= _usernames.length) {
      return _usernames.first;
    }
    return _usernames[_selectedIndex];
  }

  WaylandSession? get _selectedSession {
    if (_waylandSessions.isEmpty) return null;
    if (_waylandSelectedIndex < 0 ||
        _waylandSelectedIndex >= _waylandSessions.length) {
      return _waylandSessions.first;
    }
    return _waylandSessions[_waylandSelectedIndex];
  }

  Future<void> _submitLogin() async {
    if (_usernames.isEmpty || _isLoading || _isSubmitting) return;

    final int safeIndex =
        (_selectedIndex < 0 || _selectedIndex >= _usernames.length)
        ? 0
        : _selectedIndex;
    final String username = _usernames[safeIndex];
    final String password = _passwordController.text;
    final WaylandSession? session = _selectedSession;

    if (session == null || session.command.isEmpty) {
      debugPrint('No Wayland session selected or available.');
      return;
    }

    setState(() {
      _isSubmitting = true;
      _authError = false;
    });

    try {
      final LoginResult result = await LoginService().loginuser(
        username,
        password,
        sessionCmd: session.command,
      );

      if (!mounted) return;

      switch (result) {
        case LoginSuccess():
          debugPrint('Login succeeded for $username');
          try {
            await _stateStore.save(
              GreeterState(lastUser: username, lastSession: session.name),
            );
          } on FileSystemException catch (error) {
            debugPrint('Could not save successful login state: $error');
          }
          exit(0);
        case LoginFailure(:final message, :final errorType):
          _passwordController.clear();
          debugPrint('Login failed: $message');
          if (!mounted) return;
          if (errorType?.toLowerCase() == 'auth_error') {
            setState(() {
              _isSubmitting = false;
              _authError = true;
            });
            _shakeController.forward(from: 0);
            return;
          }
          setState(() {
            _isSubmitting = false;
          });
          showDialog(
            context: context,
            builder: (_) => AlertDialog(
              title: const Text('Login failed'),
              content: Text(message),
              actions: [
                TextButton(
                  onPressed: () {
                    Navigator.of(context).pop();
                    setState(() {
                      _isSubmitting = false;
                    });
                  },
                  child: const Text('OK'),
                ),
              ],
            ),
          );
        case LoginCancelled():
          _passwordController.clear();
          debugPrint('Login cancelled');
          setState(() {
            _isSubmitting = false;
          });
      }
    } on ArgumentError catch (e) {
      if (!mounted) return;
      _passwordController.clear();
      debugPrint('Invalid login arguments: $e');
      setState(() {
        _isSubmitting = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final List<DropdownMenuItem<int>> sessionItems = [
      for (int i = 0; i < _waylandSessions.length; i++)
        DropdownMenuItem<int>(
          value: i,
          child: Text(
            _waylandSessions[i].name,
            style: const TextStyle(color: Colors.white),
          ),
        ),
    ];

    final int? currentSessionValue =
        sessionItems.isNotEmpty &&
            _waylandSelectedIndex >= 0 &&
            _waylandSelectedIndex < sessionItems.length
        ? _waylandSelectedIndex
        : null;

    return Expanded(
      flex: 2,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 12),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                ArrowKeys(
                  icon: Icons.arrow_left,
                  width: 34,
                  height: 34,
                  toolTip: 'Previous user',
                  onTap: () {
                    if (!_isSubmitting) _selectPreviousUser();
                  },
                ),
                const SizedBox(width: 12),
                CircleAvatar(
                  radius: 17,
                  backgroundColor: const Color(0xFFE7C98B).withAlpha(22),
                  child: const Icon(
                    Icons.person_outline_rounded,
                    color: Color(0xFFE7C98B),
                    size: 20,
                  ),
                ),
                const SizedBox(width: 12),
                Flexible(
                  child: AnimatedSwitcher(
                    duration: const Duration(milliseconds: 220),
                    transitionBuilder: (child, animation) => FadeTransition(
                      opacity: animation,
                      child: SlideTransition(
                        position: Tween<Offset>(
                          begin: const Offset(0, 0.18),
                          end: Offset.zero,
                        ).animate(animation),
                        child: child,
                      ),
                    ),
                    child: Text(
                      _displayedUsername,
                      key: ValueKey(_displayedUsername),
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 18,
                        fontWeight: FontWeight.w600,
                      ),
                      overflow: TextOverflow.ellipsis,
                      textAlign: TextAlign.center,
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                ArrowKeys(
                  icon: Icons.arrow_right,
                  width: 34,
                  height: 34,
                  toolTip: 'Next user',
                  onTap: () {
                    if (!_isSubmitting) _selectNextUser();
                  },
                ),
              ],
            ),
            const SizedBox(height: 24),
            Align(
              alignment: Alignment.centerLeft,
              child: Text(
                'PASSWORD',
                style: TextStyle(
                  color: Colors.white.withAlpha(145),
                  fontSize: 10,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 1.3,
                ),
              ),
            ),
            const SizedBox(height: 8),
            AnimatedBuilder(
              animation: _shakeAnimation,
              builder: (context, child) => Transform.translate(
                offset: Offset(_shakeAnimation.value, 0),
                child: child,
              ),
              child: Row(
                children: [
                  Flexible(
                    child: TextField(
                      controller: _passwordController,
                      enabled: !_isSubmitting,
                      onChanged: (_) {
                        if (_authError) {
                          setState(() {
                            _authError = false;
                          });
                        }
                      },
                      decoration: InputDecoration(
                        hintText: 'Enter your password',
                        hintStyle: TextStyle(
                          color: Colors.white.withAlpha(105),
                        ),
                        filled: true,
                        fillColor: const Color(0xFF20222B),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: BorderSide.none,
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: BorderSide(
                            color: _authError
                                ? const Color(0xFFE47777)
                                : Colors.white.withAlpha(22),
                          ),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: BorderSide(
                            color: _authError
                                ? const Color(0xFFE47777)
                                : const Color(0xFFE7C98B),
                            width: 1.2,
                          ),
                        ),
                        prefixIcon: Icon(
                          Icons.lock_outline_rounded,
                          color: _authError
                              ? const Color(0xFFE47777)
                              : const Color(0xFFE7C98B),
                          size: 19,
                        ),
                      ),
                      obscureText: true,
                      style: const TextStyle(color: Colors.white),
                      onSubmitted: (_) => _submitLogin(),
                    ),
                  ),
                  const SizedBox(width: 10),
                  ArrowKeys(
                    icon: _isSubmitting
                        ? Icons.hourglass_top_rounded
                        : Icons.arrow_forward_rounded,
                    bgcolor: const Color(0xFFE7C98B),
                    iconSize: 21,
                    toolTip: 'Sign in',
                    height: 48,
                    width: 48,
                    onTap: () {
                      if (!_isSubmitting) _submitLogin();
                    },
                  ),
                ],
              ),
            ),
            AnimatedSize(
              duration: const Duration(milliseconds: 220),
              curve: Curves.easeOutCubic,
              child: _authError
                  ? Padding(
                      padding: const EdgeInsets.only(top: 10),
                      child: Row(
                        children: [
                          const Icon(
                            Icons.error_outline_rounded,
                            color: Color(0xFFE47777),
                            size: 16,
                          ),
                          const SizedBox(width: 7),
                          Text(
                            'Incorrect password. Try again.',
                            style: TextStyle(
                              color: const Color(0xFFFFA0A0).withAlpha(230),
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ),
                    )
                  : const SizedBox.shrink(),
            ),
            const SizedBox(height: 20),
            Align(
              alignment: Alignment.centerLeft,
              child: Text(
                'SESSION',
                style: TextStyle(
                  color: Colors.white.withAlpha(145),
                  fontSize: 10,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 1.3,
                ),
              ),
            ),
            const SizedBox(height: 8),
            if (_isWaylandLoading)
              const Text(
                'Loading sessions...',
                style: TextStyle(color: Colors.white70),
              )
            else if (sessionItems.isEmpty)
              const Text(
                'No sessions found',
                style: TextStyle(color: Colors.white70),
              )
            else
              Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(horizontal: 12),
                decoration: BoxDecoration(
                  color: const Color(0xFF20222B),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Colors.white.withAlpha(22)),
                ),
                child: DropdownButton<int>(
                  isExpanded: true,
                  value: currentSessionValue,
                  hint: const Text(
                    'Choose a session',
                    style: TextStyle(color: Colors.white70),
                  ),
                  underline: const SizedBox.shrink(),
                  iconEnabledColor: const Color(0xFFE7C98B),
                  dropdownColor: const Color(0xFF252630),
                  items: sessionItems,
                  onChanged: _isSubmitting
                      ? null
                      : (int? newIndex) {
                          if (newIndex == null) return;
                          setState(() {
                            _waylandSelectedIndex = newIndex;
                          });
                        },
                ),
              ),
          ],
        ),
      ),
    );
  }
}
