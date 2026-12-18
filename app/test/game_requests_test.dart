import 'package:app_manager_mobile/models/report_model.dart';
import 'package:flutter_test/flutter_test.dart';

/// Game requests ("which game should we add?") from the game-collection apps
/// arrive as reports with category game_request and their picks in
/// meta.game_request; the Reports tab's Games view tallies them per app.
void main() {
  ReportModel req(String app, List<String> picks, {String text = '', String at = '1'}) =>
      ReportModel.fromJson({
        'id': '$app-$at',
        'app_name': app,
        'category': 'game_request',
        'message': 'Picks: ${picks.join(', ')}',
        'received_at': at,
        'meta': {
          'game_request': {'picks': picks, 'text': text, 'locale': 'en'},
        },
      });

  test('picks and note are read from meta.game_request', () {
    final r = req('Washi', ['sudoku', 'nonogram'], text: 'Killer sudoku please');
    expect(r.isGameRequest, isTrue);
    expect(r.requestedGames, ['sudoku', 'nonogram']);
    expect(r.requestNote, 'Killer sudoku please');
  });

  test('a normal report is not a game request and has no picks', () {
    final r = ReportModel.fromJson({'id': 'x', 'category': 'bug', 'message': 'crash'});
    expect(r.isGameRequest, isFalse);
    expect(r.requestedGames, isEmpty);
    expect(tallyGameRequests([r]), isEmpty);
  });

  test('tally counts each game once per request, per app, most wanted first', () {
    final t = tallyGameRequests([
      req('Washi', ['sudoku', 'sudoku', 'nonogram'], at: '1'),
      req('Washi', ['sudoku'], text: 'more!', at: '3'),
      req('Veranda', ['konken'], at: '2'),
      ReportModel.fromJson({'id': 'b', 'app_name': 'Washi', 'category': 'bug', 'message': 'x'}),
    ]);
    expect(t.map((x) => x.app), ['Washi', 'Veranda']);
    expect(t.first.senders, 2);
    expect(t.first.votes.map((e) => '${e.key}=${e.value}'), ['sudoku=2', 'nonogram=1']);
    expect(t.first.notes, ['more!']);
  });

  test('a request without picks keeps its message as a note', () {
    final r = ReportModel.fromJson({
      'id': 'y', 'app_name': 'Pocket Glow', 'category': 'game_request', 'message': 'Add pinball',
    });
    expect(tallyGameRequests([r]).single.notes, ['Add pinball']);
  });

  test('ids read as names', () {
    expect(gameIdLabel('gin_rummy'), 'Gin Rummy');
    expect(gameIdLabel('2048'), '2048');
  });
}
