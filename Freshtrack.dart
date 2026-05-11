import 'package:flutter/material.dart';

void main() {
  runApp(const FreshTrackApp());
}

class FreshTrackApp extends StatelessWidget {
  const FreshTrackApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'FreshTrack',
      theme: ThemeData(
        fontFamily: 'Roboto',
        scaffoldBackgroundColor: const Color(0xffeef7f0),
      ),
      home: const DashboardScreen(),
    );
  }
}

class FoodItem {
  String name;
  int daysLeft;
  String category;

  FoodItem({
    required this.name,
    required this.daysLeft,
    required this.category,
  });
}

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {

  List<FoodItem> foods = [
    FoodItem(name: "Milk", daysLeft: 1, category: "🥛"),
    FoodItem(name: "Tomatoes", daysLeft: 3, category: "🍅"),
    FoodItem(name: "Bread", daysLeft: 0, category: "🍞"),
  ];

  int get expiringSoon =>
      foods.where((f) => f.daysLeft <= 2 && f.daysLeft > 0).length;

  int get expired =>
      foods.where((f) => f.daysLeft <= 0).length;

  int get healthy =>
      foods.where((f) => f.daysLeft > 2).length;

  double get healthScore {
    if (foods.isEmpty) return 100;
    return (healthy / foods.length) * 100;
  }

  Color getHealthColor() {
    if (healthScore > 70) return Colors.green;
    if (healthScore > 40) return Colors.orange;
    return Colors.red;
  }

  void addFood(String name, int days, String category) {
    setState(() {
      foods.add(FoodItem(
        name: name,
        daysLeft: days,
        category: category,
      ));
    });

    Navigator.pop(context);

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        backgroundColor: Colors.green,
        content: Text("$name added successfully"),
      ),
    );
  }

  void deleteFood(int index) {
    setState(() {
      foods.removeAt(index);
    });
  }

  void markUsed(int index) {
    setState(() {
      foods.removeAt(index);
    });
  }

  void editFood(int index) {
    setState(() {
      foods[index].daysLeft += 2;
    });
  }

  @override
  Widget build(BuildContext context) {

    return Scaffold(

      floatingActionButton: FloatingActionButton(
        backgroundColor: Colors.green,
        child: const Icon(Icons.add),
        onPressed: showAddFoodSheet,
      ),

      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(18),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [

              /// HEADER
              Container(
                padding: const EdgeInsets.all(22),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [Color(0xff2e7d32), Color(0xff66bb6a)],
                  ),
                  borderRadius: BorderRadius.circular(28),
                ),
                child: Row(
                  children: [

                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [

                          const Text(
                            "FreshTrack 🌱",
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 30,
                              fontWeight: FontWeight.bold,
                            ),
                          ),

                          const SizedBox(height: 10),

                          const Text(
                            "Reduce food waste smartly",
                            style: TextStyle(color: Colors.white70),
                          ),

                          const SizedBox(height: 20),

                          Text(
                            "Fridge Health: ${healthScore.toInt()}%",
                            style: const TextStyle(color: Colors.white),
                          ),
                        ],
                      ),
                    ),

                    CircleAvatar(
                      radius: 40,
                      backgroundColor: getHealthColor().withOpacity(0.2),
                      child: Text(
                        "${healthScore.toInt()}%",
                        style: TextStyle(
                          color: getHealthColor(),
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    )
                  ],
                ),
              ),

              const SizedBox(height: 25),

              /// FOOD LIST
              ListView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: foods.length,
                itemBuilder: (context, index) {

                  final food = foods[index];

                  Color color;
                  String status;

                  if (food.daysLeft <= 0) {
                    color = Colors.red;
                    status = "Expired";
                  } else if (food.daysLeft <= 2) {
                    color = Colors.orange;
                    status = "Use Today";
                  } else {
                    color = Colors.green;
                    status = "Fresh";
                  }

                  double progress = (food.daysLeft / 10).clamp(0.0, 1.0);

                  return Container(
                    margin: const EdgeInsets.only(bottom: 15),
                    padding: const EdgeInsets.all(15),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Column(
                      children: [

                        Row(
                          children: [

                            Text(food.category, style: const TextStyle(fontSize: 26)),

                            const SizedBox(width: 10),

                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(food.name,
                                      style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                                  Text("${food.daysLeft} days left"),
                                ],
                              ),
                            ),

                            Text(status, style: TextStyle(color: color)),
                          ],
                        ),

                        const SizedBox(height: 10),

                        LinearProgressIndicator(
                          value: progress,
                          color: color,
                        ),

                        const SizedBox(height: 10),

                        Row(
                          children: [

                            Expanded(
                              child: TextButton(
                                onPressed: () => editFood(index),
                                child: const Text("Edit"),
                              ),
                            ),

                            Expanded(
                              child: TextButton(
                                onPressed: () => markUsed(index),
                                child: const Text("Used"),
                              ),
                            ),

                            Expanded(
                              child: TextButton(
                                onPressed: () => deleteFood(index),
                                child: const Text("Delete"),
                              ),
                            ),
                          ],
                        )
                      ],
                    ),
                  );
                },
              )
            ],
          ),
        ),
      ),
    );
  }

  /// ADD FOOD SHEET (FIXED STATE)
  void showAddFoodSheet() {

    String name = "";
    int days = 5;
    String category = "🍎";

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (context) {

        return StatefulBuilder(
          builder: (context, setStateSheet) {

            return Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [

                  const Text("Add Food", style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),

                  TextField(
                    onChanged: (v) => name = v,
                    decoration: const InputDecoration(hintText: "Food name"),
                  ),

                  const SizedBox(height: 10),

                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: ["🍎", "🥛", "🍅", "🍞"].map((e) {
                      return GestureDetector(
                        onTap: () {
                          setStateSheet(() {
                            category = e;
                          });
                        },
                        child: CircleAvatar(
                          backgroundColor: category == e ? Colors.green : Colors.grey[300],
                          child: Text(e),
                        ),
                      );
                    }).toList(),
                  ),

                  Slider(
                    value: days.toDouble(),
                    min: 1,
                    max: 30,
                    divisions: 29,
                    onChanged: (v) {
                      setStateSheet(() {
                        days = v.toInt();
                      });
                    },
                  ),

                  ElevatedButton(
                    onPressed: () {
                      if (name.isNotEmpty) {
                        addFood(name, days, category);
                      }
                    },
                    child: const Text("Save"),
                  )
                ],
              ),
            );
          },
        );
      },
    );
  }
}
