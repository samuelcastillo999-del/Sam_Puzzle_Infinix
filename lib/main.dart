import 'dart:math';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() => runApp(const SamPuzzleApp());

class SamPuzzleApp extends StatefulWidget {
  const SamPuzzleApp({super.key});
  @override
  State<SamPuzzleApp> createState() => _SamPuzzleAppState();
}

class _SamPuzzleAppState extends State<SamPuzzleApp> {
  ThemeMode mode = ThemeMode.system;
  @override
  Widget build(BuildContext context) => MaterialApp(
    title: 'Sam_Puzzle Infinix',
    debugShowCheckedModeBanner: false,
    themeMode: mode,
    theme: ThemeData(colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF6750A4), brightness: Brightness.light), useMaterial3: true),
    darkTheme: ThemeData(colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFFB69CFF), brightness: Brightness.dark), useMaterial3: true),
    home: HomePage(onTheme: (v) => setState(() => mode = v), themeMode: mode),
  );
}

class HomePage extends StatefulWidget {
  final ValueChanged<ThemeMode> onTheme;
  final ThemeMode themeMode;
  const HomePage({super.key, required this.onTheme, required this.themeMode});
  @override
  State<HomePage> createState() => _HomePageState();
}
class _HomePageState extends State<HomePage> {
  int best = 0;
  @override
  void initState() { super.initState(); _load(); }
  Future<void> _load() async {
    final p = await SharedPreferences.getInstance();
    if (mounted) setState(() => best = p.getInt('best_total') ?? 0);
  }
  final games = const [
    ('Puzzle deslizante', 'Ordena los números moviendo las fichas.', Icons.grid_3x3, Colors.deepPurple),
    ('Rompecabezas', 'Intercambia piezas para reconstruir la imagen.', Icons.extension, Colors.teal),
    ('Puzzle de bloques', 'Completa filas y columnas.', Icons.view_module, Colors.orange),
    ('Combina colores', 'Intercambia colores y forma grupos de tres.', Icons.palette, Colors.pink),
  ];
  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Sam_Puzzle Infinix', style: TextStyle(fontWeight: FontWeight.bold)), actions: [
      PopupMenuButton<ThemeMode>(tooltip: 'Tema', icon: const Icon(Icons.contrast), onSelected: widget.onTheme, itemBuilder: (_) => const [
        PopupMenuItem(value: ThemeMode.light, child: Text('Claro')),
        PopupMenuItem(value: ThemeMode.dark, child: Text('Oscuro')),
        PopupMenuItem(value: ThemeMode.system, child: Text('Automático')),
      ])
    ]),
    body: ListView(padding: const EdgeInsets.all(18), children: [
      Container(padding: const EdgeInsets.all(20), decoration: BoxDecoration(gradient: const LinearGradient(colors: [Color(0xFF6750A4), Color(0xFF2196A6)]), borderRadius: BorderRadius.circular(24)),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          const Text('¡Tu próximo desafío empieza aquí!', style: TextStyle(color: Colors.white, fontSize: 21, fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          const Text('Cuatro juegos. Retos sin fin. Juega donde quieras.', style: TextStyle(color: Colors.white70)),
          const SizedBox(height: 16),
          Row(children: [const Icon(Icons.emoji_events, color: Colors.amber), const SizedBox(width: 8), Text('Récord acumulado: $best', style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w600))])
        ])),
      const SizedBox(height: 22),
      const Text('MODOS DE JUEGO', style: TextStyle(fontWeight: FontWeight.bold, letterSpacing: 1.2)),
      const SizedBox(height: 12),
      ...List.generate(games.length, (i) => Card(
        margin: const EdgeInsets.only(bottom: 12), clipBehavior: Clip.antiAlias,
        child: ListTile(contentPadding: const EdgeInsets.all(14), leading: CircleAvatar(radius: 27, backgroundColor: games[i].$4.withOpacity(.16), child: Icon(games[i].$3, color: games[i].$4, size: 28)),
          title: Text(games[i].$1, style: const TextStyle(fontWeight: FontWeight.bold)),
          subtitle: Text(games[i].$2),
          trailing: const Icon(Icons.chevron_right),
          onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => GamePage(index: i, title: games[i].$1))),
        )
      )),
      const SizedBox(height: 8),
      const Center(child: Text('Funciona sin conexión • Progreso guardado en el dispositivo', textAlign: TextAlign.center, style: TextStyle(fontSize: 12, color: Colors.grey)))
    ]),
  );
}

class GamePage extends StatefulWidget {
  final int index;
  final String title;
  const GamePage({super.key, required this.index, required this.title});
  @override
  State<GamePage> createState() => _GamePageState();
}
class _GamePageState extends State<GamePage> {
  final rng = Random();
  int score = 0, level = 1, moves = 0;
  List<int> slide = [];
  List<int> jigsaw = [];
  List<int> colors = [];
  List<int> blocks = List.filled(64, 0);
  int selected = -1;
  bool busy = false;

