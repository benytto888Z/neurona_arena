/*import 'package:flutter/material.dart';
import 'package:web_socket_channel/io.dart';

class TestWebSocketScreen extends StatefulWidget {
  @override
  State<TestWebSocketScreen> createState() => _TestWebSocketScreenState();
}

class _TestWebSocketScreenState extends State<TestWebSocketScreen> {
  late final channel;
  @override
  void initState() {
    // TODO: implement initState
    super.initState();
    try {
      channel = IOWebSocketChannel.connect(
        Uri.parse('ws://192.168.4.1:81'),
      );
      channel.stream.listen((message) {
        print('Message reçu : $message');
      });

      print('Connecté !');
    } catch (e) {
      print('Erreur : $e');
    }
  }


  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Test WebSocket')),
      body: Center(
        child: ElevatedButton(
          onPressed: () async {
            channel.sink.add('{"type":"hello"}');
          },
          child: Text('Send message'),
        ),
      ),
    );
  }
}*/


/*
import 'package:flutter/material.dart';

class TestWebSocketScreen extends StatelessWidget {
  const TestWebSocketScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: const BoxDecoration(
          // Texture cuir profond
          gradient: RadialGradient(
            center: Alignment.center,
            radius: 1.2,
            colors: [Color(0xFF4E342E), Color(0xFF21100D)],
          ),
        ),
        child: Stack(
          children: [
            // Décoration engrenage en arrière-plan
            Positioned(
              bottom: 40,
              right: 40,
              child: Icon(Icons.settings, size: 150, color: Colors.black26),
            ),
            Positioned(
              bottom: 80,
              left: 40,
              child: Icon(Icons.settings, size: 100, color: Colors.black26),
            ),
            Positioned(
              bottom: 220,
              left: 250,
              child: Icon(Icons.settings, size: 80, color: Colors.black26),
            ),
            Positioned(
              bottom: 200,
              right: 250,
              child: Icon(Icons.settings, size: 180, color: Colors.black26),
            ),

            SafeArea(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 7.0),
                child: Column(
                  children: [
                  //  _buildTopBanner(),
                    const SizedBox(height: 10),

                    // Ligne Question : Timer + Question + Bonus
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        _buildStatusBadge("15s", const Color(0xFF424242)),
                        const SizedBox(width: 15),
                        Expanded(child: _buildQuestionBox("Quelle est la capitale de la France ?")),
                        const SizedBox(width: 15),
                        _buildStatusBonusBadge("+3", const Color(0xFFBF360C)),
                      ],
                    ),

                    const SizedBox(height: 30),

                    // Réponses occupant toute la largeur (suppression du vide à droite)
                    Expanded(
                      child: _buildAnswersGrid(),
                    ),

                    const SizedBox(height: 20),
                    _buildBottomScoreBoard(),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTopBanner() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 6),
      decoration: BoxDecoration(
        color: const Color(0xFFC5A059),
        borderRadius: BorderRadius.circular(2),
        border: Border.all(color: Colors.black, width: 2),
        boxShadow: [const BoxShadow(color: Colors.black87, offset: Offset(0, 3), blurRadius: 4)],
      ),
      child: const Text(
        "VISUAL LAYOUT: STEAMPUNK EDITION",
        style: TextStyle(fontWeight: FontWeight.bold, color: Colors.black, letterSpacing: 1.5),
      ),
    );
  }

  Widget _buildQuestionBox(String question) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 15),
      decoration: BoxDecoration(
        color: const Color(0xFF3E2723),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFC5A059), width: 2.5),
        boxShadow: [const BoxShadow(color: Colors.black54, blurRadius: 10)],
      ),
      child: Text(
        question,
        style: const TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.bold),
        textAlign: TextAlign.center,
      ),
    );
  }

  Widget _buildStatusBadge(String text, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(8),
        //border: Border.all(color: const Color(0xFFC5A059), width: 2),
        boxShadow: [const BoxShadow(color: Colors.black45, offset: Offset(0, 4))],
      ),
      child: Column(
        children: [
          Text(
              "⏱️",
              style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 20)
          ),
          SizedBox(height: 5.0,),
          Text(
              text,
              style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 20)
          ),
        ],
      ),
    );
  }
  Widget _buildStatusBonusBadge(String text, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(8),
        /*border: Border.all(color: const Color(0xFFC5A059), width: 2),*/
        boxShadow: [const BoxShadow(color: Colors.black45, offset: Offset(0, 4))],
      ),
      child: Column(
        children: [
          const Icon(
            Icons.bolt, // Un éclair pour simuler l'énergie de la valve
            color: Colors.greenAccent,
            size: 30,
            shadows: [
              Shadow(color: Colors.greenAccent, blurRadius: 10),
            ],
          ),
          Text(
              text,
              style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 25)
          ),
        ],
      ),
    );
  }

  Widget _buildAnswersGrid() {
    return Column(
      children: [
        Expanded(
          child: Row(
            children: [
              _buildAnswerButton("A", "Paris", true),
              const SizedBox(width: 20),
              _buildAnswerButton("B", "Lyon", false),
            ],
          ),
        ),
        const SizedBox(height: 20),
        Expanded(
          child: Row(
            children: [
              _buildAnswerButton("C", "Marseille", false),
              const SizedBox(width: 20),
              _buildAnswerButton("D", "Toulouse", false),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildAnswerButton(String letter, String text, bool isSelected) {
    return Expanded(
      child: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: isSelected
                /*? [const Color(0xFF1A237E), Colors.black]
                : [const Color(0xFF455A64), Colors.black],*/
                ? [const Color(0xFF1A237E), Colors.black]
                : [const Color(0xff35291c), Color(0xFF0B0302)],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
          borderRadius: BorderRadius.circular(10),
          //border: Border.all(color: const Color(0xFFC5A059), width: 2),
        ),
        child: Row(
          children: [
            Container(
              width: 60,
              alignment: Alignment.center,
              decoration: const BoxDecoration(
                  border: Border(right: BorderSide(color: Color(0xFFC5A059), width: 2))
              ),
              child: Text(letter, style: const TextStyle(color: Color(0xFFC5A059), fontSize: 28, fontWeight: FontWeight.bold)),
            ),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 10),
                child: Text(
                  text,
                  style: const TextStyle(color: Colors.white, fontSize: 20),
                  textAlign: TextAlign.center,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBottomScoreBoard() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 15,vertical: 8),
      decoration: BoxDecoration(
        color: const Color(0xFF2D1B18),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: Colors.black, width: 2),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.start,
        children: [
          _buildPlayerScore("Joueur 1", "150", Colors.amber),
          _buildPlayerScore("Joueur 2", "100", Colors.white70),
          _buildPlayerScore("Joueur 3", "025", Colors.white70),
          _buildPlayerScore("Joueur 4", "083", Colors.white70),
          const SizedBox(width: 12),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 6),
            decoration: BoxDecoration(
              color: Colors.red,
              borderRadius: BorderRadius.circular(8),
              /*border: Border.all(color: const Color(0xFFC5A059), width: 2),*/
              boxShadow: [const BoxShadow(color: Colors.black45, offset: Offset(0, 4))],
            ),
            child: Column(
              children: [
                Text("ROUND 1", style: const TextStyle(color: Colors.black87, fontSize: 16, fontWeight: FontWeight.bold)),
                //const SizedBox(height: 5),
                Text("LA SELECTION", style: const TextStyle(color: Colors.black87, fontSize: 16, fontWeight: FontWeight.bold)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPlayerScore(String name, String score, Color scoreColor) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(name.toUpperCase(), style: const TextStyle(color: Colors.white60, fontSize: 16, fontWeight: FontWeight.bold)),
        const SizedBox(width: 5),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 2),
          decoration: BoxDecoration(
            color: Colors.black,
            borderRadius: BorderRadius.circular(4),
            border: Border.all(color: const Color(0xFFC5A059), width: 1),
          ),
          child: Text(
              score,
              style: TextStyle(color: scoreColor, fontSize: 22, fontFamily: 'monospace', fontWeight: FontWeight.bold)
          ),
        ),
        const SizedBox(width: 11),
      ],
    );
  }
}
*/

/*
import 'package:flutter/material.dart';
import 'package:lottie/lottie.dart';

enum QuizTheme { steampunk, cyberpunk, royal }

class RoundScreen extends StatelessWidget {
  // Change cette variable pour basculer entre les thèmes

  final QuizTheme activeTheme = QuizTheme.royal;

  const RoundScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = _getThemeConfig(activeTheme);

    return Scaffold(
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: BoxDecoration(gradient: theme.bgGradient),
        child: Stack(
          children: [
            // --- FOND ANIME LOTTIE ---
            Positioned.fill(
              top: -200,
              child: Opacity(
                opacity: 0.3, // Ajuste pour ne pas gêner la lecture
                child: Lottie.asset(
                  theme.lottiePath,
                  fit: BoxFit.cover,
                ),
              ),
            ),

            // --- DECORATIONS FIXES (Optionnel pour Steampunk) ---
            if (activeTheme == QuizTheme.steampunk) ...[
              _buildGear(bottom: 40, right: 40, size: 150),
              _buildGear(bottom: 80, left: 40, size: 100),
            ],

            SafeArea(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 7.0),
                child: Column(
                  children: [
                    const SizedBox(height: 10),

                    // Ligne Question : Timer + Question + Bonus
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        _buildStatusBadge("15:00", theme.timerBg, Icons.timer),
                        const SizedBox(width: 15),
                        Expanded(child: _buildQuestionBox("Quelle est la capitale de la France ?", theme)),
                        const SizedBox(width: 15),
                        _buildStatusBonusBadge("+3", theme.bonusBg),
                      ],
                    ),

                    const SizedBox(height: 30),

                    Expanded(
                      child: _buildAnswersGrid(theme),
                    ),

                    const SizedBox(height: 20),
                    _buildBottomScoreBoard(theme),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // --- COMPOSANTS DU DESIGN ---

  Widget _buildGear({double? bottom, double? left, double? right, double size = 100}) {
    return Positioned(
      bottom: bottom, left: left, right: right,
      child: Icon(Icons.settings, size: size, color: Colors.black26),
    );
  }

  Widget _buildQuestionBox(String question, _ThemeConfig config) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
      height: 88,
      decoration: BoxDecoration(
        color: config.cardColor,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: config.accentColor, width: .2),
        // boxShadow: [BoxShadow(color: Colors.black87, blurRadius: 15)],
        boxShadow: [const BoxShadow(color: Colors.black87, offset: Offset(0, 4))],
      ),
      child: Text(
        question,
        style: const TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.bold),
        textAlign: TextAlign.center,
      ),
    );
  }

  Widget _buildStatusBadge(String text, Color color, IconData icon) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 3, vertical: 1),
      decoration: BoxDecoration(
        /*color: color,
        borderRadius: BorderRadius.circular(8),
        boxShadow: [const BoxShadow(color: Colors.black45, offset: Offset(0, 4))],*/
      ),
      child: Column(
        children: [
          // Icon(icon, color: Colors.white, size: 24),
          Lottie.asset(
            'assets/lottie/hourglass1.json',
              width: 60,
              height: 50,
            fit: BoxFit.contain,
            repeat: true,
          ),
          const SizedBox(height: 5),
          Text(text, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 20)),
        ],
      ),
    );
  }

  Widget _buildStatusBonusBadge(String text, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 2, vertical: 1),
      decoration: BoxDecoration(
       /* color: color,
        borderRadius: BorderRadius.circular(8),
        boxShadow: [const BoxShadow(color: Colors.black45, offset: Offset(0, 4))],*/
      ),
      child: Column(
        children: [
          // const Icon(Icons.bolt, color: Colors.greenAccent, size: 30, shadows: [Shadow(color: Colors.greenAccent, blurRadius: 10)]),
          Lottie.asset(
            'assets/lottie/Lightbulb00.json',
            width: 55,
            height: 55,
            fit: BoxFit.cover,
            repeat: true,
          ),
          Text(text, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 20)),
        ],
      ),
    );
  }

  Widget _buildAnswersGrid(_ThemeConfig config) {
    return Column(
      children: [
        Expanded(
          child: Row(
            children: [
              _buildAnswerButton("A", "Paris", true, config),
              const SizedBox(width: 20),
              _buildAnswerButton("B", "Lyon", false, config),
            ],
          ),
        ),
        const SizedBox(height: 20),
        Expanded(
          child: Row(
            children: [
              _buildAnswerButton("C", "Marseille", false, config),
              const SizedBox(width: 20),
              _buildAnswerButton("D", "Toulouse", false, config),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildAnswerButton(String letter, String text, bool isSelected, _ThemeConfig config) {
    return Expanded(
      child: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: isSelected
                ? [config.selectedColor, Colors.black]
                : [config.cardColor, const Color(0xFF0B0302)],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Row(
          children: [
            Container(
              width: 60,
              alignment: Alignment.center,
              decoration: BoxDecoration(border: Border(right: BorderSide(color: config.accentColor, width: 1))),
              child: Text(letter, style: TextStyle(color: config.accentColor, fontSize: 28, fontWeight: FontWeight.bold)),
            ),
            Expanded(
              child: Text(text, style: const TextStyle(color: Colors.white, fontSize: 20), textAlign: TextAlign.center),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBottomScoreBoard(_ThemeConfig config) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 8),
      decoration: BoxDecoration(
        color: config.cardColor.withOpacity(0.9),
        borderRadius: BorderRadius.circular(10),
        //border: Border.all(color: Colors.black, width: 2),
        // boxShadow: [BoxShadow(color: Colors.black87, blurRadius: 25)]
        boxShadow: [const BoxShadow(color: Colors.black87, offset: Offset(0, 4))],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.start,
        children: [
          _buildPlayerScore("Joueur 1", "150", Colors.amber, config),
          _buildPlayerScore("Joueur 2", "100", Colors.white70, config),
          _buildPlayerScore("Joueur 3", "025", Colors.white70, config),
          _buildPlayerScore("Joueur 4", "083", Colors.white70, config),
          const Spacer(),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
            decoration: BoxDecoration(
              color: config.roundBadgeColor,
              borderRadius: BorderRadius.circular(8),
            ),
            child: const Column(
              children: [
                Text("ROUND 1", style: TextStyle(color: Colors.black, fontSize: 14, fontWeight: FontWeight.bold)),
                Text("LA SELECTION", style: TextStyle(color: Colors.black, fontSize: 12, fontWeight: FontWeight.bold)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPlayerScore(String name, String score, Color scoreColor, _ThemeConfig config) {
    return Row(
      children: [
        Text(name.toUpperCase(), style: const TextStyle(color: Colors.white60, fontSize: 14, fontWeight: FontWeight.bold)),
        const SizedBox(width: 5),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 2),
          decoration: BoxDecoration(
            color: Colors.black,
            borderRadius: BorderRadius.circular(4),
            border: Border.all(color: config.accentColor, width: 1),
          ),
          child: Text(score, style: TextStyle(color: scoreColor, fontSize: 20, fontFamily: 'monospace', fontWeight: FontWeight.bold)),
        ),
        const SizedBox(width: 15),
      ],
    );
  }

  // --- LOGIQUE DES THEMES ---

  _ThemeConfig _getThemeConfig(QuizTheme theme) {
    switch (theme) {
      case QuizTheme.cyberpunk:
        return _ThemeConfig(
          bgGradient: const RadialGradient(colors: [Color(0xFF001242), Color(0xFF000000)], radius: 1.2),
          accentColor: const Color(0xFF00F5FF),
          // cardColor: const Color(0xB01A1A2E),
          cardColor: const Color(0x1A1A2EB0),
          selectedColor: const Color(0xFFBD00FF),
          timerBg: const Color(0xFF16213E),
          bonusBg: const Color(0xFF533483),
          roundBadgeColor: const Color(0xFF00F5FF),
          lottiePath: 'assets/lottie/grid00.json',
        );
      case QuizTheme.royal:
        return _ThemeConfig(
          bgGradient: const RadialGradient(colors: [Color(0xFF1A472A), Color(0xFF0A2310)], radius: 1.2),
          accentColor: const Color(0xFF4FD22B),
          // cardColor: const Color(0xFF143322),
          cardColor: const Color(0xB01A1A2E),
          selectedColor: const Color(0xFF02948D),
          timerBg: const Color(0xB01A1A2E),
          bonusBg: const Color(0xFF2E4144),
          roundBadgeColor: const Color(0xFFED7F3A),
          // lottiePath: 'assets/lottie/particles00.json',
          lottiePath: 'assets/lottie/pulse00.json',
        );
      default: // Steampunk / Cuir
        return _ThemeConfig(
          bgGradient: const RadialGradient(colors: [Color(0xFF4E342E), Color(0xFF21100D)], radius: 1.2),
          accentColor: const Color(0xFFC5A059),
          // cardColor: const Color(0xFF3E2723),
          cardColor: const Color(0x8C3E2723),
          selectedColor: const Color(0xFF1A237E),
          timerBg: const Color(0xFF424242),
          bonusBg: const Color(0xFFBF360C),
          roundBadgeColor: Colors.red,
          lottiePath: 'assets/lottie/gears00.json',
        );
    }
  }
}

class _ThemeConfig {
  final RadialGradient bgGradient;
  final Color accentColor;
  final Color cardColor;
  final Color selectedColor;
  final Color timerBg;
  final Color bonusBg;
  final Color roundBadgeColor;
  final String lottiePath;

  _ThemeConfig({
    required this.bgGradient, required this.accentColor, required this.cardColor,
    required this.selectedColor, required this.timerBg, required this.bonusBg,
    required this.roundBadgeColor, required this.lottiePath,
  });
}*/




import 'package:flutter/material.dart';

class TestWebSocketScreen extends StatelessWidget {
  const TestWebSocketScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: const BoxDecoration(
          // Texture cuir profond
          gradient: RadialGradient(
            center: Alignment.center,
            radius: 1.2,
            colors: [Color(0xFF4E342E), Color(0xFF21100D)],
          ),
        ),
        child: Stack(
          children: [
            // Décoration engrenage en arrière-plan
            Positioned(
              bottom: -40,
              right: -40,
              child: Icon(Icons.settings, size: 250, color: Colors.black12),
            ),

            SafeArea(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 16.0),
                child: Column(
                  children: [
                    _buildTopBanner(),
                    const SizedBox(height: 30),

                    // Ligne Question : Timer + Question + Bonus
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        _buildStatusBadge("⏱️ 15s", const Color(0xFF424242)),
                        const SizedBox(width: 15),
                        Expanded(child: _buildQuestionBox("Quelle est la capitale de la France ?")),
                        const SizedBox(width: 15),
                        // Ajout de l'argument isBonus: true pour activer l'effet lumineux
                        _buildStatusBadge("BONUS +3", const Color(0xFFBF360C), isBonus: true),
                      ],
                    ),

                    const SizedBox(height: 30),

                    // Réponses occupant toute la largeur (suppression du vide à droite)
                    Expanded(
                      child: _buildAnswersGrid(),
                    ),

                    const SizedBox(height: 20),
                    _buildBottomScoreBoard(),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTopBanner() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 6),
      decoration: BoxDecoration(
        color: const Color(0xFFC5A059),
        borderRadius: BorderRadius.circular(2),
        border: Border.all(color: Colors.black, width: 2),
        boxShadow: [const BoxShadow(color: Colors.black87, offset: Offset(0, 3), blurRadius: 4)],
      ),
      child: const Text(
        "VISUAL LAYOUT: STEAMPUNK EDITION",
        style: TextStyle(fontWeight: FontWeight.bold, color: Colors.black, letterSpacing: 1.5),
      ),
    );
  }

  Widget _buildQuestionBox(String question) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 15),
      decoration: BoxDecoration(
        color: const Color(0xFF3E2723),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFC5A059), width: 2.5),
        boxShadow: [const BoxShadow(color: Colors.black54, blurRadius: 10)],
      ),
      child: Text(
        question,
        style: const TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.bold),
        textAlign: TextAlign.center,
      ),
    );
  }

  // Ajout du paramètre isBonus pour appliquer le halo de lumière de manière sélective
  Widget _buildStatusBadge(String text, Color color, {bool isBonus = false}) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: Colors.black38,
        borderRadius: BorderRadius.circular(8),
        //border: Border.all(color: const Color(0xFFC5A059), width: 2),
        boxShadow: [

            // Première couche : halo large et diffus (Blur effect arrière)
            BoxShadow(
              color: const Color(0xFFFF5722),
              blurRadius: 25,
              spreadRadius: 4,
            ),
            // Deuxième couche : lueur intense plus proche du bouton (Glow interne)
            BoxShadow(
              color: const Color(0xFFFFB74D).withValues(alpha: 0.4),
              blurRadius: 10,
              spreadRadius: 1,
            ),

        ],
      ),
      child: Row(
        children: [
          const Icon(
            Icons.bolt,
            color: Colors.greenAccent,
            size: 35,
            shadows: [
              Shadow(color: Colors.greenAccent, blurRadius: 35),
            ],
          ),
          Text(
            text,
            style: const TextStyle(
              color: Color(0xFF000000),
              fontWeight: FontWeight.bold,
              fontSize: 16,
              // Optionnel : ajout d'un léger effet de lueur sur le texte lui-même
              shadows: [
                Shadow(color: Colors.black87, offset: Offset(1, 1), blurRadius: 2),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAnswersGrid() {
    return Column(
      children: [
        Expanded(
          child: Row(
            children: [
              _buildAnswerButton("A", "Paris", true),
              const SizedBox(width: 20),
              _buildAnswerButton("B", "Lyon", false),
            ],
          ),
        ),
        const SizedBox(height: 20),
        Expanded(
          child: Row(
            children: [
              _buildAnswerButton("C", "Marseille", false),
              const SizedBox(width: 20),
              _buildAnswerButton("D", "Toulouse", false),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildAnswerButton(String letter, String text, bool isSelected) {
    return Expanded(
      child: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: isSelected
                ? [const Color(0xFF1A237E), Colors.black]
                : [const Color(0xFF455A64), Colors.black],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: const Color(0xFFC5A059), width: 2),
        ),
        child: Row(
          children: [
            Container(
              width: 60,
              alignment: Alignment.center,
              decoration: const BoxDecoration(
                  border: Border(right: BorderSide(color: Color(0xFFC5A059), width: 2))
              ),
              child: Text(letter, style: const TextStyle(color: Color(0xFFC5A059), fontSize: 28, fontWeight: FontWeight.bold)),
            ),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 10),
                child: Text(
                  text,
                  style: const TextStyle(color: Colors.white, fontSize: 20),
                  textAlign: TextAlign.center,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBottomScoreBoard() {
    return Container(
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: const Color(0xFF2D1B18),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: Colors.black, width: 2),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          _buildPlayerScore("Joueur 1", "150", Colors.amber),
          _buildPlayerScore("Joueur 2", "100", Colors.white70),
          _buildPlayerScore("Joueur 3", "23", Colors.white70),
          const Icon(
            Icons.bolt,
            color: Colors.greenAccent,
            size: 30,
            shadows: [
              Shadow(color: Colors.greenAccent, blurRadius: 10),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildPlayerScore(String name, String score, Color scoreColor) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(name, style: const TextStyle(color: Colors.white60, fontSize: 12, fontWeight: FontWeight.bold)),
        const SizedBox(height: 5),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 2),
          decoration: BoxDecoration(
            color: Colors.black,
            borderRadius: BorderRadius.circular(4),
            border: Border.all(color: const Color(0xFFC5A059), width: 1),
          ),
          child: Text(
              score,
              style: TextStyle(color: scoreColor, fontSize: 22, fontFamily: 'monospace', fontWeight: FontWeight.bold)
          ),
        ),
      ],
    );
  }
}

