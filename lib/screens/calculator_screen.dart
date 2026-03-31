import 'package:flutter/material.dart';
import 'package:math_expressions/math_expressions.dart';
import '../widgets/calc_button.dart';

class CalculatorScreen extends StatefulWidget {
  const CalculatorScreen({super.key});

  @override
  State<CalculatorScreen> createState() => _CalculatorScreenState();
}

class _CalculatorScreenState extends State<CalculatorScreen> {
  String input = '';
  String result = '0';
  bool isDark = true;
  List<String> history = [];
  bool isClearing = false;
  final parser = GrammarParser();

  void onButtonClick(String value) {
    isClearing = false;
    if (value == 'C') {
      setState(() {
        input = '';
        result = '0';
      });
      return;
    }
    if (value == '⌫') {
      setState(() {
        if (input.isNotEmpty) input = input.substring(0, input.length - 1);
      });
      return;
    }
    if (value == '=') {
      calculateResult();
      return;
    }
    setState(() {
      input += value;
    });
  }

  void calculateResult() {
    try {
      String exp = input
          .replaceAll('×', '*')
          .replaceAll('÷', '/')
          .replaceAll('√', 'sqrt');

      Expression expression = parser.parse(exp);
      ContextModel cm = ContextModel();
      double eval = expression.evaluate(EvaluationType.REAL, cm);

      String finalResult = eval % 1 == 0
          ? eval.toInt().toString()
          : eval.toStringAsFixed(2);

      setState(() {
        result = finalResult;
        history.add("$input = $finalResult");
      });
    } catch (e) {
      setState(() {
        result = 'Error';
      });
    }
  }

  void toggleTheme() => setState(() {
    isDark = !isDark;
  });

  void showHistory() {
    showModalBottomSheet(
      context: context,
      backgroundColor: isDark ? Colors.black : Colors.white,
      builder: (_) => Column(
        children: [
          Expanded(
            child: ListView.builder(
              // ✅ builder instead of .map().toList()
              itemCount: history.length,
              itemBuilder: (_, i) => ListTile(
                title: Text(
                  history[i],
                  style: TextStyle(color: isDark ? Colors.white : Colors.black),
                ),
              ),
            ),
          ),
          TextButton(
            onPressed: () {
              setState(() {
                history.clear();
              });
              Navigator.pop(context);
            },
            child: const Text("Clear History"),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: isDark ? Colors.black : Colors.white,
      appBar: AppBar(
        title: const Text("Calculator"),
        backgroundColor: isDark ? Colors.black : Colors.white,
        actions: [
          IconButton(icon: const Icon(Icons.history), onPressed: showHistory),
          IconButton(
            icon: Icon(isDark ? Icons.light_mode : Icons.dark_mode),
            onPressed: toggleTheme,
          ),
        ],
      ),
      body: Column(
        children: [
          // ✅ Display extracted — only this rebuilds on input change
          Expanded(
            child: _DisplayPanel(input: input, result: result, isDark: isDark),
          ),
          // ✅ Buttons are stable — won't rebuild when display changes
          _ButtonPanel(
            isDark: isDark,
            onButtonClick: onButtonClick,
            isClearing: isClearing,
            onClearAll: () {
              if (!isClearing) {
                isClearing = true;
                setState(() {
                  input = '';
                  result = '0';
                });
              }
            },
          ),
        ],
      ),
    );
  }
}

// ✅ Separate widget — only rebuilds when input/result changes
class _DisplayPanel extends StatelessWidget {
  final String input;
  final String result;
  final bool isDark;

  const _DisplayPanel({
    required this.input,
    required this.result,
    required this.isDark,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      alignment: Alignment.bottomRight,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.end,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Text(
            input,
            style: TextStyle(
              color: isDark ? Colors.white70 : Colors.black54,
              fontSize: 24,
            ),
          ),
          const SizedBox(height: 10),
          Text(
            result,
            style: TextStyle(
              color: isDark ? Colors.white : Colors.black,
              fontSize: 48,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }
}

// ✅ Separate widget — only rebuilds on theme change
class _ButtonPanel extends StatelessWidget {
  final bool isDark;
  final void Function(String) onButtonClick;
  final bool isClearing;
  final VoidCallback onClearAll;

  const _ButtonPanel({
    required this.isDark,
    required this.onButtonClick,
    required this.isClearing,
    required this.onClearAll,
  });

  Widget _buildRow(List<String> buttons, VoidCallback? onLongPressBackspace) {
    return Row(
      children: buttons
          .map(
            (b) => CalcButton(
              text: b,
              onTap: () => onButtonClick(b),
              onLongPress: b == '⌫' ? onLongPressBackspace : null,
            ),
          )
          .toList(),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        _buildRow(['√', '7', '8', '9'], null),
        _buildRow(['÷', '4', '5', '6'], null),
        _buildRow(['×', '1', '2', '3'], null),
        _buildRow(['-', '0', '.', '⌫'], onClearAll),
        _buildRow(['+', 'C', '='], null),
      ],
    );
  }
}
