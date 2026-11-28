import 'dart:async';

import 'package:flutter/material.dart';

import 'design/board.dart';
import 'flow/controls.dart';
import 'flow/screen.dart';

class FitLifeApp extends StatelessWidget {
  const FitLifeApp({
    super.key,
    required this.catalog,
    this.initialRoute = 'splash',
    this.edition = Edition.main,
    this.capture = false,
  });

  final BoardCatalog catalog;
  final String initialRoute;
  final Edition edition;
  final bool capture;

  @override
  Widget build(BuildContext context) => MaterialApp(
    title: 'FitLife',
    debugShowCheckedModeBanner: false,
    theme: ThemeData(
      colorScheme: ColorScheme.fromSeed(seedColor: fitLifeOrange),
      fontFamily: 'Satoshi',
    ),
    home: _FitLifeFlow(
      catalog: catalog,
      initialRoute: initialRoute,
      edition: edition,
      capture: capture,
    ),
  );
}

class _FitLifeFlow extends StatefulWidget {
  const _FitLifeFlow({
    required this.catalog,
    required this.initialRoute,
    required this.edition,
    required this.capture,
  });

  final BoardCatalog catalog;
  final String initialRoute;
  final Edition edition;
  final bool capture;

  @override
  State<_FitLifeFlow> createState() => _FitLifeFlowState();
}

class _FitLifeFlowState extends State<_FitLifeFlow> {
  late final List<String> _history = [widget.initialRoute];
  late Edition _edition = widget.edition;
  bool _dark = false;
  final Map<String, String> _values = {};
  final Map<String, String> _choices = {};
  final Set<String> _selected = {...initialGoals};
  final Set<String> _revealed = {};
  final List<String> _messages = [];
  final List<String> _comments = [];
  String _code = '';
  String _pin = '';
  bool _recovering = false;
  bool _playing = false;
  Timer? _splash;

  String get _route => _history.last;
  String _value(String key) => _values[key]?.trim() ?? '';

  @override
  void initState() {
    super.initState();
    if (_route == 'splash' && !widget.capture) {
      _splash = Timer(const Duration(milliseconds: 1100), () {
        if (mounted && _route == 'splash') _go('onboarding-1', replace: true);
      });
    }
  }

  @override
  void dispose() {
    _splash?.cancel();
    super.dispose();
  }

  void _go(String route, {bool replace = false, bool clear = false}) {
    if (_route == route) return;
    FocusManager.instance.primaryFocus?.unfocus();
    final previous = _route;
    setState(() {
      if (clear) {
        _history.clear();
      } else if (replace) {
        _history.removeLast();
      }
      _history.add(route);
      if (route == 'otp' && previous != 'otp-entered') _code = '';
      if (route == 'create-your-pin') _pin = '';
      if (!route.startsWith('chat-')) _values.remove('message');
      _values.remove('search');
    });
  }

  void _back() {
    if (_history.length <= 1) return;
    FocusManager.instance.primaryFocus?.unfocus();
    setState(_history.removeLast);
  }

  void _announce(String text) {
    final messenger = ScaffoldMessenger.of(context);
    messenger.hideCurrentSnackBar();
    messenger.showSnackBar(SnackBar(content: Text(text)));
  }

  void _setValue(String key, String value) {
    setState(() => _values[key] = value);
  }

  void _choose(String key, String choice) {
    setState(() => _choices[key] = choice);
  }

  void _toggle(String key) {
    setState(() {
      if (!_selected.remove(key)) _selected.add(key);
    });
  }

