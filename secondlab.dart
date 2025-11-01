import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:projects/thirdlab.dart';

class Secondlab extends StatefulWidget {
  final String username;
  const Secondlab({super.key, required this.username});

  @override
  State<Secondlab> createState() => _SecondlabState();
}

class _SecondlabState extends State<Secondlab> {
  List categories = [];

  Map<String, String> categoryImages = {
    "General Knowledge": "assets/images/general.png",
    "Entertainment: Books": "assets/images/books.png",
    "Entertainment: Film": "assets/images/film.png",
    "Entertainment: Music": "assets/images/music.png",
    "Entertainment: Musicals & Theatres": "assets/images/emt.png",
    "Entertainment: Television": "assets/images/tv.png",
    "Entertainment: Video Games": "assets/images/games.png",
    "Entertainment: Board Games": "assets/images/board.png",
    "Science & Nature": "assets/images/nature.png",
    "Science: Computers": "assets/images/computer.png",
    "Science: Mathematics": "assets/images/math.png",
    "Mythology": "assets/images/mythology.png",
    "Sports": "assets/images/sports.png",
    "Geography": "assets/images/geography.png",
    "History": "assets/images/history.png",
    "Politics": "assets/images/politics.png",
    "Art": "assets/images/art2.png",
    "Celebrities": "assets/images/celebraty.png",
    "Animals": "assets/images/animals.png",
    "Vehicles": "assets/images/car.png",
    "Entertainment: Comics": "assets/images/comics.png",
    "Science: Gadgets": "assets/images/gadget.png",
    "Entertainment: Japanese Anime & Manga": "assets/images/japanes.png",
    "Entertainment: Cartoon & Animations": "assets/images/cartoon.png",
  };

  @override
  void initState() {
    super.initState();
    fetchcategories();
  }

  void fetchcategories() async {
    final response = await http.get(
      Uri.parse("https://opentdb.com/api_category.php"),
    );
    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      setState(() {
        categories = data['trivia_categories'];
      });
    } else {
      print("Failed to fetch categories");
    }
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Scaffold(
        body: Container(
          padding: const EdgeInsets.all(10),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                "Quizzical",
                style: TextStyle(fontSize: 30, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              Text(
                "Choose a Category to focus on:",
                style: TextStyle(fontSize: 16, color: Colors.grey[700]),
              ),
              const SizedBox(height: 8),

              categories.isEmpty
                  ? const Expanded(
                      child: Center(child: CircularProgressIndicator()),
                    )
                  : Expanded(
                      child: GridView.builder(
                        padding: const EdgeInsets.all(8),
                        gridDelegate:
                            const SliverGridDelegateWithFixedCrossAxisCount(
                              crossAxisCount: 2,
                              crossAxisSpacing: 12,
                              mainAxisSpacing: 12,
                              childAspectRatio: 1,
                            ),
                        itemCount: categories.length,
                        itemBuilder: (context, index) {
                          final category = categories[index];
                          String imagePath =
                              categoryImages[category['name']] ??
                              "assets/images/placeholder.png";

                          return Container(
                            decoration: BoxDecoration(
                              color: Colors.blue[50],
                              borderRadius: BorderRadius.circular(16),
                            ),
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Flexible(
                                  flex: 2,
                                  child: Padding(
                                    padding: const EdgeInsets.all(8.0),
                                    child: ElevatedButton(
                                      onPressed: () {
                                        Navigator.push(
                                          context,
                                          MaterialPageRoute(
                                            builder: (context) => Thirdlab(
                                              initialCategoryId: category['id']
                                                  .toString(),
                                              initialCategoryName:
                                                  category['name'],
                                            ),
                                          ),
                                        );
                                      },
                                      child: Image.asset(
                                        imagePath,
                                        fit: BoxFit.contain,
                                      ),
                                    ),
                                  ),
                                ),
                                Flexible(
                                  flex: 1,
                                  child: Padding(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 4.0,
                                    ),
                                    child: Text(
                                      category['name'] ?? "Unknown",
                                      textAlign: TextAlign.center,
                                      style: const TextStyle(
                                        fontSize: 14,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          );
                        },
                      ),
                    ),
            ],
          ),
        ),
      ),
    );
  }
}

