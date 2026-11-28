import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../design/board.dart';
import 'controls.dart';

const fitLifeOrange = Color(0xfff65625);
const screenshotBoardKey = ValueKey('fitlife-board');

class FitLifeScreen extends StatefulWidget {
  const FitLifeScreen({
    super.key,
    required this.board,
    required this.route,
    required this.edition,
    required this.dark,
    required this.capture,
    required this.values,
    required this.choices,
    required this.selected,
    required this.revealed,
    required this.messages,
    required this.comments,
    required this.code,
    required this.playing,
    required this.onAction,
    required this.onChange,
  });

  final Board board;
  final String route;
  final Edition edition;
  final bool dark, capture, playing;
  final Map<String, String> values, choices;
  final Set<String> selected, revealed;
  final List<String> messages, comments;
  final String code;
  final ValueChanged<String> onAction;
  final void Function(String, String) onChange;

  @override
  State<FitLifeScreen> createState() => _FitLifeScreenState();
}

class _FitLifeScreenState extends State<FitLifeScreen> {
  final Set<String> _editing = {};

  String get _route => widget.route;
  Board get _board => widget.board;
  List<FieldSlot> get _fields => fields[_route] ?? const [];
  String? get _search => widget.values['search']?.trim();

  bool get _keypad => _route == 'otp' || _route == 'create-your-pin';
  bool get _otp => _route == 'otp' || _route == 'otp-entered';
  bool get _showCode =>
      _keypad && !widget.capture || _otp && widget.code.isNotEmpty;

  List<Hit> get _hits => [
    if (!noBack.contains(_route)) back,
    ...?actions[_route],
    if (_keypad) ..._digits(),
  ];

  Iterable<Hit> _digits() sync* {
    final top = _route == 'otp' ? 510.0 : 542.0;
    for (var i = 0; i < 9; i++) {
      yield Hit(
        'Digit ${i + 1}',
        15 + i % 3 * 118,
        top + i ~/ 3 * 64,
        106,
        59,
        '@digit-${i + 1}',
      );
    }
    yield Hit('Digit 0', 133, top + 192, 106, 57, '@digit-0');
    yield Hit('Delete digit', 251, top + 192, 106, 57, '@digit-delete');
  }

  bool _matchesField(BoardLayer layer, FieldSlot field) {
    final b = layer.bounds;
    return b.left >= field.x - 1 &&
        b.right <= field.x + field.w + 5 &&
        b.top >= field.y + 6 &&
        b.bottom <= field.y + field.height - 1 &&
        (layer.kind == 'text' ||
            field.secret && layer.kind == 'oval' && b.width < 10);
  }

  bool _hidden(BoardLayer layer) {
    if (widget.capture) return false;
    final b = layer.bounds;
    if (_showCode &&
        layer.kind == 'text' &&
        b.top >= 270 &&
        b.top < 339 &&
        (layer.text == '|' || RegExp(r'^[0-9]$').hasMatch(layer.text))) {
      return true;
    }
    if (_showCode &&
        _route == 'create-your-pin' &&
        b.top > 298 &&
        b.top < 340 &&
        layer.name == 'Rectangle 4') {
      return true;
    }
    return _fields.any(
      (field) =>
          (_editing.contains(field.key) ||
              (widget.values[field.key]?.isNotEmpty ?? false)) &&
          _matchesField(layer, field),
    );
  }

