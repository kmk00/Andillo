import 'package:andillo/app/theme/app_theme.dart';
import 'package:andillo/core/dictionary/models.dart';
import 'package:andillo/features/mining/domain/mining_models.dart';
import 'package:andillo/shared/widgets/card_definitions_view.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  testWidgets('formats structured definitions without concatenating tags', (
    tester,
  ) async {
    const raw = '''
[{"type":"structured-content","content":[
  {"tag":"div","data":{"content":"sense-group"},"content":[
    {"tag":"span","data":{"class":"tag","content":"tag"},"content":"adverb"},
    {"tag":"div","data":{"content":"sense"},"content":[
      {"tag":"ul","data":{"content":"glossary"},"content":[
        {"tag":"li","content":"at least"},
        {"tag":"li","content":"at most"}
      ]},
      {"tag":"div","data":{"class":"extra-box","content":"sense-note"},"content":[
        {"tag":"div","data":{"class":"extra-label"},"content":"Note"},
        {"tag":"div","data":{"class":"extra-content"},"content":"expresses a desire or hope"}
      ]},
      {"tag":"div","data":{"class":"extra-box","content":"example-sentence"},"content":[
        {"tag":"div","data":{"content":"example-sentence-a"},"content":[
          {"tag":"span","content":[
            {"tag":"span","content":"せめて"},
            {"tag":"ruby","content":["日",{"tag":"rt","content":"にち"}]},
            {"tag":"ruby","content":["常",{"tag":"rt","content":"じょう"}]},
            {"tag":"ruby","content":["会",{"tag":"rt","content":"かい"}]},
            {"tag":"ruby","content":["話",{"tag":"rt","content":"わ"}]},
            "ができるくらいになりたい。"
          ]}
        ]},
        {"tag":"div","data":{"content":"example-sentence-b"},"content":"At the very least, I'd like to be able to have everyday conversations."}
      ]}
    ]}
  ]},
  {"tag":"div","data":{"content":"attribution"},"content":[
    {"tag":"a","href":"https://example.com","content":"JMdict"},
    " | ",
    {"tag":"a","href":"https://example.com","content":"Tatoeba"}
  ]}
]}]
''';
    final nodes = parseGlossaryJson(raw);

    await tester.pumpWidget(
      MaterialApp(
        theme: AndilloTheme.dark(),
        home: Scaffold(
          body: SingleChildScrollView(
            child: CardDefinitionsView(
              definitions: [
                MiningDefinition(
                  source: 'Test Dictionary',
                  expression: 'せめて',
                  definitions: const ['adverbat least'],
                  nodes: nodes,
                ),
              ],
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Test Dictionary'), findsOneWidget);
    expect(find.text('adverb'), findsOneWidget);
    expect(find.textContaining('at least', findRichText: true), findsWidgets);
    expect(find.textContaining('at most', findRichText: true), findsWidgets);
    expect(find.text('Note'), findsOneWidget);
    expect(
      find.textContaining('expresses a desire or hope', findRichText: true),
      findsOneWidget,
    );
    expect(find.textContaining('せめて', findRichText: true), findsWidgets);
    expect(
      find.textContaining(
        "At the very least, I'd like to be able to have everyday conversations.",
        findRichText: true,
      ),
      findsOneWidget,
    );
    expect(find.text('JMdict | Tatoeba'), findsOneWidget);
    expect(
      find.textContaining('adverbat least', findRichText: true),
      findsNothing,
    );
  });

  testWidgets('renders irregular glossary tables without assertion', (
    tester,
  ) async {
    final nodes = parseGlossaryJson('''
[{"tag":"table","content":[
  {"tag":"tr","data":{"content":"forms-header-row"},"content":[
    {"tag":"th","colSpan":2},
    {"tag":"th","content":"軽い"}
  ]},
  {"tag":"tr","content":[
    {"tag":"th","content":"＊"},
    {"tag":"th","content":"かるい"},
    {"tag":"td","content":"✓"}
  ]}
]}]
''');

    await tester.pumpWidget(
      MaterialApp(
        theme: AndilloTheme.dark(),
        home: Scaffold(
          body: SingleChildScrollView(
            child: CardDefinitionsView(
              definitions: [
                MiningDefinition(
                  source: 'Jitendex.org',
                  expression: '軽い',
                  definitions: const ['light'],
                  nodes: nodes,
                ),
              ],
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.textContaining('軽い', findRichText: true), findsWidgets);
    expect(find.textContaining('かるい', findRichText: true), findsWidgets);
    expect(tester.takeException(), isNull);
  });

  testWidgets('formats legacy flattened definition text', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AndilloTheme.dark(),
        home: const Scaffold(
          body: SingleChildScrollView(
            child: CardDefinitionsView(
              definitions: [
                MiningDefinition(
                  source: 'Legacy',
                  expression: 'せめて',
                  definitions: [
                    'adverbat least at most (even) justNote expresses a desire or hope JMdict | Tatoeba',
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.textContaining('adverb\nat least'), findsOneWidget);
    expect(find.textContaining('\nNote expresses'), findsOneWidget);
    expect(find.textContaining('adverbat least'), findsNothing);
  });
}
