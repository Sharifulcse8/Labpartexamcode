import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'fourlab.dart';

class Thirdlab extends StatefulWidget {
  final String initialCategoryId;
  final String initialCategoryName;

  const Thirdlab({
    super.key,
    required this.initialCategoryId,
    required this.initialCategoryName,
  });

  @override
  State<Thirdlab> createState() => _ThirdlabState();
}

class _ThirdlabState extends State<Thirdlab> {
  final TextEditingController _questionCountController = TextEditingController(
    text: "10",
  );

  late String? selectedCategory; // ⚠ Make nullable
  late String selectedCategoryName;
  String selectedDifficulty = "easy";
  String selectedType = "multiple";

  final List<Map<String, String>> categories = [
    {"name": "General Knowledge", "id": "9"},
    {"name": "Books", "id": "10"},
    {"name": "Film", "id": "11"},
    {"name": "Music", "id": "12"},
    {"name": "Computers", "id": "18"},
    {"name": "Mathematics", "id": "19"},
    {"name": "Musicals & Theatres", "id": "13"},
    {"name": "Television", "id": "14"},
    {"name": "Video Games", "id": "15"},
    {"name": "Board Games", "id": "16"},
    {"name": "Science & Nature", "id": "17"},
    {"name": "Cartoon & Animations", "id": "32"},
    {"name": "Mythology", "id": "20"},
    {"name": "Sports", "id": "21"},
    {"name": "Geography", "id": "22"},
    {"name": "History", "id": "23"},
    {"name": "Politics", "id": "24"},
    {"name": "Art", "id": "25"},
    {"name": "Celebrities", "id": "26"},
    {"name": "Animals", "id": "27"},
    {"name": "Vehicles", "id": "28"},
    {"name": "Comics", "id": "29"},
    {"name": "Gadgets", "id": "30"},
    {"name": "Japanese Anime & Manga", "id": "31"},
  ];

