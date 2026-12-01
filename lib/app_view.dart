import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:math_compute/base.dart';

class AppView extends StatefulWidget {
  const AppView({super.key});

  @override
  State<AppView> createState() => _AppViewState();
}

class _AppViewState extends State<AppView> {
  final controller = TextEditingController();
  final focusNode = FocusNode();
  final scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    controller.addListener(() {
      if (mounted) setState(() {});
    });
  }

  @override
  void dispose() {
    controller.dispose();
    focusNode.dispose();
    scrollController.dispose();
    super.dispose();
  }

  void _scrollToEnd() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!scrollController.hasClients) return;
      scrollController.animateTo(
        scrollController.position.maxScrollExtent,
        duration: const Duration(milliseconds: 100),
        curve: Curves.easeOut,
      );
    });
  }

  double get _displayFontSize {
    final length = controller.text.length;

    if (length > 20) return 24;
    if (length > 16) return 28;
    if (length > 12) return 34;
    if (length > 9) return 38;

    return 42;
  }

  void _insertAtCursor(String token) {
    final text = controller.text;
    final selection = controller.selection;

    final start = selection.isValid ? selection.start : text.length;
    final end = selection.isValid ? selection.end : text.length;

    final updated = text.replaceRange(start, end, token);
    controller.value = TextEditingValue(
      text: updated,
      selection: TextSelection.collapsed(offset: start + token.length),
    );
    _scrollToEnd();
  }

  void _backspaceAtCursor() {
    final text = controller.text;
    final selection = controller.selection;
    if (text.isEmpty) return;

    if (!selection.isValid) {
      final updated = text.substring(0, text.length - 1);
      controller.value = TextEditingValue(
        text: updated,
        selection: TextSelection.collapsed(offset: updated.length),
      );
      return;
    }

    if (!selection.isCollapsed) {
      final updated = text.replaceRange(selection.start, selection.end, '');
      controller.value = TextEditingValue(
        text: updated,
        selection: TextSelection.collapsed(offset: selection.start),
      );
    } else if (selection.start > 0) {
      final updated = text.replaceRange(
        selection.start - 1,
        selection.start,
        '',
      );
      controller.value = TextEditingValue(
        text: updated,
        selection: TextSelection.collapsed(offset: selection.start - 1),
      );
    }
    _scrollToEnd();
  }

  void _setResult(String output) {
    controller.value = TextEditingValue(
      text: output,
      selection: TextSelection.collapsed(offset: output.length),
    );

    _scrollToEnd();
  }

  void _handleKeyTap(String key, String keyName) {
    if (!focusNode.hasFocus) {
      focusNode.requestFocus();
    }

    if (controller.text == 'Error') {
      controller.clear();
    }

    if (key == 'clear') {
      controller.clear();
      _scrollToEnd();
      return;
    }

    if (key == 'backspace') {
      _backspaceAtCursor();
      return;
    }

    if (key == 'equals') {
      try {
        final normalized = controller.text
            .trim()
            .replaceAll('×', '*')
            .replaceAll('÷', '/')
            .replaceAll('−', '-');
        final result = compute(normalized);
        final value = result.clean.toDouble();

        if (!value.isFinite) {
          _setResult('Error');
          return;
        }

        final formatted = value == value.truncateToDouble()
            ? value.toInt().toString()
            : value.toString();
        _setResult(formatted);
      } catch (_) {
        _setResult('Error');
      }
      return;
    }

    final token = switch (key) {
      '0' ||
      '1' ||
      '2' ||
      '3' ||
      '4' ||
      '5' ||
      '6' ||
      '7' ||
      '8' ||
      '9' ||
      '00' ||
      '.' => key,
      _ => keyName,
    };
    _insertAtCursor(token);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final baseStyle =
        theme.textTheme.displayMedium ?? const TextStyle(fontSize: 42);

    return Scaffold(
      backgroundColor: theme.colorScheme.surface,

      body: Column(
        children: [
          const SizedBox(height: 10),
          SafeArea(
            child: Center(
              child: Column(
                children: [
                  Text("Made for"),
                  Text("Marwu", style: TextStyle(fontWeight: FontWeight.bold)),
                ],
              ),
            ),
          ),
          const Spacer(),

          Container(
            alignment: Alignment.bottomRight,
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 0),
            child: TextField(
              //   padding: .symmetric(horizontal: 10, vertical: 15),
              controller: controller,
              focusNode: focusNode,
              scrollController: scrollController,
              autofocus: true,
              readOnly: true,
              showCursor: true,
              enableInteractiveSelection: true,
              keyboardType: TextInputType.none,
              textAlign: TextAlign.end,
              maxLines: 1,
              cursorColor: theme.colorScheme.primary,
              cursorWidth: 2.5,
              style: baseStyle.copyWith(
                fontWeight: FontWeight.w500,

                fontSize: _displayFontSize,
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
              decoration: const InputDecoration(
                border: InputBorder.none,
                enabledBorder: InputBorder.none,
                focusedBorder: InputBorder.none,
                contentPadding: EdgeInsets.zero,
                isDense: true,
                isCollapsed: true,
              ),
            ),
          ),
          const SizedBox(height: 14),
          Container(
            // color: theme.colorScheme.surface,
            padding: const EdgeInsets.only(bottom: 14, right: 14, left: 14),
            child: GridView.builder(
              padding: .zero,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 4,
                mainAxisSpacing: 8,
                crossAxisSpacing: 8,
                //    childAspectRatio: 1.15,
              ),
              itemCount: listKeys.length,
              itemBuilder: (context, index) {
                final key = listKeys[index];
                final isOperator = switch (key) {
                  'percent' ||
                  'divide' ||
                  'multiply' ||
                  'subtract' ||
                  'plus' => true,
                  _ => false,
                };
                final keyName = switch (key) {
                  'clear' => 'AC',
                  'percent' => '%',
                  'backspace' => '⌫',
                  'divide' => '÷',
                  'multiply' => '×',
                  'subtract' => '−',
                  'plus' => '+',
                  'equals' => '=',
                  '00' => '00',
                  _ => key,
                };

                return Material(
                  color: key == 'equals' ? theme.colorScheme.primary : null,
                  clipBehavior: Clip.antiAlias,
                  shape: ContinuousRectangleBorder(
                    borderRadius: BorderRadius.circular(50),
                    side: BorderSide(
                      color: theme.colorScheme.onSurface.withValues(
                        alpha: 0.35,
                      ),
                    ),
                  ),
                  child: InkWell(
                    onTap: () {},
                    onTapDown: (_) => _handleKeyTap(key, keyName),
                    splashFactory:
                        InkSparkle.constantTurbulenceSeedSplashFactory,
                    child: FittedBox(
                      child: Container(
                        padding: const EdgeInsets.all(5),
                        child: Center(
                          child: Text(
                            keyName,
                            style: TextStyle(
                              fontSize: 32,
                              fontWeight: isOperator
                                  ? FontWeight.w600
                                  : FontWeight.w500,
                              color: key == 'clear'
                                  ? theme.colorScheme.error
                                  : key == 'equals'
                                  ? theme.colorScheme.onPrimary
                                  : isOperator
                                  ? theme.colorScheme.primary
                                  : null,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
          const SizedBox(height: 14),
        ],
      ),
    );
  }
}

final listKeys = [
  'clear',
  'percent',
  'backspace',
  'divide',
  '7',
  '8',
  '9',
  'multiply',
  '4',
  '5',
  '6',
  'subtract',
  '1',
  '2',
  '3',
  'plus',
  '00',
  '0',
  '·',
  'equals',
];
