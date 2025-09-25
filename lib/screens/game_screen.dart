import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../models/game_state.dart';
import '../models/player.dart';
import '../models/obstacle.dart';
import '../models/parallax_layer.dart';
import '../utils/game_assets.dart';

class GameScreen extends StatefulWidget {
  final String playerGender;

  const GameScreen({super.key, required this.playerGender});

  @override
  State<GameScreen> createState() => _GameScreenState();
}

class _GameScreenState extends State<GameScreen> {
  late GameState gameState;
  late Player player;
  final List<Obstacle> obstacles = [];
  Timer? gameTimer;
  Timer? obstacleTimer;
  double lastY = 0;
  final FocusNode _focusNode = FocusNode();

  // Parallax background layers
  final List<ParallaxLayer> parallaxLayers = [
    ParallaxLayer(imagePath: GameAssets.forestBackground, scrollSpeed: 1),
    ParallaxLayer(imagePath: GameAssets.forestMiddle3, scrollSpeed: 2),
    ParallaxLayer(imagePath: GameAssets.forestMiddle2, scrollSpeed: 3),
    ParallaxLayer(imagePath: GameAssets.forestMiddle, scrollSpeed: 4),
    ParallaxLayer(imagePath: GameAssets.forestFront, scrollSpeed: 5),
  ];

  // Player state for animations
  String _playerState = 'walking';

  @override
  void initState() {
    super.initState();
    gameState = GameState();
    player = Player(widget.playerGender);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      startGame();
    });
  }

  void startGame() {
    gameState.reset();
    obstacles.clear();

    gameTimer = Timer.periodic(const Duration(milliseconds: 16), (timer) {
      setState(() {
        updateGame();
      });
    });

    obstacleTimer = Timer.periodic(const Duration(milliseconds: 2000), (timer) {
      setState(() {
        spawnObstacle();
      });
    });
  }

  void updateGame() {
    // Update player position
    player.update();

    // Update obstacles
    for (var obstacle in obstacles) {
      obstacle.update();
    }

    // Remove obstacles that are off screen
    obstacles.removeWhere((obstacle) => obstacle.x < -100);

    // Check collisions
    for (var obstacle in obstacles) {
      if (player.checkCollision(obstacle)) {
        gameOver();
        return;
      }
    }

    // Update parallax backgrounds
    for (var layer in parallaxLayers) {
      layer.update(gameState.gameSpeed);
    }

    // Increase difficulty over time
    gameState.updateDifficulty();
  }

  void spawnObstacle() {
    final random = Random();
    final lane = random.nextInt(3) - 1; // -1, 0, or 1

    obstacles.add(
      Obstacle(x: MediaQuery.of(context).size.width, y: lane * 100.0),
    );
  }

  void gameOver() {
    gameTimer?.cancel();
    obstacleTimer?.cancel();
    setState(() => _playerState = 'death');
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        title: const Text('Game Over'),
        content: Text('Score: ${gameState.score}'),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.of(context).pop();
              startGame();
            },
            child: const Text('Play Again'),
          ),
          TextButton(
            onPressed: () {
              Navigator.of(context).pop();
              Navigator.of(context).pop();
            },
            child: const Text('Main Menu'),
          ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    gameTimer?.cancel();
    obstacleTimer?.cancel();
    _focusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: RawKeyboardListener(
        focusNode: _focusNode,
        autofocus: true,
        onKey: (RawKeyEvent event) {
          if (event is RawKeyDownEvent) {
            setState(() {
              if (event.logicalKey == LogicalKeyboardKey.arrowLeft ||
                  event.logicalKey == LogicalKeyboardKey.keyA) {
                player.move(-10);
              } else if (event.logicalKey == LogicalKeyboardKey.arrowRight ||
                  event.logicalKey == LogicalKeyboardKey.keyD) {
                player.move(10);
              } else if (event.logicalKey == LogicalKeyboardKey.arrowUp ||
                  event.logicalKey == LogicalKeyboardKey.keyW) {
                player.changeLane(-1);
                setState(() => _playerState = 'jumping');
                Future.delayed(const Duration(milliseconds: 500), () {
                  if (mounted) setState(() => _playerState = 'walking');
                });
              } else if (event.logicalKey == LogicalKeyboardKey.arrowDown ||
                  event.logicalKey == LogicalKeyboardKey.keyS) {
                player.changeLane(1);
                setState(() => _playerState = 'jumping');
                Future.delayed(const Duration(milliseconds: 500), () {
                  if (mounted) setState(() => _playerState = 'walking');
                });
              }
            });
          }
        },
        child: GestureDetector(
          onPanUpdate: (details) {
            setState(() {
              // Handle horizontal movement
              player.move(details.delta.dx);

              // Handle vertical movement for lane changes
              if (details.delta.dy.abs() > 20) {
                if (details.delta.dy > 0 && lastY < details.delta.dy) {
                  player.changeLane(1);
                } else if (details.delta.dy < 0 && lastY > details.delta.dy) {
                  player.changeLane(-1);
                }
              }
              lastY = details.delta.dy;
            });
          },
          child: Container(
            width: MediaQuery.of(context).size.width,
            height: MediaQuery.of(context).size.height,
            decoration: BoxDecoration(
              color: Colors.lightBlue[200], // Sky background
            ),
            child: Stack(
              children: [
                // Parallax background layers
                ...parallaxLayers.map(
                  (layer) => Positioned(
                    left: layer.x,
                    child: Image.asset(
                      layer.imagePath,
                      width: 1280,
                      fit: BoxFit.cover,
                      height: MediaQuery.of(context).size.height,
                    ),
                  ),
                ),

                // Score display
                Positioned(
                  top: 50,
                  right: 20,
                  child: Text(
                    'Score: ${gameState.score}',
                    style: const TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                      shadows: [
                        Shadow(
                          blurRadius: 4,
                          color: Colors.black,
                          offset: Offset(2, 2),
                        ),
                      ],
                    ),
                  ),
                ),

                // Level display
                Positioned(
                  top: 50,
                  left: 20,
                  child: Text(
                    'Level: ${gameState.level}',
                    style: const TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                      shadows: [
                        Shadow(
                          blurRadius: 4,
                          color: Colors.black,
                          offset: Offset(2, 2),
                        ),
                      ],
                    ),
                  ),
                ),

                // Controls instructions
                Positioned(
                  top: 100,
                  left: 20,
                  child: Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: Colors.black.withOpacity(0.7),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: const Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Controls:',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                        Text(
                          'Arrow Keys or WASD to move\n'
                          'Touch/Drag to control',
                          style: TextStyle(fontSize: 14, color: Colors.white),
                        ),
                      ],
                    ),
                  ),
                ),

                // Player
                Positioned(
                  left: player.x,
                  top: player.y + 300, // Center vertically
                  child: Transform.rotate(
                    angle: player.rotation,
                    child: widget.playerGender == 'male'
                        ? Image.asset(
                            _playerState == 'walking'
                                ? GameAssets.boyWalking
                                : _playerState == 'jumping'
                                    ? GameAssets.boyJumping
                                    : GameAssets.boyDeath,
                            width: 60,
                            height: 100,
                          )
                        : Image.asset(
                            GameAssets.girlScooter,
                            width: 60,
                            height: 100,
                          ),
                  ),
                ),

                // Obstacles
                ...obstacles
                    .map(
                      (obstacle) => Positioned(
                        left: obstacle.x,
                        top: obstacle.y + 300, // Center vertically
                        child: Image.asset(
                          GameAssets.aligator,
                          width: 80,
                          height: 60,
                        ),
                      ),
                    )
                    .toList(),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
