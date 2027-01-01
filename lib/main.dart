
import 'package:flutter/material.dart';
import 'package:math_expressions/math_expressions.dart';
import 'dart:math' as math;
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const CalcProApp());
}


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
  int selectedTheme = 0;

Color get background {
  if (selectedTheme == 1) {
    return const Color(0xFFF4F4F4);
  }
  if (selectedTheme == 2) {
    return const Color(0xFF101B15);
  }
  return const Color(0xFF080808);
}

Color get surface {
  if (selectedTheme == 1) {
    return const Color(0xFFFFFFFF);
  }
  if (selectedTheme == 2) {
    return const Color(0xFF17251E);
  }
  return const Color(0xFF181818);
}

Color get rose {
  if (selectedTheme == 1) {
    return const Color(0xFFD93665);
  }
  if (selectedTheme == 2) {
    return const Color(0xFF65D99A);
  }
  return const Color(0xFFFF3B70);
}
  Color get textColor {
  return selectedTheme == 1
      ? const Color(0xFF222222)
      : Colors.white;
}

Color get mutedTextColor {
  return selectedTheme == 1
      ? Colors.black54
      : Colors.white54;
}
  String expression = '';
  String result = '0';
  bool scientific = false;
  bool degree = true;
  bool showOnlyAnswer = false;

  final List<String> history = [];

  @override
void initState() {
  super.initState();
  loadHistory();
  loadTheme();
}
Future<void> loadTheme() async {
  final prefs = await SharedPreferences.getInstance();

  if (!mounted) return;

  setState(() {
    selectedTheme = prefs.getInt('calc_theme') ?? 0;
  });
}

Future<void> saveTheme() async {
  final prefs = await SharedPreferences.getInstance();
  await prefs.setInt('calc_theme', selectedTheme);
}
Future<void> loadHistory() async {
  final prefs = await SharedPreferences.getInstance();

  final savedHistory =
      prefs.getStringList('calc_history') ?? [];

  if (!mounted) return;

  setState(() {
    history
      ..clear()
      ..addAll(savedHistory);
  });
}

