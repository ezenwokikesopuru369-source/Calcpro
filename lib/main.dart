
import 'package:flutter/material.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';
import 'package:math_expressions/math_expressions.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await MobileAds.instance.initialize();
  runApp(const CalcProApp());
}

const Color rose = Color(0xFFFF3B70);
const Color black = Color(0xFF080808);
const Color surface = Color(0xFF1B1B1B);

class CalcProApp extends StatelessWidget {
  const CalcProApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'CalcPro',
      theme: ThemeData.dark().copyWith(
        scaffoldBackgroundColor: black,
        colorScheme: const ColorScheme.dark(
          primary: rose,
          surface: surface,
        ),
      ),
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
  bool scientific = false;

  final List<String> history = [];

  BannerAd? bannerAd;
  bool bannerLoaded = false;

  final String bannerTestId =
      'ca-app-pub-3940256099942544/9214589741';

  @override
  void initState() {
    super.initState();
    loadBanner();
  }

  void loadBanner() {
    bannerAd = BannerAd(
      adUnitId: bannerTestId,
      size: AdSize.banner,
      request: const AdRequest(),
      listener: BannerAdListener(
        onAdLoaded: (ad) {
          if (mounted) {
            setState(() => bannerLoaded = true);
          }
        },
        onAdFailedToLoad: (ad, error) {
          ad.dispose();
        },
      ),
    )..load();
  }

  @override
  void dispose() {
    bannerAd?.dispose();
    super.dispose();
  }

  void addValue(String value) {
    setState(() {
      expression += value;
    });
  }

  void clear() {
    setState(() {
      expression = '';
      result = '0';
    });
  }

  void backspace() {
    setState(() {
      if (expression.isNotEmpty) {
        expression =
            expression.substring(0, expression.length - 1);
      }
    });
  }

  void calculate() {
    if (expression.isEmpty) return;

    try {
      String input = expression
          .replaceAll('×', '*')
          .replaceAll('÷', '/')
          .replaceAll('π', 'pi')
          .replaceAll('%', '/100');

      Parser parser = Parser();
      Expression parsed = parser.parse(input);
      ContextModel context = ContextModel();

      double answer =
          parsed.evaluate(EvaluationType.REAL, context);

      String formatted = answer
          .toStringAsPrecision(10)
          .replaceAll(RegExp(r'\.?0+$'), '');

      setState(() {
        result = formatted;
        history.insert(0, '$expression = $formatted');

        if (history.length > 50) {
          history.removeLast();
        }
      });
    } catch (e) {
      setState(() {
        result = 'Error';
      });
    }
  }

  Widget buildButton(
    String label, {
    Color? color,
    Color? textColor,
    VoidCallback? onTap,
  }) {
    return Padding(
      padding: const EdgeInsets.all(5),
      child: Material(
        color: color ?? surface,
        borderRadius: BorderRadius.circular(18),
        child: InkWell(
          borderRadius: BorderRadius.circular(18),
          onTap: onTap ?? () => addValue(label),
          child: Center(
            child: Text(
              label,
              style: TextStyle(
                fontSize: 21,
                fontWeight: FontWeight.w600,
                color: textColor ?? Colors.white,
              ),
            ),
          ),
        ),
      ),
    );
  }

