// topic_selection_screen.dart
import 'package:flutter/material.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:shared_preferences/shared_preferences.dart';

class TopicSelectionScreen extends StatefulWidget {
  @override
  _TopicSelectionScreenState createState() => _TopicSelectionScreenState();
}

class _TopicSelectionScreenState extends State<TopicSelectionScreen> {
  final topics = ['esportes', 'politica', 'ciencia', 'ti'];
  final selectedTopics = <String>{};

  @override
  void initState() {
    super.initState();
    _initializeTopics();
  }

  Future<void> _initializeTopics() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    final savedTopics = prefs.getStringList('selectedTopics') ?? [];

    // 1️⃣ Desinscrever de todos os tópicos disponíveis
    for (var topic in topics) {
      await FirebaseMessaging.instance.unsubscribeFromTopic(topic);
    }

    // 2️⃣ Reinscrever apenas nos tópicos salvos
    for (var topic in savedTopics) {
      await FirebaseMessaging.instance.subscribeToTopic(topic);
      print("Reinscrito em $topic (persistência)");
    }

    setState(() {
      selectedTopics.addAll(savedTopics);
    });
  }

  void updateSubscription(String topic, bool subscribe) async {
    SharedPreferences prefs = await SharedPreferences.getInstance();

    if (subscribe) {
      await FirebaseMessaging.instance.subscribeToTopic(topic);
      selectedTopics.add(topic);
    } else {
      await FirebaseMessaging.instance.unsubscribeFromTopic(topic);
      selectedTopics.remove(topic);
    }

    // Salvar no SharedPreferences
    await prefs.setStringList('selectedTopics', selectedTopics.toList());

    print(subscribe ? "Inscrito em $topic" : "Cancelou inscrição em $topic");
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Escolha os tópicos')),
      body: ListView(
        children: topics.map((topic) {
          bool isSelected = selectedTopics.contains(topic);
          return CheckboxListTile(
            title: Text(topic),
            value: isSelected,
            onChanged: (val) {
              setState(() {
                updateSubscription(topic, val ?? false);
              });
            },
          );
        }).toList(),
      ),
    );
  }
}