  bool get _emailValid =>
      RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]+$').hasMatch(_value('email'));

  bool _validPassword({bool confirm = false}) {
    if (_value('password').length < 6) {
      _announce('Enter a password of at least 6 characters.');
      return false;
    }
    if (confirm && _value('password') != _value('confirm')) {
      _announce('Passwords must match.');
      return false;
    }
    return true;
  }

  void _continueSetup() {
    final next = switch (_route) {
      'verify-your-identity' =>
        _choices['identity'] == 'Phone' ? 'recover-phone' : 'recover-email',
      'create-your-pin' => _pin.length == 5 ? 'notification-success' : null,
      'choose-your-avatar' => 'birthday',
      'birthday' => 'gender',
      'gender' => 'measurements',
      'measurements' => 'working-days',
      'working-days' => 'fitness-goals',
      _ => null,
    };
    if (next != null) {
      _go(next);
    } else if (_route == 'create-your-pin') {
      _announce('Enter a 5-digit PIN.');
    }
  }

  void _digit(String value) {
    final isPin = _route == 'create-your-pin';
    final current = isPin ? _pin : _code;
    final limit = isPin ? 5 : 4;
    final next = value == 'delete'
        ? (current.isEmpty ? '' : current.substring(0, current.length - 1))
        : current.length < limit
        ? current + value
        : current;
    setState(() {
      if (isPin) {
        _pin = next;
      } else {
        _code = next;
      }
    });
    if (!isPin && next.length == limit && _route == 'otp') _go('otp-entered');
  }

  Future<String?> _options(String title, List<String> options) {
    return showModalBottomSheet<String>(
      context: context,
      showDragHandle: true,
      builder: (context) => SafeArea(
        child: ListView(
          shrinkWrap: true,
          children: [
            const SizedBox(height: 4),
            ListTile(
              title: Text(title, style: Theme.of(context).textTheme.titleLarge),
            ),
            for (final option in options)
              ListTile(
                title: Text(option),
                onTap: () => Navigator.pop(context, option),
              ),
          ],
        ),
      ),
    );
  }

  Future<void> _browse() async {
    final choice = await _options('FitLife', _shortcuts.keys.toList());
    if (!mounted || choice == null) return;
    final route = _shortcuts[choice]!;
    if (route == 'sign-in-empty') _signOut();
    _go(route, clear: route == 'sign-in-empty');
  }

  void _signOut() {
    _values.clear();
    _choices.clear();
    _selected
      ..clear()
      ..addAll(initialGoals);
    _revealed.clear();
    _messages.clear();
    _comments.clear();
    _code = '';
    _pin = '';
    _recovering = false;
    _playing = false;
  }

  Future<void> _pick(String key, String title, List<String> options) async {
    final option = await _options(title, options);
    if (mounted && option != null) _choose(key, option);
  }

  Future<void> _birthday() async {
    final date = await showDatePicker(
      context: context,
      firstDate: DateTime(1920),
      lastDate: DateTime.now(),
      initialDate: DateTime(2002, 3, 13),
    );
    if (mounted && date != null) {
      _choose('birthday', '${date.year}-${date.month}-${date.day}');
      _setValue('birthday', _choices['birthday']!);
    }
  }

  Future<void> _addComment() async {
    var draft = '';
    final message = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Write a comment'),
        content: TextField(
          autofocus: true,
          decoration: const InputDecoration(hintText: 'Your comment'),
          onChanged: (value) => draft = value.trim(),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, draft),
            child: const Text('Post'),
          ),
        ],
      ),
    );
    if (mounted && message != null && message.isNotEmpty) {
      setState(() => _comments.add(message));
    }
  }

  void _details(String title, String body) {
    showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(title),
        content: Text(body),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Done'),
          ),
        ],
      ),
    );
  }

  void _send() {
    final text = _value('message');
    if (text.isEmpty) return;
    setState(() {
      _messages.add(text);
      _values.remove('message');
    });
    if (_route != 'chat-with-friend') _go('chat-with-friend', replace: true);
    FocusManager.instance.primaryFocus?.unfocus();
  }

  void _act(String action) {
    if (!action.startsWith('@')) {
      _go(action);
      return;
    }
    if (action.startsWith('@digit-')) {
      _digit(action.substring(7));
      return;
    }
    final split = action.substring(1).split('-');
    final detail = split.length > 1 ? split.sublist(1).join('-') : '';
    switch (action) {
      case '@back':
        _back();
      case '@sign-in':
        if (!_emailValid) {
          _announce('Enter a valid email address.');
        } else if (_validPassword()) {
          _values.remove('password');
          _go('verify-your-identity');
        }
      case '@sign-up':
        if (_value('name').isEmpty || !_emailValid) {
          _announce('Enter your name and a valid email address.');
        } else if (!_selected.contains('terms')) {
          _announce('Accept the terms to continue.');
        } else if (_validPassword(confirm: true)) {
          _values.remove('password');
          _values.remove('confirm');
          _recovering = false;
          _go('otp');
        }
      case '@password' || '@confirm':
        final key = action.substring(1);
        setState(() {
          if (!_revealed.remove(key)) _revealed.add(key);
        });
      case '@terms' || '@notifications' || '@voice':
        _toggle(action.substring(1));
      case '@social':
        _details(
          'Demo sign-in',
          'Continue with email to try the in-app sign-in flow.',
        );
      case '@reset':
        if (!_emailValid) {
          _announce('Enter a valid email address.');
        } else {
          _recovering = true;
          _go('otp');
        }
      case '@reset-confirm':
        if (_validPassword(confirm: true)) {
          _values.remove('password');
          _values.remove('confirm');
          _go('sign-in-empty', clear: true);
          _announce('Demo password updated.');
        }
      case '@resend':
        _announce('Demo code requested. Enter any four digits.');
      case '@otp-confirm':
        if (_code.length < 4 && !widget.capture) {
          _go('otp', replace: true);
        } else {
          _go(_recovering ? 'create-new-password' : 'account-created');
        }
      case '@identity-email':
        _choose('identity', 'Email');
      case '@identity-phone':
        _choose('identity', 'Phone');
      case '@recover':
        final valid = _route == 'recover-phone'
            ? _value('phone').replaceAll(RegExp(r'\D'), '').length >= 7
            : _emailValid;
        if (valid) {
          _go('create-your-pin');
        } else {
          _announce('Enter a valid contact address.');
        }
      case '@continue':
        _continueSetup();
      case '@avatar':
        unawaited(
          _pick('avatar', 'Choose an avatar', [
            'Runner',
            'Lifter',
            'Yogi',
            'Cyclist',
          ]),
        );
      case '@birthday':
        unawaited(_birthday());
      case '@male' || '@female':
        _choose('gender', action == '@male' ? 'Male' : 'Female');
      case '@days':
        unawaited(
          _pick('days', 'Workout days per week', [
            '1',
            '2',
            '3',
            '4',
            '5',
            '6',
            '7',
          ]),
        );
      case '@browse':
        unawaited(_browse());
      case '@follow':
        _toggle('follow');
      case '@call-preview':
        _details('Trainer call', 'This is a local calling preview.');
      case '@play':
        setState(() => _playing = !_playing);
      case '@comment':
        unawaited(_addComment());
      case '@send':
        _send();
      case '@attach':
        setState(() => _messages.add('📷  Sample workout photo'));
        _go('chat-with-friend', replace: true);
      case '@theme-light' || '@theme-day' || '@theme-auto' || '@theme-dark':
        _choose('theme', detail);
        setState(() {
          _dark =
              detail == 'dark' ||
              detail == 'auto' &&
                  MediaQuery.platformBrightnessOf(context) == Brightness.dark ||
              detail == 'day' &&
                  (DateTime.now().hour < 7 || DateTime.now().hour >= 19);
        });
      case '@edition-main' || '@edition-light':
        setState(
          () => _edition = detail == 'light' ? Edition.light : Edition.main,
        );
      case '@book':
        _details(
          'Demo reservation confirmed',
          'Gotham City Gym & Training\n${_choices['class'] ?? 'Core Strength'} · November ${_choices['day'] ?? '12'}\nPayment selection: ${_choices['payment'] ?? 'Credit card'}',
        );
      case '@profile-save':
        _go('profile', replace: true);
        _announce('Profile changes saved for this session.');
      case '@save':
        _back();
      case '@country':
        unawaited(
          _pick('country', 'Country', [
            'USA',
            'China',
            'Japan',
            'France',
            'Indonesia',
          ]),
        );
      case '@currency':
        unawaited(
          _pick('currency', 'Currency', [
            'Dollar',
            'Yuan',
            'Yen',
            'Euro',
            'Rupiah',
          ]),
        );
      case '@google-fit':
        _details('Google Fit', 'Health data sync is unavailable in this demo.');
      case '@privacy' || '@conditions':
        _details(
          action == '@privacy' ? 'Privacy Policy' : 'Terms & Conditions',
          'FitLife uses example data. Edits and selections remain in the current running session.',
        );
      case '@browse-articles':
        unawaited(_chooseArticle());
      default:
        switch (split.first) {
          case 'goal':
            _toggle('goal-$detail');
          case 'day' || 'language' || 'avatar':
            _choose(split.first, detail);
          case 'class':
            _choose('class', _classes[detail]!);
          case 'payment':
            _choose('payment', _payments[detail]!);
          case 'article' || 'faq':
            final entry = (split.first == 'faq'
                ? _faq
                : _articles)[int.parse(detail)];
            _details(entry.$1, entry.$2);
        }
    }
  }

  Future<void> _chooseArticle() async {
    final title = await _options(
      'Articles',
      _articles.map((entry) => entry.$1).toList(),
    );
    if (!mounted || title == null) return;
    _details(title, _articles.firstWhere((entry) => entry.$1 == title).$2);
  }

  String get _visibleRoute {
    if (widget.capture) return _route;
    if (_route == 'sign-in-empty' &&
        _value('email').isNotEmpty &&
        _value('password').isNotEmpty) {
      return 'sign-in-active';
    }
    if (_route == 'sign-up-empty' &&
        _value('name').isNotEmpty &&
        _value('email').isNotEmpty &&
        _value('password').isNotEmpty &&
        _value('confirm').isNotEmpty) {
      return 'sign-up-active';
    }
    return _route;
  }

  @override
  Widget build(BuildContext context) {
    final route = _visibleRoute;
    final board = widget.catalog.screen(route, _edition);
    return PopScope(
      canPop: _history.length <= 1,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _back();
      },
      child: Scaffold(
        backgroundColor: _dark ? const Color(0xff171923) : board.background,
        body: FitLifeScreen(
          key: ValueKey(_route),
          board: board,
          route: route,
          edition: _edition,
          dark: _dark,
          capture: widget.capture,
          values: _values,
          choices: _choices,
          selected: _selected,
          revealed: _revealed,
          messages: _messages,
          comments: _comments,
          code: route == 'create-your-pin' ? _pin : _code,
          playing: _playing,
          onAction: _act,
          onChange: _setValue,
        ),
      ),
    );
  }
}