  void showHistory() {
    showModalBottomSheet(
      context: context,
      backgroundColor: surface,
      isScrollControlled: true,
      builder: (context) {
        return SafeArea(
          child: SizedBox(
            height: 400,
            child: Column(
              children: [
                const Padding(
                  padding: EdgeInsets.all(18),
                  child: Text(
                    'Calculation History',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                Expanded(
                  child: history.isEmpty
                      ? const Center(
                          child: Text('No calculations yet'),
                        )
                      : ListView.builder(
                          itemCount: history.length,
                          itemBuilder: (context, index) {
                            return ListTile(
                              title: Text(history[index]),
                              titleTextStyle: const TextStyle(
                                color: Colors.white,
                                fontSize: 15,
                              ),
                              onTap: () {
                                Navigator.pop(context);
                              },
                            );
                          },
                        ),
                ),
                TextButton(
                  onPressed: () {
                    setState(() => history.clear());
                    Navigator.pop(context);
                  },
                  child: const Text(
                    'Clear History',
                    style: TextStyle(color: rose),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final buttons = <String>[
      if (scientific) ...[
        'sin(', 'cos(', 'tan(', '√(',
        'log(', 'ln(', 'π', '^',
      ],
      'AC', '⌫', '%', '÷',
      '7', '8', '9', '×',
      '4', '5', '6', '-',
      '1', '2', '3', '+',
      '0', '.', '(', ')',
    ];

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: 20,
                vertical: 12,
              ),
              child: Row(
                children: [
                  const Icon(
                    Icons.calculate_rounded,
                    color: rose,
                    size: 30,
                  ),
                  const SizedBox(width: 10),
                  const Text(
                    'CalcPro',
                    style: TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const Spacer(),
                  IconButton(
                    onPressed: showHistory,
                    icon: const Icon(
                      Icons.history,
                      color: rose,
                      size: 28,
                    ),
                  ),
                ],
              ),
            ),

            Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: 18,
              ),
              child: Row(
                children: [
                  Expanded(
                    child: ChoiceChip(
                      label: const Text('Basic'),
                      selected: !scientific,
                      selectedColor: rose,
                      onSelected: (_) {
                        setState(() => scientific = false);
                      },
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: ChoiceChip(
                      label: const Text('Scientific'),
                      selected: scientific,
                      selectedColor: rose,
                      onSelected: (_) {
                        setState(() => scientific = true);
                      },
                    ),
                  ),
                ],
              ),
            ),

            Expanded(
              child: Container(
                width: double.infinity,
                margin: const EdgeInsets.all(16),
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: surface,
                  borderRadius: BorderRadius.circular(24),
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.end,
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      reverse: true,
                      child: Text(
                        expression.isEmpty ? '0' : expression,
                        style: const TextStyle(
                          fontSize: 27,
                          color: Colors.white70,
                        ),
                      ),
                    ),
                    const SizedBox(height: 15),
                    SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      reverse: true,
                      child: Text(
                        result,
                        style: const TextStyle(
                          fontSize: 42,
                          fontWeight: FontWeight.bold,
                          color: rose,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),

            Expanded(
              flex: 2,
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                ),
                child: GridView.count(
                  physics: const NeverScrollableScrollPhysics(),
                  crossAxisCount: 4,
                  children: buttons.map((button) {
                    if (button == 'AC') {
                      return buildButton(
                        button,
                        color: rose,
                        onTap: clear,
                      );
                    }

                    if (button == '⌫') {
                      return buildButton(
                        button,
                        color: const Color(0xFF383838),
                        onTap: backspace,
                      );
                    }

                    if (button == '=') {
                      return buildButton(
                        button,
                        color: rose,
                        onTap: calculate,
                      );
                    }

                    if (['÷', '×', '-', '+', '%', '^']
                        .contains(button)) {
                      return buildButton(
                        button,
                        color: const Color(0xFF49202D),
                        textColor: rose,
                      );
                    }

                    return buildButton(button);
                  }).toList(),
                ),
              ),
            ),

            Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: 12,
              ),
              child: SizedBox(
                height: 58,
                width: double.infinity,
                child: buildButton(
                  '=',
                  color: rose,
                  textColor: Colors.white,
                  onTap: calculate,
                ),
              ),
            ),

            const SizedBox(height: 8),

            if (bannerLoaded && bannerAd != null)
              SizedBox(
                width: bannerAd!.size.width.toDouble(),
                height: bannerAd!.size.height.toDouble(),
                child: AdWidget(ad: bannerAd!),
              ),
          ],
        ),
      ),
    );
  }
}
