
import 'package:flutter/material.dart';
import 'package:math_expressions/math_expressions.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const CalcProApp());
}

const Color background = Color(0xFF080808);
const Color surface = Color(0xFF181818);
const Color rose = Color(0xFFFF3B70);

class CalcProApp extends StatelessWidget {
  const CalcProApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: ThemeData.dark(),
      home: const CalculatorPage(),
    );
  }
}

class CalculatorPage extends StatefulWidget {
  const CalculatorPage({super.key});

  @override
  State<CalculatorPage> createState() => _CalculatorPageState();
}

class _CalculatorPageState extends State<CalculatorPage> {
  String expression = '';
  String result = '0';

  void press(String value) {
    setState(() {
      if (value == 'AC') {
        expression = '';
        result = '0';
      } else if (value == 'DEL') {
        if (expression.isNotEmpty) {
          expression =
              expression.substring(0, expression.length - 1);
        }
      } else if (value == '=') {
        calculate();
      } else {
        expression += value;
      }
    });
  }

  
void calculate() {
  try {
    if (expression.isEmpty) return;

    String calculation = expression
        .replaceAll('×', '*')
        .replaceAll('÷', '/');

    // Convert percentages such as 50% to 50/100.
    calculation = calculation.replaceAllMapped(
      RegExp(r'(\d+\.?\d*)%'),
      (match) => '(${match.group(1)}/100)',
    );

    final parser = Parser();
    final parsed = parser.parse(calculation);

    final answer = parsed.evaluate(
      EvaluationType.REAL,
      ContextModel(),
    );

    if (!answer.isFinite) {
      result = 'Error';
    } else {
      result = answer == answer.roundToDouble()
          ? answer.toInt().toString()
          : answer.toStringAsPrecision(10);
    }
  } catch (_) {
    result = 'Error';
  }
}

  Widget buildButton(String text, {Color? color}) {
    return Expanded(
      child: Padding(
        padding: const EdgeInsets.all(5),
        child: SizedBox(
          height: 65,
          child: ElevatedButton(
            onPressed: () => press(text),
            style: ElevatedButton.styleFrom(
              backgroundColor: color ?? surface,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(18),
              ),
              elevation: 0,
            ),
            child: Text(
              text,
              style: const TextStyle(
                fontSize: 23,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget buildRow(List<String> buttons) {
    return Row(
      children: buttons.map((button) {
        Color? color;

        if (button == '=' ||
            ['+', '-', '×', '÷'].contains(button)) {
          color = rose;
        } else if (['AC', 'DEL', '%'].contains(button)) {
          color = const Color(0xFF303030);
        }

        return buildButton(button, color: color);
      }).toList(),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: background,
      appBar: AppBar(
        backgroundColor: background,
        title: const Text(
          'CalcPro',
          style: TextStyle(
            color: Colors.white,
            fontSize: 25,
            fontWeight: FontWeight.bold,
          ),
        ),
        actions: [
          IconButton(
            onPressed: () {},
            icon: const Icon(
              Icons.science_outlined,
              color: rose,
            ),
          ),
        ],
      ),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.all(25),
                alignment: Alignment.bottomRight,
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.end,
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      expression,
                      style: const TextStyle(
                        color: Colors.white54,
                        fontSize: 27,
                      ),
                    ),
                    const SizedBox(height: 15),
                    FittedBox(
                      child: Text(
                        result,
                        style: const TextStyle(
                          color: rose,
                          fontSize: 48,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const Divider(color: Colors.white12),
            const SizedBox(height: 10),
            buildRow(['AC', 'DEL', '%', '÷']),
            buildRow(['7', '8', '9', '×']),
            buildRow(['4', '5', '6', '-']),
            buildRow(['1', '2', '3', '+']),
            buildRow(['0', '.', '00', '=']),
            const SizedBox(height: 15),
          ],
        ),
      ),
    );
  }
}