  @override
  void initState() {
    super.initState();
    // ⚡ Fix for Dropdown error:
    selectedCategory =
        categories.any((c) => c['id'] == widget.initialCategoryId)
        ? widget.initialCategoryId
        : categories.first['id'];
    selectedCategoryName = categories.firstWhere(
      (c) => c['id'] == selectedCategory,
    )['name']!;
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Scaffold(
        appBar: AppBar(
          leading: BackButton(color: Colors.white),
          backgroundColor: Colors.blueAccent,
          elevation: 0,
        ),
        body: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Image.asset('assets/images/hand.png', width: 180, height: 180),
              const SizedBox(height: 20),
              const Text(
                "Quizzical",
                style: TextStyle(fontSize: 30, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 10),
              Text(
                "Configuration\n$selectedCategoryName",
                style: const TextStyle(fontSize: 16, color: Colors.grey),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 25),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    "Number of Questions",
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
                  ),
                  const SizedBox(height: 10),

                  // 🔹 Slider progress bar
                  SliderTheme(
                    data: SliderTheme.of(context).copyWith(
                      activeTrackColor: Colors.blueAccent,
                      inactiveTrackColor: Colors.blueAccent.withOpacity(0.3),
                      thumbColor: Colors.blueAccent,
                      overlayColor: Colors.blueAccent.withOpacity(0.1),
                      trackHeight: 6,
                      thumbShape: const RoundSliderThumbShape(
                        enabledThumbRadius: 10,
                      ),
                    ),
                    child: Slider(
                      value:
                          double.tryParse(_questionCountController.text) ?? 10,
                      min: 1,
                      max: 50,
                      divisions: 45,
                      label: "${_questionCountController.text} Questions",
                      onChanged: (value) {
                        setState(() {
                          _questionCountController.text = value
                              .toInt()
                              .toString();
                        });
                      },
                    ),
                  ),

                  Center(
                    child: Text(
                      "Selected: ${_questionCountController.text} Questions",
                      style: const TextStyle(color: Colors.grey),
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 20),
              // ⚡ Fixed DropdownButtonFormField
              DropdownButtonFormField<String>(
                value: selectedCategory,
                decoration: InputDecoration(
                  labelText: "Category",
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                items: categories
                    .map(
                      (cat) => DropdownMenuItem<String>(
                        value: cat['id'],
                        child: Text(cat['name']!),
                      ),
                    )
                    .toList(),
                onChanged: (value) {
                  setState(() {
                    selectedCategory = value;
                    selectedCategoryName = categories.firstWhere(
                      (c) => c['id'] == value,
                    )['name']!;
                  });
                },
              ),
              const SizedBox(height: 20),
              DropdownButtonFormField<String>(
                value: selectedDifficulty,
                decoration: InputDecoration(
                  labelText: "Difficulty",
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                items: const [
                  DropdownMenuItem(value: "easy", child: Text("Easy")),
                  DropdownMenuItem(value: "medium", child: Text("Medium")),
                  DropdownMenuItem(value: "hard", child: Text("Hard")),
                ],
                onChanged: (value) {
                  setState(() {
                    selectedDifficulty = value!;
                  });
                },
              ),
              const SizedBox(height: 20),
              DropdownButtonFormField<String>(
                value: selectedType,
                decoration: InputDecoration(
                  labelText: "Question Type",
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                items: const [
                  DropdownMenuItem(
                    value: "multiple",
                    child: Text("Multiple Choice"),
                  ),
                  DropdownMenuItem(
                    value: "boolean",
                    child: Text("True / False"),
                  ),
                ],
                onChanged: (value) {
                  setState(() {
                    selectedType = value!;
                  });
                },
              ),
              const SizedBox(height: 30),
              ElevatedButton(
                onPressed: _startQuiz,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.blueAccent,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 60,
                    vertical: 15,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: const Text(
                  "START QUIZ",
                  style: TextStyle(fontSize: 18, color: Colors.white),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _startQuiz() async {
    final amount = int.tryParse(_questionCountController.text.trim()) ?? 10;

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => const Center(child: CircularProgressIndicator()),
    );

    try {
      final questions = await fetchQuestions(
        amount: amount,
        category: selectedCategory!,
        difficulty: selectedDifficulty,
        type: selectedType,
      );

      if (!mounted) return;
      Navigator.pop(context);

      if (questions.isNotEmpty) {
        Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => QuizPage(questions: questions)),
        );
      } else {
        _showError("No questions found. Try different settings.");
      }
    } catch (e) {
      if (!mounted) return;
      Navigator.pop(context);
      _showError("Failed to load questions. Error: $e");
    }
  }

  Future<List<Question>> fetchQuestions({
    required int amount,
    required String category,
    required String difficulty,
    required String type,
  }) async {
    final url = Uri.parse(
      'https://opentdb.com/api.php?amount=$amount&category=$category&difficulty=$difficulty&type=$type',
    );

    final response = await http.get(url);

    if (response.statusCode == 200) {
      final data = json.decode(response.body);

      if (data == null ||
          data['results'] == null ||
          data['results'] is! List ||
          (data['results'] as List).isEmpty) {
        return [];
      }

      final List results = data['results'];
      return results.map((q) => Question.fromJson(q)).toList();
    } else {
      throw Exception("Failed to load data from API");
    }
  }

  void _showError(String msg) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text("Error"),
        content: Text(msg),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("OK"),
          ),
        ],
      ),
    );
  }
}

class Question {
  final String question;
  final String correctAnswer;
  final List<String> incorrectAnswers;

  Question({
    required this.question,
    required this.correctAnswer,
    required this.incorrectAnswers,
  });

  factory Question.fromJson(Map<String, dynamic> json) {
    return Question(
      question: json['question'] ?? '',
      correctAnswer: json['correct_answer'] ?? '',
      incorrectAnswers: (json['incorrect_answers'] as List<dynamic>? ?? [])
          .map((e) => e.toString())
          .toList(),
    );
  }

  List<String> get allAnswers {
    final all = List<String>.from(incorrectAnswers);
    all.add(correctAnswer);
    all.shuffle();
    return all;
  }
}