Future<void> saveHistoryToStorage() async {
  final prefs = await SharedPreferences.getInstance();

  await prefs.setStringList('calc_history', history);
}

  
void press(String value) {
  setState(() {
    if (value == '=') {
  if (expression.isNotEmpty) {
    calculate();
    showOnlyAnswer = true;
  }
  return;
    }

if (value != 'DEL') {
  showOnlyAnswer = false;
}
    if (value == 'AC') {
      expression = '';
      result = '0';
      showOnlyAnswer = false;
    } else if (value == 'DEL') {
      if (expression.isNotEmpty) {
        expression =
            expression.substring(0, expression.length - 1);
      }

      if (expression.isEmpty) {
        result = '0';
      } else {
        calculate(saveHistory: false);
      }
    } else if (value == '%') {
      expression += '/100';
    } else if (value == 'x²') {
      expression += '^2';
      calculate(saveHistory: false);
    } else if (value == '√') {
      expression += 'sqrt(';
    } else if (value == 'sin' ||
        value == 'cos' ||
        value == 'tan' ||
        value == 'log' ||
        value == 'ln') {
      expression += '$value(';
    } else if (value == 'π') {
      expression += 'pi';
    } else if (value == 'e') {
      expression += 'e';
    } else if (value == '×') {
      expression += '*';
    } else if (value == '÷') {
      expression += '/';
    } else if (value == 'RAD/DEG') {
      degree = !degree;
    } else {
      expression += value;
    }

    if (value != 'AC' &&
        value != 'DEL' &&
        value != '=' &&
        expression.isNotEmpty) {
      calculate(saveHistory: false);
    }
  });
}

  void calculate({bool saveHistory = true}) {
    try {
      if (expression.isEmpty) return;

      String calculation = expression;

      calculation = calculation.replaceAllMapped(
        RegExp(r'sin\(([^()]*)\)'),
        (match) {
          double x = double.parse(match.group(1)!);
          if (degree) x = x * math.pi / 180;
          return math.sin(x).toString();
        },
      );

      calculation = calculation.replaceAllMapped(
        RegExp(r'cos\(([^()]*)\)'),
        (match) {
          double x = double.parse(match.group(1)!);
          if (degree) x = x * math.pi / 180;
          return math.cos(x).toString();
        },
      );

      calculation = calculation.replaceAllMapped(
        RegExp(r'tan\(([^()]*)\)'),
        (match) {
          double x = double.parse(match.group(1)!);
          if (degree) x = x * math.pi / 180;
          return math.tan(x).toString();
        },
      );

      
calculation = calculation.replaceAllMapped(
  RegExp(r'log\(([^()]*)\)'),
  (match) => (
    math.log(
      double.parse(match.group(1)!),
    ) / math.ln10
  ).toString(),
);

      calculation = calculation.replaceAllMapped(
        RegExp(r'ln\(([^()]*)\)'),
        (match) => math.log(
          double.parse(match.group(1)!),
        ).toString(),
      );

      calculation = calculation.replaceAll('×', '*');
      calculation = calculation.replaceAll('÷', '/');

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

       if (saveHistory) {
  history.insert(0, '$expression = $result');

  if (history.length > 30) {
    history.removeLast();
  }

  saveHistoryToStorage();
       }
      }
    } catch (_) {
  if (saveHistory) {
    result = 'Error';
  }
}
}
  Widget buildButton(String text, {Color? color}) {
  return Expanded(
    child: Padding(
      padding: const EdgeInsets.all(4),
      child: SizedBox(
        height: 58,
        child: ElevatedButton(
          onPressed: () => press(text),
          style: ElevatedButton.styleFrom(
            backgroundColor: color ?? surface,
            foregroundColor: textColor,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
            elevation: 0,
          ),
          child: FittedBox(
            child: Text(
              text,
              style: TextStyle(
                fontSize: 19,
                fontWeight: FontWeight.w600,
                color: textColor,
              ),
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
        color = selectedTheme == 1
            ? const Color(0xFFE8E8E8)
            : selectedTheme == 2
                ? const Color(0xFF263D30)
                : const Color(0xFF303030);
      } else {
        color = surface;
      }

      return buildButton(button, color: color);
    }).toList(),
  );
}
  void showThemeSelector() {
  showModalBottomSheet(
    context: context,
    backgroundColor: surface,
    builder: (context) {
      return Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Padding(
            padding: const EdgeInsets.all(18),
            child: Text(
              'Choose Calculator Theme',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: rose,
              ),
            ),
          ),
          ListTile(
            leading: const Icon(Icons.dark_mode),
            title: const Text('Midnight Rose'),
            trailing: selectedTheme == 0
                ? Icon(Icons.check, color: rose)
                : null,
            onTap: () {
              setState(() {
                selectedTheme = 0;
              });
              saveTheme();
              Navigator.pop(context);
            },
          ),
          ListTile(
            leading: const Icon(Icons.light_mode),
            title: const Text('Clean Light'),
            trailing: selectedTheme == 1
                ? Icon(Icons.check, color: rose)
                : null,
            onTap: () {
              setState(() {
                selectedTheme = 1;
              });
              saveTheme();
              Navigator.pop(context);
            },
          ),
          ListTile(
            leading: const Icon(Icons.eco),
            title: const Text('Emerald'),
            trailing: selectedTheme == 2
                ? Icon(Icons.check, color: rose)
                : null,
            onTap: () {
              setState(() {
                selectedTheme = 2;
              });
              saveTheme();
              Navigator.pop(context);
            },
          ),
          const SizedBox(height: 15),
        ],
      );
    },
  );
  }
  
  void showHistory() {
  showModalBottomSheet(
    context: context,
    backgroundColor: surface,
    builder: (context) {
      return StatefulBuilder(
        builder: (context, modalSetState) {
          return SizedBox(
            height: 400,
            child: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.all(18),
                  child: Row(
                    mainAxisAlignment:
                        MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                       'Calculation History',
                      style: TextStyle(
                       fontSize: 20,
                       fontWeight: FontWeight.bold,
                       color: rose,
                     ),
                  ),
                        
                        
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                          color: rose,
                        ),
                      ),
                      TextButton(
                        onPressed: () {
                         setState(() {
                          history.clear();
                        });

                          saveHistoryToStorage();
                          modalSetState(() {});
                     },    
                        
                        child: const Text(
                          'Clear All',
                          style: TextStyle(color: rose),
                        ),
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: history.isEmpty
                      ? const Center(
                          child: Text('No history yet'),
                        )
                      : ListView.builder(
                          itemCount: history.length,
                          itemBuilder: (context, index) {
                            return ListTile(
                              title: Text(history[index]),
                              trailing: IconButton(
                                icon: const Icon(
                                  Icons.delete_outline,
                                  color: rose,
                                ),
                                onPressed: () {
                                  setState(() {
                                    history.removeAt(index);
                                  });
                                  saveHistoryToStorage();
                                  modalSetState(() {});
                                },
                              ),
                              onTap: () {
                                setState(() {
                                  expression = history[index]
                                      .split(' = ')[0];
                                  result = history[index]
                                      .split(' = ')[1];
                                  showOnlyAnswer = false;
                                });
                                Navigator.pop(context);
                              },
                            );
                          },
                        ),
                ),
              ],
            ),
          );
        },
      );
    },
  );
  }