  String? _replacement(BoardLayer layer) {
    if (widget.capture || layer.kind != 'text') return null;
    final text = layer.text.trim();
    final choices = widget.choices;
    final values = widget.values;
    return switch ((_route, text)) {
      ('settings', 'USA') => choices['country'],
      ('settings', 'Dollar') => choices['currency'],
      ('settings', 'English') => choices['language'],
      ('settings', 'On') when widget.selected.contains('voice') => 'Off',
      ('working-days', '6') when layer.bounds.top < 350 => choices['days'],
      ('birthday', 'Mar') when choices['birthday'] != null =>
        choices['birthday']!.split('-')[1],
      ('birthday', '13') when choices['birthday'] != null =>
        choices['birthday']!.split('-')[2],
      ('birthday', '2002') when choices['birthday'] != null =>
        choices['birthday']!.split('-')[0],
      ('trainer-profile', 'Follow') when widget.selected.contains('follow') =>
        'Following',
      ('notification-success', 'Welcome, Batman!')
          when values['name']?.isNotEmpty ?? false =>
        'Welcome, ${values['name']}!',
      ('profile' || 'profile-statistic', 'The Batman') => values['name'],
      ('profile' || 'profile-statistic', '65 kg')
          when values['weight']?.isNotEmpty ?? false =>
        '${values['weight']} kg',
      ('profile' || 'profile-statistic', '175 cm')
          when values['height']?.isNotEmpty ?? false =>
        '${values['height']} cm',
      ('payment-confirmation', 'Friday, 12 Nov 2021')
          when choices['day'] != null =>
        'November ${choices['day']}, 2021',
      ('payment-confirmation', '**** 7896')
          when choices['payment'] != null &&
              choices['payment'] != 'Credit card' =>
        choices['payment'],
      ('yoga-video', '00.00') when widget.playing => '00.01',
      _ => null,
    };
  }

  List<int> _footerIndexes() {
    final layers = _board.layers;
    if (hasBottomNavigation.contains(_route)) {
      final index = layers.indexWhere(
        (layer) => layer.name == 'Bottom bar' && layer.bounds.top > 740,
      );
      if (index >= 0) {
        return List.generate(
          math.min(9, layers.length - index),
          (i) => i + index,
        );
      }
      return [
        for (var i = 0; i < layers.length; i++)
          if (layers[i].bounds.top >= 754 && layers[i].bounds.top < 812) i,
      ];
    }
    if (_route == 'profile-edit') {
      final index = layers.indexWhere(
        (layer) => layer.name == 'bottom bar' && layer.bounds.top > 700,
      );
      if (index >= 0) {
        return List.generate(layers.length - index, (i) => i + index);
      }
    }
    return const [];
  }

  bool _checked(Hit hit) {
    final action = hit.action;
    final choices = widget.choices;
    if (action.startsWith('@avatar-')) {
      return choices['avatar'] == action.substring(8);
    }
    if (action.startsWith('@language-')) {
      return choices['language'] == action.substring(10);
    }
    if (action == '@identity-email' || action == '@identity-phone') {
      return choices['identity'] != null &&
          action.toLowerCase().endsWith(choices['identity']!.toLowerCase());
    }
    if (action.startsWith('@day-')) {
      return choices['day'] == action.substring(5);
    }
    if (action.startsWith('@class-')) {
      return choices['class']?.toLowerCase().startsWith(action.substring(7)) ??
          false;
    }
    if (action == '@male' || action == '@female') {
      return choices['gender']?.toLowerCase() == action.substring(1);
    }
    if (action.startsWith('@payment-')) {
      return choices['payment']
              ?.toLowerCase()
              .replaceAll(' ', '')
              .startsWith(
                action == '@payment-card' ? 'creditcard' : action.substring(9),
              ) ??
          false;
    }
    return action == '@terms' && widget.selected.contains('terms') ||
        action == '@notifications' && widget.selected.contains('notifications');
  }

  Widget _hit(Hit hit) => Positioned.fromRect(
    rect: hit.rect,
    child: Semantics(
      label: hit.label,
      button: true,
      onTap: () => widget.onAction(hit.action),
      child: Material(
        type: MaterialType.transparency,
        child: InkWell(
          excludeFromSemantics: true,
          borderRadius: BorderRadius.circular(8),
          onTap: () => widget.onAction(hit.action),
          child: _checked(hit)
              ? const Align(
                  alignment: Alignment.centerRight,
                  child: Padding(
                    padding: EdgeInsets.only(right: 8),
                    child: Icon(
                      Icons.check_circle,
                      color: fitLifeOrange,
                      size: 20,
                    ),
                  ),
                )
              : null,
        ),
      ),
    ),
  );