  @override
  void initState() { super.initState(); _load(); _reset(); }
  Future<void> _load() async {
    final p = await SharedPreferences.getInstance();
    if (mounted) setState(() { score = p.getInt('score_${widget.index}') ?? 0; level = p.getInt('level_${widget.index}') ?? 1; });
  }
  Future<void> _save() async {
    final p = await SharedPreferences.getInstance();
    await p.setInt('score_${widget.index}', score);
    await p.setInt('level_${widget.index}', level);
    final best = p.getInt('best_total') ?? 0;
    if (score > best) await p.setInt('best_total', score);
  }
  void _reset() {
    setState(() {
      moves = 0; selected = -1;
      if (widget.index == 0) {
        slide = List.generate(9, (i) => (i + 1) % 9);
        // Shuffle by legal moves, preserving solvability.
        int blank = 8;
        for (int n = 0; n < 120 + level * 12; n++) {
          final opts = <int>[];
          if (blank % 3 > 0) opts.add(blank - 1);
          if (blank % 3 < 2) opts.add(blank + 1);
          if (blank >= 3) opts.add(blank - 3);
          if (blank < 6) opts.add(blank + 3);
          final next = opts[rng.nextInt(opts.length)];
          slide[blank] = slide[next]; slide[next] = 0; blank = next;
        }
      } else if (widget.index == 1) {
        jigsaw = List.generate(9, (i) => i)..shuffle(rng);
      } else if (widget.index == 2) {
        blocks = List.filled(64, 0);
      } else {
        colors = List.generate(49, (_) => rng.nextInt(5));
      }
    });
  }
  void _gain(int points) {
    setState(() { score += points; moves++; });
    _save();
  }
  void _nextLevel() {
    setState(() => level++);
    _save(); _reset();
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('¡Nivel $level desbloqueado!')));
  }
  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: Text(widget.title), actions: [IconButton(onPressed: _reset, tooltip: 'Reiniciar', icon: const Icon(Icons.refresh))]),
    body: ListView(padding: const EdgeInsets.all(18), children: [
      Row(children: [ _stat('NIVEL', '$level'), const SizedBox(width: 10), _stat('PUNTOS', '$score'), const SizedBox(width: 10), _stat('MOVIMIENTOS', '$moves') ]),
      const SizedBox(height: 22),
      if (widget.index == 0) _sliding(),
      if (widget.index == 1) _jigsaw(),
      if (widget.index == 2) _blockGame(),
      if (widget.index == 3) _colorGame(),
      const SizedBox(height: 20),
      OutlinedButton.icon(onPressed: _reset, icon: const Icon(Icons.restart_alt), label: const Text('Reiniciar partida')),
      const SizedBox(height: 10),
      Text('Récord y progreso guardados en este dispositivo.', textAlign: TextAlign.center, style: TextStyle(color: Theme.of(context).hintColor, fontSize: 12))
    ]),
  );
  Widget _stat(String label, String value) => Expanded(child: Container(padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 6), decoration: BoxDecoration(color: Theme.of(context).colorScheme.surfaceContainerHighest, borderRadius: BorderRadius.circular(14)), child: Column(children: [Text(label, style: const TextStyle(fontSize: 9, letterSpacing: .8)), const SizedBox(height: 4), Text(value, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 17))])));
  Widget _sliding() => Column(children: [
    const Text('Ordena los números del 1 al 8. El espacio vacío queda al final.', textAlign: TextAlign.center),
    const SizedBox(height: 14),
    AspectRatio(aspectRatio: 1, child: GridView.builder(physics: const NeverScrollableScrollPhysics(), itemCount: 9, gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: 3, crossAxisSpacing: 7, mainAxisSpacing: 7), itemBuilder: (_, i) {
      final v = slide[i];
      return InkWell(onTap: () => _moveSlide(i), borderRadius: BorderRadius.circular(16), child: Container(decoration: BoxDecoration(color: v == 0 ? Theme.of(context).colorScheme.surfaceContainerHighest : Theme.of(context).colorScheme.primaryContainer, borderRadius: BorderRadius.circular(16)), child: Center(child: Text(v == 0 ? '' : '$v', style: TextStyle(fontSize: 30, fontWeight: FontWeight.bold, color: Theme.of(context).colorScheme.onPrimaryContainer)))));
    })),
  ]);
  void _moveSlide(int i) {
    final z = slide.indexOf(0);
    if ((i ~/ 3 - z ~/ 3).abs() + (i % 3 - z % 3).abs() != 1) return;
    setState(() { slide[z] = slide[i]; slide[i] = 0; moves++; });
    _gain(5);
    if (List.generate(9, (i) => (i + 1) % 9).toString() == slide.toString()) _nextLevel();
  }
  Widget _jigsaw() => Column(children: [
    const Text('Toca dos piezas para intercambiarlas y ordenar la imagen numerada.'),
    const SizedBox(height: 14),
    AspectRatio(aspectRatio: 1, child: GridView.builder(physics: const NeverScrollableScrollPhysics(), itemCount: 9, gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: 3, crossAxisSpacing: 5, mainAxisSpacing: 5), itemBuilder: (_, i) {
      final v = jigsaw[i];
      return InkWell(onTap: () => _selectJigsaw(i), child: Container(decoration: BoxDecoration(color: selected == i ? Colors.amber : Colors.primaries[v % Colors.primaries.length].withOpacity(.8), borderRadius: BorderRadius.circular(12)), child: Center(child: Text('${v + 1}', style: const TextStyle(fontSize: 28, fontWeight: FontWeight.bold, color: Colors.white)))));
    })),
  ]);
  void _selectJigsaw(int i) {
    if (selected < 0) { setState(() => selected = i); return; }
    setState(() { final t = jigsaw[i]; jigsaw[i] = jigsaw[selected]; jigsaw[selected] = t; selected = -1; moves++; });
    _gain(10);
    if (jigsaw.toString() == List.generate(9, (i) => i).toString()) _nextLevel();
  }
  Widget _blockGame() => Column(children: [
    const Text('Toca una celda vacía para colocar una pieza. Completa una fila o columna.'),
    const SizedBox(height: 14),
    AspectRatio(aspectRatio: 1, child: GridView.builder(physics: const NeverScrollableScrollPhysics(), itemCount: 64, gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: 8, crossAxisSpacing: 3, mainAxisSpacing: 3), itemBuilder: (_, i) => InkWell(onTap: () => _placeBlock(i), child: Container(decoration: BoxDecoration(color: blocks[i] == 0 ? Theme.of(context).colorScheme.surfaceContainerHighest : Colors.orange, borderRadius: BorderRadius.circular(5)))))),
    const SizedBox(height: 8), const Text('Versión inicial: coloca bloques individuales; las líneas completas se eliminan.')
  ]);
  void _placeBlock(int i) {
    if (blocks[i] != 0) return;
    setState(() { blocks[i] = 1; moves++; });
    int cleared = 0;
    for (int r = 0; r < 8; r++) { if (List.generate(8, (c) => blocks[r*8+c]).every((v) => v == 1)) { for (int c=0;c<8;c++) { blocks[r*8+c]=0; } cleared++; } }
    for (int c = 0; c < 8; c++) { if (List.generate(8, (r) => blocks[r*8+c]).every((v) => v == 1)) { for (int r=0;r<8;r++) { blocks[r*8+c]=0; } cleared++; } }
    _gain(1 + cleared * 20);
    if (cleared > 0 && score > level * 100) _nextLevel();
  }
  Widget _colorGame() => Column(children: [
    const Text('Intercambia dos piezas vecinas para formar líneas de 3 o más colores iguales.'),
    const SizedBox(height: 14),
    AspectRatio(aspectRatio: 1, child: GridView.builder(physics: const NeverScrollableScrollPhysics(), itemCount: 49, gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: 7, crossAxisSpacing: 4, mainAxisSpacing: 4), itemBuilder: (_, i) {
      final palette = [Colors.red, Colors.blue, Colors.green, Colors.amber, Colors.purple];
      return InkWell(onTap: () => _selectColor(i), child: Container(decoration: BoxDecoration(color: palette[colors[i]], shape: BoxShape.circle, border: selected == i ? Border.all(color: Theme.of(context).colorScheme.onSurface, width: 3) : null)));
    })),
  ]);
  void _selectColor(int i) {
    if (selected < 0) { setState(() => selected = i); return; }
    final a = selected; final adjacent = (a ~/ 7 - i ~/ 7).abs() + (a % 7 - i % 7).abs() == 1;
    if (!adjacent) { setState(() => selected = i); return; }
    setState(() { final t=colors[a]; colors[a]=colors[i]; colors[i]=t; selected=-1; moves++; });
    final matched = <int>{};
    for (int p=0;p<49;p++) {
      final row=p~/7, col=p%7, color=colors[p];
      int left=col; while(left>0 && colors[row*7+left-1]==color) left--;
      int right=col; while(right<6 && colors[row*7+right+1]==color) right++;
      int up=row; while(up>0 && colors[(up-1)*7+col]==color) up--;
      int down=row; while(down<6 && colors[(down+1)*7+col]==color) down++;
      if (right-left+1>=3) for(int c=left;c<=right;c++) matched.add(row*7+c);
      if (down-up+1>=3) for(int r=up;r<=down;r++) matched.add(r*7+col);
    }
    if (matched.isEmpty) { setState(() { final t=colors[a]; colors[a]=colors[i]; colors[i]=t; }); return; }
    setState(() { for(final p in matched) { colors[p]=rng.nextInt(5); } });
    _gain(matched.length * 10);
    if (score >= level * 150) _nextLevel();
  }
}
