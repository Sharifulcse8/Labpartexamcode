import 'package:flutter/material.dart';
import 'package:projects/secondlab.dart';

class Firstlab extends StatefulWidget {
  const Firstlab({super.key});

  @override
  State<Firstlab> createState() => _FirstlabState();
}

class _FirstlabState extends State<Firstlab> {
  final TextEditingController _controller = TextEditingController();

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Scaffold(
        body: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [Image.asset('assets/images/first.png', height: 200)],
              ),
              const SizedBox(height: 20),
              Container(
                child: Text("Quizzical", style: TextStyle(fontSize: 30)),
              ),

              const SizedBox(height: 15),

              Container(
                margin: EdgeInsets.only(left: 550, right: 400),
                child: TextField(
                  controller: _controller,
                  decoration: InputDecoration(
                    labelText: "Your_Name",
                    enabledBorder: OutlineInputBorder(
                      borderSide: BorderSide(width: 1, color: Colors.white30),
                    ),
                  ),
                ),
              ),
              //button
              const SizedBox(height: 100),
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: Color(0xFF02706B),
                ),
                onPressed: () {
                  final username = _controller.text.trim();
                  if (username.isNotEmpty) {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => Secondlab(username: username),
                      ),
                    );
                  } else {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text("Enter a username...")),
                    );
                  }
                },
                child: Container(
                  padding: EdgeInsets.only(left: 95, right: 95),
                  child: const Text(
                    "GET STARTED",
                    style: TextStyle(color: Color(0xFFFFFFFF), fontSize: 25),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}