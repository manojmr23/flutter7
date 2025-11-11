import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import 'firebase_options.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // ✅ Initialize Firebase
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  runApp(MaterialApp(
    debugShowCheckedModeBanner: false,
    home: WorkoutFirestoreApp(),
  ));
}

class WorkoutFirestoreApp extends StatefulWidget {
  @override
  State<WorkoutFirestoreApp> createState() => _WorkoutFirestoreAppState();
}

class _WorkoutFirestoreAppState extends State<WorkoutFirestoreApp> {
  final workoutController = TextEditingController();
  final coachController = TextEditingController();
  final durationController = TextEditingController();
  final caloriesController = TextEditingController();

  // ✅ Firestore Collection
  final CollectionReference workouts =
      FirebaseFirestore.instance.collection("workouts_ex7");

  // ✅ ADD DATA TO FIRESTORE
  void addWorkout() async {
    if (workoutController.text.isEmpty ||
        coachController.text.isEmpty ||
        durationController.text.isEmpty ||
        caloriesController.text.isEmpty) return;

    await workouts.add({
      "workout_name": workoutController.text,
      "coach": coachController.text,
      "duration": int.parse(durationController.text),
      "calories": int.parse(caloriesController.text),
    });

    workoutController.clear();
    coachController.clear();
    durationController.clear();
    caloriesController.clear();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("Workout Planner - Firestore"),
        backgroundColor: Colors.green,
      ),

      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [

            /// ✅ FORM FIELDS
            TextField(
              controller: workoutController,
              decoration: InputDecoration(labelText: "Workout Name"),
            ),
            TextField(
              controller: coachController,
              decoration: InputDecoration(labelText: "Coach"),
            ),
            TextField(
              controller: durationController,
              decoration: InputDecoration(labelText: "Duration (minutes)"),
              keyboardType: TextInputType.number,
            ),
            TextField(
              controller: caloriesController,
              decoration: InputDecoration(labelText: "Calories Burned"),
              keyboardType: TextInputType.number,
            ),

            SizedBox(height: 10),

            ElevatedButton(
              onPressed: addWorkout,
              child: Text("Add Workout"),
            ),

            SizedBox(height: 20),

            /// ✅ REAL-TIME DATA FETCH USING STREAMBUILDER
            Expanded(
              child: StreamBuilder(
                stream: workouts.orderBy("workout_name").snapshots(),
                builder: (context, snapshot) {
                  if (snapshot.hasError) {
                    return Text("Error: ${snapshot.error}");
                  }
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return Center(child: CircularProgressIndicator());
                  }

                  final data = snapshot.data!.docs;

                  return ListView.builder(
                    itemCount: data.length,
                    itemBuilder: (context, index) {
                      var doc = data[index];

                      return Card(
                        child: ListTile(
                          leading: Icon(Icons.fitness_center, color: Colors.green),
                          title: Text(doc["workout_name"]),
                          subtitle: Text(
                            "Coach: ${doc['coach']}\n"
                            "Duration: ${doc['duration']} mins\n"
                            "Calories: ${doc['calories']}",
                          ),
                        ),
                      );
                    },
                  );
                },
              ),
            )
          ],
        ),
      ),
    );
  }
}
