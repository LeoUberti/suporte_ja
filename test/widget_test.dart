import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:suporte_ja/data/models/enums.dart';
import 'package:suporte_ja/ui/widgets/common_widgets.dart';
import 'package:suporte_ja/ui/widgets/status_chip.dart';

void main() {
  testWidgets('StatusChip mostra o nome do status', (tester) async {
    await tester.pumpWidget(const MaterialApp(
      home: Scaffold(body: StatusChip(status: TicketStatus.emAndamento)),
    ));
    expect(find.text('Em andamento'), findsOneWidget);
  });

  testWidgets('LoadingButton desabilita enquanto carrega', (tester) async {
    var taps = 0;
    await tester.pumpWidget(MaterialApp(
      home: Scaffold(
        body: LoadingButton(
          label: 'Entrar',
          isLoading: true,
          onPressed: () => taps++,
        ),
      ),
    ));
    await tester.tap(find.byType(FilledButton));
    expect(taps, 0);
    expect(find.byType(CircularProgressIndicator), findsOneWidget);
  });
}