const _shortcuts = {
  'Gym and reservations': 'select-gym',
  'Trainer chat': 'chat-with-friend',
  'Training video preview': 'yoga-video',
  'Display mode': 'display-mode',
  'FAQ': 'faq',
  'Sign out': 'sign-in-empty',
};

const _classes = {'core': 'Core Strength', 'amrap': 'Amrap', 'hiit': 'HIIT'};
const _payments = {
  'card': 'Credit card',
  'paypal': 'PayPal',
  'apple': 'Apple Pay',
};

const _articles = [
  (
    'How Exercise Can Boost Mental Health in Young Adults',
    'Moving regularly can be a simple way to take a break, build a routine and spend time with others. Start with activities you enjoy and make room for rest.',
  ),
  (
    'The Power of Dirt: The Benefits of Outdoor Workouts',
    'Try a walk, easy run or a bodyweight circuit in a place with a level surface. Adjust the pace and route for the weather and your comfort.',
  ),
  (
    'Change Your Breathing, Change Your Life',
    'Take a quiet moment to slow down and breathe comfortably. During a workout, keep breathing steadily and avoid holding your breath.',
  ),
];

const _faq = [
  ('Privacy settings', 'Profile edits and selections stay in this session.'),
  ('Guided workout', 'Open a class and choose a workout to view its preview.'),
  (
    'How do I get my plan?',
    'Complete the fitness setup and explore My Workouts.',
  ),
  (
    'Exercise repetitions',
    'One full movement through the starting and finishing positions is one repetition.',
  ),
  (
    'Workout history',
    'Open Profile and select Activities to see the sample workouts.',
  ),
];
