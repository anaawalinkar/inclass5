import 'package:flutter/material.dart';
import 'dart:async';

void main() {
  runApp(MaterialApp(
    home: DigitalPetApp(),
  ));
}

class DigitalPetApp extends StatefulWidget {
  @override
  _DigitalPetAppState createState() => _DigitalPetAppState();
}

class _DigitalPetAppState extends State<DigitalPetApp> {
  String petName = "Your Pet";
  int happinessLevel = 50;
  int hungerLevel = 50;
  int energyLevel = 50;
  Timer? _hungerTimer;
  Timer? _winTimer;
  bool gameOver = false;
  bool gameWon = false;
  TextEditingController _nameController = TextEditingController();
  String selectedActivity = "Play";
  List<String> activities = ["Play", "Feed", "Rest", "Exercise"];

  @override
  void initState() {
    super.initState();
    // Start timer to increase hunger every 30 seconds
    _hungerTimer = Timer.periodic(Duration(seconds: 30), (timer) {
      setState(() {
        hungerLevel += 5;
        if (hungerLevel > 100) {
          hungerLevel = 100;
          happinessLevel -= 10;
        }
        _checkGameConditions();
      });
    });
    
    // Start timer to check win condition every minute
    _winTimer = Timer.periodic(Duration(minutes: 1), (timer) {
      _checkWinCondition();
    });
  }

  @override
  void dispose() {
    _hungerTimer?.cancel();
    _winTimer?.cancel();
    super.dispose();
  }

  void _checkGameConditions() {
    if (hungerLevel >= 100 && happinessLevel <= 10) {
      setState(() {
        gameOver = true;
      });
    }
  }

  void _checkWinCondition() {
    if (happinessLevel > 80) {
      setState(() {
        gameWon = true;
      });
    }
  }

  void _playWithPet() {
    setState(() {
      happinessLevel += 10;
      energyLevel -= 5;
      _updateHunger();
      _checkGameConditions();
    });
  }

  void _feedPet() {
    setState(() {
      hungerLevel -= 10;
      energyLevel += 3;
      _updateHappiness();
      _checkGameConditions();
    });
  }

  void _restPet() {
    setState(() {
      energyLevel += 15;
      happinessLevel += 5;
      _checkGameConditions();
    });
  }

  void _exerciseWithPet() {
    setState(() {
      happinessLevel += 15;
      energyLevel -= 10;
      hungerLevel += 8;
      _checkGameConditions();
    });
  }

  void _updateHappiness() {
    if (hungerLevel < 30) {
      happinessLevel -= 20;
    } else {
      happinessLevel += 10;
    }
  }

  void _updateHunger() {
    setState(() {
      hungerLevel += 5;
      if (hungerLevel > 100) {
        hungerLevel = 100;
        happinessLevel -= 20;
      }
    });
  }

  void _setPetName() {
    setState(() {
      petName = _nameController.text.isNotEmpty ? _nameController.text : "Your Pet";
      Navigator.pop(context);
    });
  }

  void _performActivity() {
    switch (selectedActivity) {
      case "Play":
        _playWithPet();
        break;
      case "Feed":
        _feedPet();
        break;
      case "Rest":
        _restPet();
        break;
      case "Exercise":
        _exerciseWithPet();
        break;
    }
  }

  void _resetGame() {
    setState(() {
      happinessLevel = 50;
      hungerLevel = 50;
      energyLevel = 50;
      gameOver = false;
      gameWon = false;
    });
  }

  Color _getPetColor() {
    if (happinessLevel > 70) {
      return Colors.green;
    } else if (happinessLevel >= 30) {
      return Colors.yellow;
    } else {
      return Colors.red;
    }
  }

  String _getMoodText() {
    if (happinessLevel > 70) {
      return "Happy 😊";
    } else if (happinessLevel >= 30) {
      return "Neutral 😐";
    } else {
      return "Unhappy 😞";
    }
  }

