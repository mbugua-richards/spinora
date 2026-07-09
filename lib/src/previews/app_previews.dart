import 'package:flutter/material.dart';
import 'package:flutter/widget_previews.dart';

Widget previewWrapper(Widget child) {
  return MaterialApp(
    debugShowCheckedModeBanner: false,
    theme: ThemeData(
      scaffoldBackgroundColor: const Color(0xFF12090B),
      colorScheme: ColorScheme.fromSeed(
        seedColor: const Color(0xFFE0B14B),
        brightness: Brightness.dark,
      ),
      useMaterial3: true,
      cardTheme: CardThemeData(
        color: const Color(0xFF241014),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(8),
          side: const BorderSide(color: Color(0xFF6C4B1F)),
        ),
      ),
    ),
    home: child,
  );
}

@Preview(
  group: 'Auth',
  name: 'Casino entrance',
  size: Size(390, 844),
  wrapper: previewWrapper,
)
Widget authPreview() => const _MockAuthPreview();

@Preview(
  group: 'Components',
  name: 'Disclosure card',
  size: Size(390, 220),
  wrapper: previewWrapper,
)
Widget disclosureCardPreview() {
  return Scaffold(
    body: Padding(
      padding: const EdgeInsets.all(20),
      child: Card(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: const [
              Text(
                'This game does not offer real money gambling or an opportunity to win real money.',
                textAlign: TextAlign.center,
              ),
              SizedBox(height: 12),
              CheckboxListTile(
                value: true,
                onChanged: null,
                title: Text('I understand this is a social casino game.'),
                controlAffinity: ListTileControlAffinity.leading,
              ),
            ],
          ),
        ),
      ),
    ),
  );
}

class _MockAuthPreview extends StatelessWidget {
  const _MockAuthPreview();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Icon(Icons.casino, size: 62, color: Color(0xFFFFD66B)),
                const SizedBox(height: 12),
                Text(
                  'Spinora',
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.displaySmall?.copyWith(
                        color: const Color(0xFFFFD66B),
                        fontWeight: FontWeight.w900,
                      ),
                ),
                const SizedBox(height: 24),
                const Card(
                  child: Padding(
                    padding: EdgeInsets.all(18),
                    child: Column(
                      children: [
                        TextField(
                          enabled: false,
                          decoration: InputDecoration(labelText: 'Email'),
                        ),
                        SizedBox(height: 14),
                        TextField(
                          enabled: false,
                          decoration: InputDecoration(labelText: 'Password'),
                        ),
                        SizedBox(height: 18),
                        FilledButton(
                          onPressed: null,
                          child: Text('Sign In'),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