  Widget _input(FieldSlot field) {
    final style = _board.layers
        .where((layer) => layer.kind == 'text' && _matchesField(layer, field))
        .firstOrNull
        ?.styleAt()
        .copyWith(color: widget.dark ? Colors.white : const Color(0xff111827));
    return Positioned.fromRect(
      key: ValueKey('field-${field.key}'),
      rect: field.rect,
      child: _BoardInput(
        field: field,
        value: widget.values[field.key] ?? '',
        secret: field.secret && !widget.revealed.contains(field.key),
        style:
            style ??
            TextStyle(
              color: widget.dark ? Colors.white : const Color(0xff111827),
              fontSize: 14,
            ),
        onChange: (value) => widget.onChange(field.key, value),
        onFocus: (active) => setState(() {
          if (active) {
            _editing.add(field.key);
          } else {
            _editing.remove(field.key);
          }
        }),
        onSubmit: field.key == 'message'
            ? () => widget.onAction('@send')
            : null,
      ),
    );
  }

  Widget _designSources() => Positioned(
    left: 24,
    top: 474,
    width: 327,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Design source',
          style: TextStyle(
            color: widget.dark ? Colors.white : const Color(0xff111827),
            fontSize: 16,
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 10),
        SegmentedButton<Edition>(
          segments: const [
            ButtonSegment(value: Edition.main, label: Text('Main App')),
            ButtonSegment(value: Edition.light, label: Text('Light Version')),
          ],
          selected: {widget.edition},
          onSelectionChanged: (choices) =>
              widget.onAction('@edition-${choices.single.name}'),
        ),
      ],
    ),
  );

  Widget _digitsView() {
    final pin = _route == 'create-your-pin';
    final count = pin ? 5 : 4;
    final top = pin
        ? 302.0
        : _route == 'otp-entered'
        ? 270.0
        : 263.0;
    return Positioned(
      top: top,
      left: 24,
      width: 327,
      height: 48,
      child: Row(
        children: [
          for (var i = 0; i < count; i++) ...[
            if (i > 0) const SizedBox(width: 12),
            Expanded(
              child: Container(
                alignment: Alignment.center,
                decoration: pin
                    ? BoxDecoration(
                        border: Border.all(color: const Color(0xffe5eaf0)),
                        borderRadius: BorderRadius.circular(12),
                      )
                    : null,
                child: Text(
                  i >= widget.code.length
                      ? ''
                      : pin
                      ? '•'
                      : widget.code[i],
                  style: TextStyle(
                    fontSize: 21,
                    color: widget.dark ? Colors.white : const Color(0xff111827),
                  ),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _goalMark(int index, bool checked) => Positioned(
    left: 25,
    top: 193.0 + index * 52,
    width: 20,
    height: 20,
    child: DecoratedBox(
      decoration: BoxDecoration(
        color: checked ? fitLifeOrange : const Color(0xfff4f4f4),
        shape: BoxShape.circle,
      ),
      child: Icon(
        Icons.check,
        size: 12,
        color: checked ? Colors.white : const Color(0xff737373),
      ),
    ),
  );

  Widget _searchResults() {
    final query = _search!.toLowerCase();
    final choices = switch (_route) {
      'search' || 'strength' => const [
        ('Push ups', 'detail-class'),
        ('Pull ups', 'detail-class'),
        ('Yoga training', 'yoga-video'),
        ('Running', 'detail-class'),
        ('Alex Costa', 'trainer-profile'),
      ],
      'language-edit' => const [
        ('English', '@language-English'),
        ('Indonesian', '@language-Indonesian'),
        ('French', '@language-French'),
        ('Chinese', '@language-Chinese'),
        ('Japanese', '@language-Japanese'),
      ],
      'faq' => const [
        ('Privacy settings', '@faq-0'),
        ('Guided workout', '@faq-1'),
        ('Workout plan', '@faq-2'),
        ('Exercise repetitions', '@faq-3'),
        ('Workout history', '@faq-4'),
      ],
      _ => const [
        ('Mental health and exercise', '@article-0'),
        ('Outdoor workouts', '@article-1'),
        ('Change your breathing', '@article-2'),
      ],
    };
    final matches = choices.where(
      (item) => item.$1.toLowerCase().contains(query),
    );
    final top = switch (_route) {
      'strength' => 233.0,
      'search' => 204.0,
      _ => 181.0,
    };
    return Positioned(
      top: top,
      left: 24,
      right: 24,
      child: Material(
        elevation: 4,
        borderRadius: BorderRadius.circular(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (matches.isEmpty) const ListTile(title: Text('No results')),
            for (final item in matches)
              ListTile(
                title: Text(item.$1),
                onTap: () {
                  widget.onAction(item.$2);
                  if (_route == 'language-edit') widget.onChange('search', '');
                },
              ),
          ],
        ),
      ),
    );
  }

  Widget _bubble(String text, {required double bottom}) => Positioned(
    bottom: bottom,
    right: 21,
    child: Container(
      constraints: const BoxConstraints(maxWidth: 263),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
      decoration: BoxDecoration(
        color: fitLifeOrange,
        borderRadius: BorderRadius.circular(13),
      ),
      child: Text(
        text,
        maxLines: 2,
        overflow: TextOverflow.ellipsis,
        style: const TextStyle(color: Colors.white, fontSize: 14),
      ),
    ),
  );

  Widget _boardView() {
    final size = _board.size;
    final layers = _board.layers;
    final footer = scrollable.contains(_route)
        ? _footerIndexes()
        : const <int>[];
    final hits = _hits;
    final fixedHits = _route == 'profile-edit'
        ? hits.where((hit) => hit.action == '@profile-save').toList()
        : const <Hit>[];
    final contentHeight = scrollable.contains(_route)
        ? math.max(
            size.height,
            layers
                    .where(
                      (layer) =>
                          layer.bounds.left >= 0 &&
                          layer.bounds.left < size.width,
                    )
                    .fold(
                      size.height,
                      (bottom, layer) => math.max(bottom, layer.bounds.bottom),
                    ) +
                (footer.isEmpty ? 0 : 42),
          )
        : size.height;
    final content = SizedBox(
      width: size.width,
      height: contentHeight,
      child: Stack(
        clipBehavior: Clip.hardEdge,
        children: [
          for (var i = 1; i < layers.length; i++)
            if (!footer.contains(i) && !_hidden(layers[i]))
              layers[i].positioned(
                replacement: _replacement(layers[i]),
                dark: widget.dark,
              ),
          if (_route == 'fitness-goals')
            for (var i = 0; i < 6; i++)
              if (widget.selected.contains('goal-$i') !=
                  initialGoals.contains('goal-$i'))
                _goalMark(i, widget.selected.contains('goal-$i')),
          for (final hit in hits)
            if (!fixedHits.contains(hit)) _hit(hit),
          for (final field in _fields) _input(field),
          if (_showCode) _digitsView(),
          if (_route == 'fitness-goals')
            Positioned(
              left: 24,
              right: 24,
              top: 725,
              height: 56,
              child: FilledButton(
                style: FilledButton.styleFrom(backgroundColor: fitLifeOrange),
                onPressed: () => widget.onAction('ready'),
                child: const Text('Continue'),
              ),
            ),
          if (_route == 'display-mode') _designSources(),
          if ((_search ?? '').isNotEmpty) _searchResults(),
          if (_route == 'chat-with-friend')
            for (var i = 0; i < math.min(3, widget.messages.length); i++)
              _bubble(
                widget.messages[widget.messages.length - 1 - i],
                bottom: 97 + i * 55,
              ),
          if (_route == 'yoga-video-comment' && widget.comments.isNotEmpty)
            _bubble(widget.comments.last, bottom: 8),
          if (_route == 'yoga-video' && widget.playing)
            const Positioned(
              left: 164,
              top: 640,
              width: 48,
              height: 48,
              child: IgnorePointer(
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    color: fitLifeOrange,
                    shape: BoxShape.circle,
                  ),
                  child: Icon(Icons.pause, color: Colors.white),
                ),
              ),
            ),
        ],
      ),
    );
    return SizedBox.fromSize(
      size: size,
      child: ColoredBox(
        color: widget.dark ? const Color(0xff171923) : _board.background,
        child: Stack(
          clipBehavior: Clip.hardEdge,
          children: [
            if (contentHeight > size.height)
              Positioned.fill(child: SingleChildScrollView(child: content))
            else
              content,
            for (final index in footer)
              layers[index].positioned(
                replacement: _replacement(layers[index]),
                dark: widget.dark,
              ),
            for (final hit in fixedHits) _hit(hit),
            if (hasBottomNavigation.contains(_route))
              for (final hit in bottomNavigation) _hit(hit),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final size = _board.size;
    final inset = MediaQuery.viewInsetsOf(context).bottom;
    return LayoutBuilder(
      builder: (context, constraints) {
        final scale = math.min(
          constraints.maxWidth / size.width,
          (constraints.maxHeight + inset) / size.height,
        );
        final phone = SizedBox(
          width: size.width * scale,
          height: size.height * scale,
          child: FittedBox(
            fit: BoxFit.fill,
            child: RepaintBoundary(
              key: screenshotBoardKey,
              child: _boardView(),
            ),
          ),
        );
        final viewport = inset > 0
            ? SingleChildScrollView(child: Center(child: phone))
            : Center(child: phone);
        if (!_route.startsWith('onboarding-')) return viewport;
        return GestureDetector(
          behavior: HitTestBehavior.opaque,
          onHorizontalDragEnd: (drag) {
            final speed = drag.primaryVelocity ?? 0;
            if (speed < -150) {
              if (_route == 'onboarding-1') widget.onAction('onboarding-2');
              if (_route == 'onboarding-2') widget.onAction('onboarding-3');
            } else if (speed > 150 && _route != 'onboarding-1') {
              widget.onAction('@back');
            }
          },
          child: viewport,
        );
      },
    );
  }
}

class _BoardInput extends StatefulWidget {
  const _BoardInput({
    required this.field,
    required this.value,
    required this.secret,
    required this.style,
    required this.onChange,
    required this.onFocus,
    this.onSubmit,
  });

  final FieldSlot field;
  final String value;
  final bool secret;
  final TextStyle style;
  final ValueChanged<String> onChange;
  final ValueChanged<bool> onFocus;
  final VoidCallback? onSubmit;

  @override
  State<_BoardInput> createState() => _BoardInputState();
}

class _BoardInputState extends State<_BoardInput> {
  late final _controller = TextEditingController(text: widget.value);
  late final _focus = FocusNode()..addListener(_focusChanged);

  void _focusChanged() => widget.onFocus(_focus.hasFocus);

  @override
  void didUpdateWidget(_BoardInput oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (_controller.text != widget.value) {
      _controller.value = TextEditingValue(
        text: widget.value,
        selection: TextSelection.collapsed(offset: widget.value.length),
      );
    }
  }

  @override
  void dispose() {
    _focus.removeListener(_focusChanged);
    _focus.dispose();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Semantics(
    label: widget.field.label,
    child: TextField(
      controller: _controller,
      focusNode: _focus,
      style: widget.style,
      keyboardType: widget.field.keyboard,
      textInputAction: widget.onSubmit == null
          ? TextInputAction.done
          : TextInputAction.send,
      obscureText: widget.secret,
      autocorrect: !widget.secret,
      enableSuggestions: !widget.secret,
      inputFormatters: [
        if (widget.field.keyboard == TextInputType.number)
          FilteringTextInputFormatter.digitsOnly,
      ],
      textAlignVertical: TextAlignVertical.center,
      decoration: const InputDecoration(
        border: InputBorder.none,
        isCollapsed: true,
        contentPadding: EdgeInsets.zero,
      ),
      onChanged: widget.onChange,
      onSubmitted: (_) => widget.onSubmit?.call(),
    ),
  );
}