  @override
  Widget build(BuildContext context) {
    if (gameOver) {
      return Scaffold(
        appBar: AppBar(title: Text('Game Over')),
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                'Game Over!',
                style: TextStyle(fontSize: 30, fontWeight: FontWeight.bold, color: Colors.red),
              ),
              SizedBox(height: 20),
              Text('Your pet is too hungry and unhappy.'),
              SizedBox(height: 20),
              ElevatedButton(
                onPressed: _resetGame,
                child: Text('Try Again'),
              ),
            ],
          ),
        ),
      );
    }

    if (gameWon) {
      return Scaffold(
        appBar: AppBar(title: Text('You Win!')),
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                'Congratulations!',
                style: TextStyle(fontSize: 30, fontWeight: FontWeight.bold, color: Colors.green),
              ),
              SizedBox(height: 20),
              Text('You kept your pet happy for long enough!'),
              SizedBox(height: 20),
              ElevatedButton(
                onPressed: _resetGame,
                child: Text('Play Again'),
              ),
            ],
          ),
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: Text('Digital Pet'),
        actions: [
          IconButton(
            icon: Icon(Icons.edit),
            onPressed: () {
              showDialog(
                context: context,
                builder: (BuildContext context) {
                  return AlertDialog(
                    title: Text('Name your pet'),
                    content: TextField(
                      controller: _nameController,
                      decoration: InputDecoration(hintText: "Enter pet name"),
                    ),
                    actions: [
                      TextButton(
                        onPressed: () {
                          Navigator.pop(context);
                        },
                        child: Text('Cancel'),
                      ),
                      TextButton(
                        onPressed: _setPetName,
                        child: Text('Save'),
                      ),
                    ],
                  );
                },
              );
            },
          ),
        ],
      ),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: <Widget>[
            // Pet image with dynamic color
            Container(
              width: 150,
              height: 150,
              decoration: BoxDecoration(
                color: _getPetColor(),
                shape: BoxShape.circle,
                image: DecorationImage(
                  image: AssetImage('cat.png'), // Make sure to add your pet image to assets
                  fit: BoxFit.cover,
                ),
              ),
            ),
            SizedBox(height: 16.0),
            Text(
              'Name: $petName',
              style: TextStyle(fontSize: 20.0),
            ),
            SizedBox(height: 8.0),
            Text(
              'Mood: ${_getMoodText()}',
              style: TextStyle(fontSize: 18.0),
            ),
            SizedBox(height: 16.0),
            Text(
              'Happiness Level: $happinessLevel',
              style: TextStyle(fontSize: 16.0),
            ),
            SizedBox(height: 8.0),
            LinearProgressIndicator(
              value: happinessLevel / 100,
              backgroundColor: Colors.grey,
              valueColor: AlwaysStoppedAnimation<Color>(_getPetColor()),
            ),
            SizedBox(height: 16.0),
            Text(
              'Hunger Level: $hungerLevel',
              style: TextStyle(fontSize: 16.0),
            ),
            SizedBox(height: 8.0),
            LinearProgressIndicator(
              value: hungerLevel / 100,
              backgroundColor: Colors.grey,
              valueColor: AlwaysStoppedAnimation<Color>(
                hungerLevel > 70 ? Colors.red : hungerLevel > 30 ? Colors.yellow : Colors.green,
              ),
            ),
            SizedBox(height: 16.0),
            Text(
              'Energy Level: $energyLevel',
              style: TextStyle(fontSize: 16.0),
            ),
            SizedBox(height: 8.0),
            LinearProgressIndicator(
              value: energyLevel / 100,
              backgroundColor: Colors.grey,
              valueColor: AlwaysStoppedAnimation<Color>(
                energyLevel > 70 ? Colors.green : energyLevel > 30 ? Colors.yellow : Colors.red,
              ),
            ),
            SizedBox(height: 32.0),
            
            // Activity selection
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20.0),
              child: DropdownButton<String>(
                value: selectedActivity,
                isExpanded: true,
                items: activities.map((String value) {
                  return DropdownMenuItem<String>(
                    value: value,
                    child: Text(value),
                  );
                }).toList(),
                onChanged: (String? newValue) {
                  setState(() {
                    selectedActivity = newValue!;
                  });
                },
              ),
            ),
            SizedBox(height: 16.0),
            ElevatedButton(
              onPressed: _performActivity,
              child: Text('Do Activity: $selectedActivity'),
            ),
            SizedBox(height: 16.0),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                ElevatedButton(
                  onPressed: _playWithPet,
                  child: Text('Play'),
                ),
                ElevatedButton(
                  onPressed: _feedPet,
                  child: Text('Feed'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}