import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:astrolab/features/calculator/application/calculator_controller.dart'
    show CalculatorAction, AngleMode, CalculatorController, calculatorControllerProvider, CalculatorState;

/// The main calculator screen widget.
/// Displays the expression, result, and keypad.
/// Uses Riverpod for state management.
class CalculatorScreen extends ConsumerWidget {
  const CalculatorScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(calculatorControllerProvider);
    final controller = ref.read(calculatorControllerProvider.notifier);

    return Scaffold(
      appBar: CalculatorAppBar(state: state, controller: controller),
      body: Row(
        children: [
          Expanded(child: CalculatorDisplay(state: state)),
          CalculatorScientificPanel(state: state, controller: controller),
        ],
      ),
      bottomNavigationBar: CalculatorKeypad(controller: controller),
    );
  }
}

class CalculatorAppBar extends StatelessWidget implements PreferredSizeWidget {
  final CalculatorState state;
  final CalculatorController controller;

  const CalculatorAppBar({
    super.key,
    required this.state,
    required this.controller,
  });

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);

  @override
  Widget build(BuildContext context) {
    return AppBar(
      title: const Text('Astrolab'),
      actions: [
        IconButton(
          icon: Icon(
            state.angleMode == AngleMode.deg ? Icons.explore : Icons.navigation,
          ),
          tooltip: 'Toggle angle mode',
          onPressed: () {
            controller.dispatch(CalculatorAction.toggleAngleMode);
          },
        ),
        IconButton(
          icon: const Icon(Icons.history),
          tooltip: 'History',
          onPressed: () {
            // History navigation
          },
        ),
        IconButton(
          icon: const Icon(Icons.settings),
          tooltip: 'Settings',
          onPressed: () {
            // Settings navigation
          },
        ),
      ],
    );
  }
}

class CalculatorDisplay extends StatelessWidget {
  final CalculatorState state;

  const CalculatorDisplay({super.key, required this.state});

  @override
  Widget build(BuildContext context) {
    final displayText = state.result ?? state.displayExpression.ifEmpty(state.expression).ifEmpty('0');

    return Container(
      padding: const EdgeInsets.all(24.0),
      alignment: AlignmentDirectional.bottomEnd,
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 80, maxHeight: 200),
        child: SelectableText(
          displayText,
          style: Theme.of(context).textTheme.displayMedium,
          textAlign: TextAlign.right,
        ),
      ),
    );
  }
}

extension on String {
  String ifEmpty(String fallback) => isEmpty ? fallback : this;
}

class CalculatorKeypad extends StatelessWidget {
  final CalculatorController controller;

  const CalculatorKeypad({super.key, required this.controller});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Container(
      padding: const EdgeInsets.all(8.0),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          _buildRow(context, ['sin', 'cos', 'tan', '^'], theme),
          _buildRow(context, ['7', '8', '9', '+'], theme),
          _buildRow(context, ['4', '5', '6', '-'], theme),
          _buildRow(context, ['1', '2', '3', '*'], theme),
          _buildRow(context, ['AC', '0', '=', '/'], theme),
        ],
      ),
    );
  }

  Widget _buildRow(BuildContext context, List<String> labels, ThemeData theme) {
    return Row(
      children: labels.map((label) {
        final isOperator = ['+', '-', '*', '/', '^'].contains(label);
        final isClear = label == 'AC';
        final isEquals = label == '=';
        final isFunc = ['sin', 'cos', 'tan'].contains(label);

        return Expanded(
          child: Padding(
            padding: const EdgeInsets.all(4.0),
            child: ElevatedButton(
              onPressed: () {
                if (isClear) {
                  controller.dispatch(CalculatorAction.clearAll);
                } else if (isEquals) {
                  controller.dispatch(CalculatorAction.equals);
                } else if (isOperator) {
                  controller.dispatch(CalculatorAction.insertOperator, payload: label);
                } else if (isFunc) {
                  controller.dispatch(CalculatorAction.insertFunction, payload: label);
                } else {
                  controller.dispatch(CalculatorAction.insertDigit, payload: label);
                }
              },
              style: ElevatedButton.styleFrom(
                minimumSize: const Size.fromHeight(50),
                backgroundColor: isEquals
                    ? theme.colorScheme.primary
                    : isOperator
                        ? theme.colorScheme.secondaryContainer
                        : null,
                foregroundColor: isEquals ? theme.colorScheme.onPrimary : null,
              ),
              child: Text(label, style: const TextStyle(fontSize: 18)),
            ),
          ),
        );
      }).toList(),
    );
  }
}

class CalculatorScientificPanel extends StatelessWidget {
  final CalculatorState state;
  final CalculatorController controller;

  const CalculatorScientificPanel({
    super.key,
    required this.state,
    required this.controller,
  });

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.of(context).size.width;
    final isVisible = state.scientificPanelVisible || width > 600;

    if (!isVisible) {
      return IconButton(
        icon: const Icon(Icons.arrow_left),
        tooltip: 'Scientific functions',
        onPressed: () {
          controller.dispatch(CalculatorAction.toggleScientificPanel);
        },
      );
    }

    final functions = [
      {'key': 'asin', 'label': 'asin'},
      {'key': 'acos', 'label': 'acos'},
      {'key': 'atan', 'label': 'atan'},
      {'key': 'log', 'label': 'log'},
      {'key': 'ln', 'label': 'ln'},
      {'key': 'sqrt', 'label': '√'},
      {'key': 'cbrt', 'label': '∛'},
      {'key': 'pi', 'label': 'π'},
      {'key': 'e', 'label': 'e'},
      {'key': 'abs', 'label': 'abs'},
    ];

    return Container(
      width: 140,
      padding: const EdgeInsets.all(8.0),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text('Scientific'),
              IconButton(
                icon: const Icon(Icons.close),
                onPressed: () {
                  controller.dispatch(CalculatorAction.toggleScientificPanel);
                },
              ),
            ],
          ),
          Expanded(
            child: ListView(
              children: functions.map((func) {
                final key = func['key']!;
                final label = func['label']!;
                return Padding(
                  padding: const EdgeInsets.symmetric(vertical: 2.0),
                  child: ElevatedButton(
                    onPressed: () {
                      if (key == 'pi' || key == 'e') {
                        controller.dispatch(CalculatorAction.insertDigit, payload: key);
                      } else {
                        controller.dispatch(CalculatorAction.insertFunction, payload: key);
                      }
                    },
                    child: Text(label),
                  ),
                );
              }).toList(),
            ),
          ),
        ],
      ),
    );
  }
}
