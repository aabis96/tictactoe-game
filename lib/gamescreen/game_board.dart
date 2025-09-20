import 'dart:async';
import 'package:flutter/material.dart';
import 'package:audioplayers/audioplayers.dart';

class GameScreen extends StatefulWidget {
  const GameScreen({Key? key}) : super(key: key);

  @override
  State<GameScreen> createState() => _GameScreenState();
}

class _GameScreenState extends State<GameScreen> with TickerProviderStateMixin {
  List<String> board = List.filled(9, '');
  String currentPlayer = 'X';
  bool gameOver = false;
  List<int> winningLine = [];

  int playerXScore = 0;
  int playerOScore = 0;
  int drawScore = 0;

  late AnimationController overlayController;
  final AudioPlayer _player = AudioPlayer();

  @override
  void initState() {
    super.initState();
    overlayController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    );
  }

  @override
  void dispose() {
    overlayController.dispose();
    _player.dispose();
    super.dispose();
  }

  void restart() {
    setState(() {
      board = List.filled(9, '');
      currentPlayer = 'X';
      gameOver = false;
      winningLine = [];
      overlayController.reset();
    });
  }

  Future<void> makeMove(int index) async {
    if (board[index] != '' || gameOver) return;

    setState(() {
      board[index] = currentPlayer;
    });

    final win = checkWinner();
    if (win.isNotEmpty) {
      winningLine = win;
      gameOver = true;
      overlayController.forward(from: 0);
      _player.play(AssetSource('audio/win.mp3'));

      if (currentPlayer == 'X') {
        playerXScore++;
      } else {
        playerOScore++;
      }

      Timer(const Duration(seconds: 2), () {
        if (mounted) restart();
      });
    } else if (!board.contains('')) {
      gameOver = true;
      overlayController.forward(from: 0);
      drawScore++;
      _player.play(AssetSource('audio/draw.mp3'));

      Timer(const Duration(seconds: 2), () {
        if (mounted) restart();
      });
    } else {
      setState(() {
        currentPlayer = currentPlayer == 'X' ? 'O' : 'X';
      });
    }
  }

  List<int> checkWinner() {
    const lines = [
      [0, 1, 2],
      [3, 4, 5],
      [6, 7, 8],
      [0, 3, 6],
      [1, 4, 7],
      [2, 5, 8],
      [0, 4, 8],
      [2, 4, 6],
    ];
    for (final line in lines) {
      final a = line[0], b = line[1], c = line[2];
      if (board[a] != '' && board[a] == board[b] && board[b] == board[c]) {
        return [a, b, c];
      }
    }
    return [];
  }

  Widget buildOverlay() {
    return IgnorePointer(
      ignoring: !gameOver,
      child: gameOver
          ? FadeTransition(
        opacity: overlayController,
        child: Container(
          color: Colors.black54,
          alignment: Alignment.center,
          child: ScaleTransition(
            scale: CurvedAnimation(
              parent: overlayController,
              curve: Curves.elasticOut,
            ),
            child: Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: Colors.black,
                borderRadius: BorderRadius.circular(16),
                boxShadow: const [
                  BoxShadow(
                    color: Colors.white,
                    blurRadius: 12,
                    offset: Offset(0, 6),
                  ),
                ],
              ),
              child: Text(
                winningLine.isNotEmpty
                    ? '🎉 Player ${board[winningLine[0]]} Wins!'
                    : '🤝 It\'s a Draw!',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                  color: Colors.orange.shade800,
                ),
              ),
            ),
          ),
        ),
      )
          : const SizedBox.shrink(),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        children: [
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(18),
              child: Column(
                children: [
                  const SizedBox(height: 12),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 10,
                        ),
                        decoration: BoxDecoration(
                          gradient: const LinearGradient(
                            colors: [Colors.amber, Colors.deepOrange],
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                          ),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(
                          'Turn: $currentPlayer',
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: Colors.black,
                          ),
                        ),
                      ),
                      GestureDetector(
                        onTap: restart,
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 12,
                          ),
                          decoration: BoxDecoration(
                            gradient: const LinearGradient(
                              colors: [Colors.amber, Colors.deepOrange],
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                            ),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: const Text(
                            "Restart",
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                              color: Colors.black,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 18),
                  Expanded(
                    child: Center(
                      child: AspectRatio(
                        aspectRatio: 1,
                        child: GestureDetector(
                          onTapUp: (details) {
                            final box = context.findRenderObject() as RenderBox;
                            final size = box.size;
                            final local = details.localPosition;

                            int row = (local.dy ~/ (size.width / 3));
                            int col = (local.dx ~/ (size.width / 3));
                            int index = row * 3 + col;

                            makeMove(index);
                          },
                          child: CustomPaint(
                            painter: BoardPainter(board, winningLine),
                            size: Size.infinite,
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 24),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 20,
                      vertical: 12,
                    ),
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [Colors.amber, Colors.deepOrange],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceAround,
                      children: [
                        Text(
                          'Player X: $playerXScore',
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: Colors.black,
                          ),
                        ),
                        Text(
                          'Player O: $playerOScore',
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: Colors.black,
                          ),
                        ),
                        Text(
                          'Draw: $drawScore',
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: Colors.black,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),
                ],
              ),
            ),
          ),
          buildOverlay(),
        ],
      ),
    );
  }
}

class BoardPainter extends CustomPainter {
  final List<String> board;
  final List<int> winningLine;

  BoardPainter(this.board, this.winningLine);

  @override
  void paint(Canvas canvas, Size size) {
    final cellSize = size.width / 3;

    final gradient = LinearGradient(
      colors: [Colors.amber, Colors.deepOrange],
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
    ).createShader(Rect.fromLTWH(0, 0, size.width, size.height));

    final paint = Paint()
      ..shader = gradient
      ..strokeWidth = 6
      ..style = PaintingStyle.stroke;

    for (int i = 1; i < 3; i++) {
      canvas.drawLine(
        Offset(cellSize * i, 0),
        Offset(cellSize * i, size.height),
        paint,
      );
      canvas.drawLine(
        Offset(0, cellSize * i),
        Offset(size.width, cellSize * i),
        paint,
      );
    }

    final textPainter = TextPainter(
      textAlign: TextAlign.center,
      textDirection: TextDirection.ltr,
    );

    for (int i = 0; i < 9; i++) {
      if (board[i].isNotEmpty) {
        final row = i ~/ 3;
        final col = i % 3;
        final center = Offset(
          col * cellSize + cellSize / 2,
          row * cellSize + cellSize / 2,
        );

        bool isWinningCell = winningLine.contains(i);

        textPainter.text = TextSpan(
          text: board[i],
          style: TextStyle(
            fontSize: cellSize * 0.6,
            fontWeight: FontWeight.bold,
            foreground: Paint()..shader = gradient,
            shadows:
            isWinningCell ? [const Shadow(color: Colors.amberAccent, blurRadius: 12)] : null,
          ),
        );
        textPainter.layout();
        textPainter.paint(
          canvas,
          center - Offset(textPainter.width / 2, textPainter.height / 2),
        );
      }
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}