@override
Widget build(BuildContext context) {
  return Theme(
    data: selectedTheme == 1
        ? ThemeData.light()
        : ThemeData.dark(),
    child: Scaffold(
      backgroundColor: background,
      appBar: AppBar(
        backgroundColor: background,
        title: Text(
          'CalcPro',
          style: TextStyle(
            fontSize: 25,
            fontWeight: FontWeight.bold,
            color: textColor,
          ),
        ),
        actions: [
          IconButton(
            onPressed: showThemeSelector,
            icon: Icon(Icons.palette_outlined, color: rose),
          ),
          IconButton(
            onPressed: showHistory,
            icon: Icon(Icons.history, color: rose),
          ),
          IconButton(
            onPressed: () {
              setState(() {
                scientific = !scientific;
              });
            },
            icon: Icon(
              scientific
                  ? Icons.calculate
                  : Icons.science_outlined,
              color: rose,
            ),
            tooltip: 'Switch calculator mode',
          ),
        ],
      ),
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: 20,
                vertical: 5,
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    scientific ? 'SCIENTIFIC MODE' : 'BASIC MODE',
                    style: TextStyle(
                      color: rose,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  if (scientific)
                    TextButton(
                      onPressed: () {
                        setState(() {
                          degree = !degree;
                        });
                      },
                      child: Text(
                        degree ? 'DEG' : 'RAD',
                        style: TextStyle(color: rose),
                      ),
                    ),
                ],
              ),
            ),
            Expanded(
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.all(22),
                alignment: Alignment.bottomRight,
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.end,
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    if (!showOnlyAnswer)
                      Text(
                        expression,
                        style: TextStyle(
                          color: mutedTextColor,
                          fontSize: 24,
                        ),
                      ),
                    const SizedBox(height: 12),
                    FittedBox(
                      child: Text(
                        result,
                        style: TextStyle(
                          color: rose,
                          fontSize: 45,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            Divider(
              color: selectedTheme == 1
                  ? Colors.black12
                  : Colors.white12,
            ),
            if (scientific) ...[
              buildRow(['sin', 'cos', 'tan', '√']),
              buildRow(['log', 'ln', 'x²', '^']),
              buildRow(['π', 'e', '(', ')']),
            ],
            buildRow(['AC', 'DEL', '%', '÷']),
            buildRow(['7', '8', '9', '×']),
            buildRow(['4', '5', '6', '-']),
            buildRow(['1', '2', '3', '+']),
            buildRow(['0', '.', '00', '=']),
            const SizedBox(height: 8),
          ],
        ),
      ),
    ),
  );
}
