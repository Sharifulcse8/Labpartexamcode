import 'package:flutter/material.dart';
import 'package:html_unescape/html_unescape.dart';
import 'package:lottie/lottie.dart';
import 'thirdlab.dart';

class QuizPage extends StatefulWidget {
  final List<Question> questions;
  const QuizPage({super.key, required this.questions});

  @override
  State<QuizPage> createState() => _QuizPageState();
}

class _QuizPageState extends State<QuizPage>
    with SingleTickerProviderStateMixin {
  int currentIndex = 0;
  String? selectedAnswer;
  final unescape = HtmlUnescape();
  late AnimationController _controller;
  late Animation<double> _animation;
  late List<bool?> answeredCorrectly;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    );
    _animation = CurvedAnimation(parent: _controller, curve: Curves.easeOut);
    _controller.forward();

    answeredCorrectly = List<bool?>.filled(widget.questions.length, null);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  int getScore() => answeredCorrectly.where((e) => e == true).length;

  @override
  Widget build(BuildContext context) {
    final question = widget.questions[currentIndex];
    final decodedQuestion = unescape.convert(question.question);
    final decodedAnswers = question.allAnswers
        .map((a) => unescape.convert(a))
        .toList();

    return SafeArea(
      child: Scaffold(
        backgroundColor: Colors.grey[100],
        appBar: AppBar(
          title: Text(
            "Question ${currentIndex + 1} / ${widget.questions.length}",
            style: const TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.bold,
              fontSize: 18,
            ),
          ),
          centerTitle: true,
          // backgroundColor: Colors.blueAccent,
          // elevation: 4,
          // leading: IconButton(
          //   icon: const Icon(Icons.arrow_back, color: Colors.white),
          //   onPressed: () {
          //     if (currentIndex > 0) {
          //       setState(() {
          //         currentIndex--;
          //         selectedAnswer = null;
          //       });
          //     } else {
          //       Navigator.pop(context);
          //     }
          //   },
          // ),
        ),
        body: Padding(
          padding: const EdgeInsets.all(20.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // 🔹 Progress Bar
              LinearProgressIndicator(
                value: (currentIndex + 1) / widget.questions.length,
                backgroundColor: Colors.grey[300],
                valueColor: const AlwaysStoppedAnimation<Color>(
                  Colors.blueAccent,
                ),
                minHeight: 6,
              ),
              const SizedBox(height: 20),

              // 🔹 Question Card
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.grey.withOpacity(0.3),
                      blurRadius: 10,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: Text(
                  decodedQuestion,
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: Colors.black87,
                    height: 1.4,
                  ),
                ),
              ),
              const SizedBox(height: 25),

              // 🔹 Answer Options
              Expanded(
                child: ListView.builder(
                  itemCount: decodedAnswers.length,
                  itemBuilder: (context, index) {
                    final answer = decodedAnswers[index];
                    final isSelected = answer == selectedAnswer;
                    final answerLetter = String.fromCharCode(65 + index);

                    return Container(
                      margin: const EdgeInsets.symmetric(vertical: 6),
                      child: ElevatedButton(
                        onPressed: () {
                          setState(() {
                            selectedAnswer = answer;
                          });
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: isSelected
                              ? Colors.blueAccent
                              : Colors.white,
                          foregroundColor: isSelected
                              ? Colors.white
                              : Colors.black87,
                          padding: const EdgeInsets.all(16),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                            side: BorderSide(
                              color: isSelected
                                  ? Colors.blueAccent
                                  : Colors.grey.shade300,
                            ),
                          ),
                        ),
                        child: Row(
                          children: [
                            CircleAvatar(
                              radius: 16,
                              backgroundColor: isSelected
                                  ? Colors.white
                                  : Colors.blueAccent.withOpacity(0.1),
                              child: Text(
                                answerLetter,
                                style: TextStyle(
                                  fontWeight: FontWeight.bold,
                                  color: Colors.blueAccent,
                                ),
                              ),
                            ),
                            const SizedBox(width: 16),
                            Expanded(
                              child: Text(
                                answer,
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: isSelected
                                      ? FontWeight.w600
                                      : FontWeight.w500,
                                ),
                              ),
                            ),
                            if (isSelected)
                              const Icon(
                                Icons.check_circle,
                                color: Colors.white,
                                size: 20,
                              ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),
              const SizedBox(height: 20),

              // 🔹 NEXT / FINISH BUTTON
              Container(
                margin: EdgeInsets.only(left: 400, right: 400),
                child: SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: selectedAnswer == null ? null : _nextQuestion,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: selectedAnswer == null
                          ? Colors.grey[400]
                          : Colors.green,
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          currentIndex == widget.questions.length - 1
                              ? "FINISH QUIZ"
                              : "NEXT QUESTION",
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Icon(
                          currentIndex == widget.questions.length - 1
                              ? Icons.flag
                              : Icons.arrow_forward_ios,
                          color: Colors.white,
                          size: 18,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _nextQuestion() {
    final question = widget.questions[currentIndex];
    answeredCorrectly[currentIndex] = selectedAnswer == question.correctAnswer;

    if (currentIndex < widget.questions.length - 1) {
      setState(() {
        currentIndex++;
        selectedAnswer = null;
      });
    } else {
      _showResultPage();
    }
  }

  void _showResultPage() {
    final total = widget.questions.length;
    final percentage = getScore() * 100 ~/ total;
    final isGood = percentage >= 40;

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => ResultPage(
          imagePath: isGood
              ? 'assets/images/hurray.png'
              : 'assets/images/hand.png',
          title: isGood ? "Congratulations!" : "Keep Trying!",
          subtitle: isGood
              ? "Great foundation. Try a different category!"
              : "Don't give up. Practice makes perfect!\nTry again to improve your score.",
          percentage: percentage,
          totalQuestions: total,
          correctAnswers: getScore(),
          primaryColor: isGood ? Colors.green : Colors.red,
          onPlayAgain: _playAgain,
          isGood: isGood,
        ),
      ),
    );
  }

  void _playAgain() {
    Navigator.pop(context);
    setState(() {
      currentIndex = 0;
      selectedAnswer = null;
      answeredCorrectly = List<bool?>.filled(widget.questions.length, null);
    });
  }
}

// ===================== RESULT PAGE =====================

class ResultPage extends StatefulWidget {
  final String imagePath;
  final String title;
  final String subtitle;
  final int percentage;
  final int totalQuestions;
  final int correctAnswers;
  final Color primaryColor;
  final VoidCallback onPlayAgain;
  final bool isGood;

  const ResultPage({
    super.key,
    required this.imagePath,
    required this.title,
    required this.subtitle,
    required this.percentage,
    required this.totalQuestions,
    required this.correctAnswers,
    required this.primaryColor,
    required this.onPlayAgain,
    required this.isGood,
  });

  @override
  State<ResultPage> createState() => _ResultPageState();
}

class _ResultPageState extends State<ResultPage>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _scaleAnim;

  @override
  void initState() {
    super.initState();

    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    );

    _scaleAnim = Tween<double>(
      begin: 0.8,
      end: 1.2,
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeInOut));

    _controller.addStatusListener((status) {
      if (status == AnimationStatus.completed) {
        _controller.reverse();
      } else if (status == AnimationStatus.dismissed) {
        _controller.forward();
      }
    });

    if (widget.isGood) {
      _controller.forward(); // Start animation only if passed
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[50],
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        title: const Text(
          "Quiz Result",
          style: TextStyle(color: Colors.black87, fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
        leading: const SizedBox(),
      ),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            children: [
              //Manual “animation”
              SizedBox(
                height: 160,
                width: 160,
                child: widget.isGood
                    ? AnimatedBuilder(
                        animation: _scaleAnim,
                        builder: (context, child) {
                          return Transform.scale(
                            scale: _scaleAnim.value,
                            child: Image.asset(widget.imagePath),
                          );
                        },
                      )
                    : Image.asset(widget.imagePath),
              ),
              const SizedBox(height: 20),

              // Title
              Text(
                widget.title,
                style: TextStyle(
                  fontSize: 26,
                  fontWeight: FontWeight.bold,
                  color: widget.primaryColor,
                ),
              ),
              const SizedBox(height: 12),

              // Percentage
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 30,
                  vertical: 8,
                ),
                decoration: BoxDecoration(
                  color: widget.primaryColor,
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: [
                    BoxShadow(
                      color: widget.primaryColor.withOpacity(0.4),
                      blurRadius: 10,
                      offset: const Offset(0, 5),
                    ),
                  ],
                ),
                child: Text(
                  "${widget.percentage}%",
                  style: const TextStyle(
                    fontSize: 36,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
              ),

              const SizedBox(height: 20),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  _scoreCircle("Correct", widget.correctAnswers, Colors.green),
                  _scoreCircle(
                    "Total",
                    widget.totalQuestions,
                    Colors.blueAccent,
                  ),
                ],
              ),
              const SizedBox(height: 25),

              Text(
                widget.subtitle,
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 16, color: Colors.black87),
              ),
              const SizedBox(height: 30),

              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  OutlinedButton(
                    onPressed: () => Navigator.pop(context),
                    style: OutlinedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 30,
                        vertical: 16,
                      ),
                      side: BorderSide(color: widget.primaryColor),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: Text(
                      "Back",
                      style: TextStyle(
                        fontSize: 16,
                        color: widget.primaryColor,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  const SizedBox(width: 16),
                  ElevatedButton(
                    onPressed: widget.onPlayAgain,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: widget.primaryColor,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 30,
                        vertical: 16,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: const Text(
                      "Play Again",
                      style: TextStyle(
                        fontSize: 16,
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _scoreCircle(String label, int value, Color color) {
    return Column(
      children: [
        CircleAvatar(
          radius: 25,
          backgroundColor: color.withOpacity(0.2),
          child: Text(
            "$value",
            style: TextStyle(
              color: color,
              fontWeight: FontWeight.bold,
              fontSize: 18,
            ),
          ),
        ),
        const SizedBox(height: 8),
        Text(
          label,
          style: const TextStyle(fontSize: 14, color: Colors.black87),
        ),
      ],
    );
  }
}