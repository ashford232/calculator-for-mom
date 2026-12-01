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

  double _displayFontSize(double maxWidth, bool isLandscape) {
    final length = controller.text.length;
    final base = isLandscape
        ? (maxWidth * 0.11).clamp(28.0, 56.0)
        : (maxWidth * 0.12).clamp(32.0, 54.0);

    final factor = switch (length) {
      > 20 => 0.56,
      > 16 => 0.66,
      > 12 => 0.80,
      > 9 => 0.90,
      _ => 1.0,
    };

    return base * factor;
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

  Widget _buildHeader(BuildContext context, {required bool compact}) {
    final theme = Theme.of(context);
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          'Made for',
          style: compact
              ? theme.textTheme.labelMedium
              : theme.textTheme.bodyMedium,
        ),
        Text(
          'Marwu',
          style: TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: compact ? 14 : 16,
          ),
        ),
      ],
    );
  }

  Widget _buildDisplay(
    BuildContext context, {
    required double maxWidth,
    required bool isLandscape,
  }) {
    final theme = Theme.of(context);
    final baseStyle =
        theme.textTheme.displayMedium ?? const TextStyle(fontSize: 42);

    return Container(
      alignment: Alignment.bottomRight,
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
      child: TextField(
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
          fontSize: _displayFontSize(maxWidth, isLandscape),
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
    );
  }

  Widget _buildKeyButton(BuildContext context, String key, double buttonSize) {
    final theme = Theme.of(context);
    final isOperator = switch (key) {
      'percent' || 'divide' || 'multiply' || 'subtract' || 'plus' => true,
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

    final labelSize = (buttonSize * 0.30).clamp(14.0, 28.0);

    return Material(
      color: key == 'equals' ? theme.colorScheme.primary : null,
      clipBehavior: Clip.antiAlias,
      shape: ContinuousRectangleBorder(
        borderRadius: BorderRadius.circular(buttonSize * 0.42),
        side: BorderSide(
          color: theme.colorScheme.onSurface.withValues(alpha: 0.35),
        ),
      ),
      child: InkWell(
        onTap: () {},
        onTapDown: (_) => _handleKeyTap(key, keyName),
        splashFactory: InkSparkle.constantTurbulenceSeedSplashFactory,
        child: Center(
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: Padding(
              padding: const EdgeInsets.all(15),
              child: Text(
                keyName,
                style: TextStyle(
                  fontSize: labelSize,
                  fontWeight: isOperator ? FontWeight.w600 : FontWeight.w500,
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
  }

  Widget _buildKeypad(BuildContext context) {
    const rows = 5;
    const cols = 4;
    const spacing = 8.0;

    return LayoutBuilder(
      builder: (context, constraints) {
        final horizontalPadding = 14.0;
        final usableWidth = constraints.maxWidth - (horizontalPadding * 2);
        final cellWidth = (usableWidth - spacing * (cols - 1)) / cols;

        // Cap height per button so it never turns into a tall rectangle
        final maxRowHeight = constraints.maxHeight.isFinite
            ? (constraints.maxHeight - 16 - spacing * (rows - 1)) / rows
            : cellWidth;
        final rowHeight = cellWidth < maxRowHeight ? cellWidth : maxRowHeight;

        return Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: List.generate(rows, (rowIndex) {
              return Padding(
                padding: EdgeInsets.only(
                  bottom: rowIndex < rows - 1 ? spacing : 0,
                ),
                child: SizedBox(
                  height: rowHeight,
                  child: Row(
                    children: List.generate(cols, (colIndex) {
                      final key = listKeys[rowIndex * cols + colIndex];
                      return Expanded(
                        child: Padding(
                          padding: EdgeInsets.only(
                            right: colIndex < cols - 1 ? spacing : 0,
                          ),
                          child: _buildKeyButton(context, key, rowHeight),
                        ),
                      );
                    }),
                  ),
                ),
              );
            }),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      backgroundColor: theme.colorScheme.surface,
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            final isLandscape =
                constraints.maxWidth > constraints.maxHeight &&
                constraints.maxWidth >= 560;

            if (isLandscape) {
              final maxContainerWidth = constraints.maxWidth.clamp(0.0, 960.0);
              return Center(
                child: ConstrainedBox(
                  constraints: BoxConstraints(maxWidth: maxContainerWidth),
                  child: Row(
                    children: [
                      Expanded(
                        flex: 4,
                        child: Padding(
                          padding: const EdgeInsets.all(12),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              _buildHeader(context, compact: true),
                              const Spacer(),
                              _buildDisplay(
                                context,
                                maxWidth: maxContainerWidth * 0.4,
                                isLandscape: true,
                              ),
                            ],
                          ),
                        ),
                      ),
                      Expanded(flex: 6, child: _buildKeypad(context)),
                    ],
                  ),
                ),
              );
            }

            final maxPortraitWidth = constraints.maxWidth.clamp(0.0, 520.0);
            return Center(
              child: ConstrainedBox(
                constraints: BoxConstraints(maxWidth: maxPortraitWidth),
                child: Column(
                  children: [
                    const Spacer(),
                    _buildDisplay(
                      context,
                      maxWidth: maxPortraitWidth,
                      isLandscape: false,
                    ),
                    _buildKeypad(context),
                    const SizedBox(height: 8),
                  ],
                ),
              ),
            );
          },
        ),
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
  '.',
  'equals',
];
