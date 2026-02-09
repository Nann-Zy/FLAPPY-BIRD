import 'dart:math';
import 'dart:ui' as ui;

import 'package:flame/events.dart';
import 'package:flame/game.dart';
import 'package:flame_audio/flame_audio.dart';
import 'package:flutter/material.dart';

class FlappyGame extends FlameGame with TapCallbacks {
  // ================= BIRD =================
  double birdY = 300;
  double velocity = 0;
  final double gravity = 900;
  final double jumpForce = -300;

  // ================= PIPE =================
  double pipeX = 400;
  double pipeGap = 180;
  double pipeHeight = 200;

  int score = 0;
  bool gameOver = false;
  bool soundPlayed = false;

  late ui.Image birdImage;
  late ui.Image pipeImage;
  late ui.Image bgImage;

  @override
  Future<void> onLoad() async {
    await super.onLoad();

    birdImage = await images.load('bird.png');
    pipeImage = await images.load('pipes.png');
    bgImage = await images.load('background.png');

    // preload sounds
    await FlameAudio.audioCache.loadAll([
      'sound_dead.mp3',
      'jump.mp3',
      'money-soundfx.mp3',
    ]);
  }

  @override
  void update(double dt) {
    super.update(dt);

    if (gameOver) return;

    // physics
    velocity += gravity * dt;
    birdY += velocity * dt;

    // pipe movement
    pipeX -= 200 * dt;
    if (pipeX < -80) {
      pipeX = size.x;
      pipeHeight = Random().nextDouble() * 300 + 50;
      score++;

      // 🔊 SCORE SOUND
      FlameAudio.play('money-sound.mp3', volume: 0.7);
    }

    // hit ground / ceiling
    if (birdY < 0 || birdY > size.y - 40) {
      _gameOver();
    }

    // hit pipe
    if (pipeX < 120 && pipeX + 80 > 80) {
      if (birdY < pipeHeight || birdY + 40 > pipeHeight + pipeGap) {
        _gameOver();
      }
    }
  }

  void _gameOver() {
    if (!soundPlayed) {
      FlameAudio.play('sound_dead.mp3', volume: 3.0);
      soundPlayed = true;
    }
    gameOver = true;
  }

  @override
  void onTapDown(TapDownEvent event) {
    if (gameOver) {
      resetGame();
    } else {
      velocity = jumpForce;

      // 🔊 JUMP SOUND
      FlameAudio.play('jump.mp3', volume: 0.6);
    }
  }

  void resetGame() {
    birdY = 300;
    velocity = 0;
    pipeX = size.x;
    score = 0;
    gameOver = false;
    soundPlayed = false;
  }

  @override
  void render(Canvas canvas) {
    super.render(canvas);

    // background
    canvas.drawImageRect(
      bgImage,
      Rect.fromLTWH(0, 0, bgImage.width.toDouble(), bgImage.height.toDouble()),
      Rect.fromLTWH(0, 0, size.x, size.y),
      Paint(),
    );

    // bird
    canvas.drawImageRect(
      birdImage,
      Rect.fromLTWH(
        0,
        0,
        birdImage.width.toDouble(),
        birdImage.height.toDouble(),
      ),
      Rect.fromLTWH(80, birdY, 40, 40),
      Paint(),
    );

    // top pipe (flipped)
    canvas.save();
    canvas.translate(pipeX + 40, pipeHeight);
    canvas.scale(1, -1);

    canvas.drawImageRect(
      pipeImage,
      Rect.fromLTWH(
        0,
        0,
        pipeImage.width.toDouble(),
        pipeImage.height.toDouble(),
      ),
      Rect.fromLTWH(-40, 0, 80, pipeHeight),
      Paint(),
    );
    canvas.restore();

    // bottom pipe
    canvas.drawImageRect(
      pipeImage,
      Rect.fromLTWH(
        0,
        0,
        pipeImage.width.toDouble(),
        pipeImage.height.toDouble(),
      ),
      Rect.fromLTWH(
        pipeX,
        pipeHeight + pipeGap,
        80,
        size.y - (pipeHeight + pipeGap),
      ),
      Paint(),
    );

    _drawText(canvas, 'Score: $score', 20, 20);

    if (gameOver) {
      _drawText(canvas, 'Game Over', size.x / 2 - 80, size.y / 2);
      _drawText(canvas, 'Tap to Restart', size.x / 2 - 110, size.y / 2 + 40);
    }
  }

  void _drawText(Canvas canvas, String text, double x, double y) {
    final tp = TextPainter(
      text: TextSpan(
        text: text,
        style: const TextStyle(
          color: Colors.white,
          fontSize: 28,
          fontWeight: FontWeight.bold,
        ),
      ),
      textDirection: TextDirection.ltr,
    );
    tp.layout();
    tp.paint(canvas, Offset(x, y));
  }
}
