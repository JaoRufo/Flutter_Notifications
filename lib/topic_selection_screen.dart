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
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _initializeTopics();
  }

  Future<void> _initializeTopics() async {
    setState(() => _isLoading = true);

    SharedPreferences prefs = await SharedPreferences.getInstance();
    final savedTopics = prefs.getStringList('selectedTopics') ?? [];

    for (var topic in topics) {
      await FirebaseMessaging.instance.unsubscribeFromTopic(topic);
    }

    for (var topic in savedTopics) {
      await FirebaseMessaging.instance.subscribeToTopic(topic);
      print("Reinscrito em $topic (persistência)");
    }

    setState(() {
      selectedTopics
        ..clear()
        ..addAll(savedTopics);
      _isLoading = false;
    });
  }

  Future<void> updateSubscription(String topic, bool subscribe) async {
    setState(() => _isLoading = true);

    SharedPreferences prefs = await SharedPreferences.getInstance();

    if (subscribe) {
      await FirebaseMessaging.instance.subscribeToTopic(topic);
      selectedTopics.add(topic);
      print("Inscrito em $topic");
    } else {
      await FirebaseMessaging.instance.unsubscribeFromTopic(topic);
      selectedTopics.remove(topic);
      print("Cancelou inscrição em $topic");
    }

    await prefs.setStringList('selectedTopics', selectedTopics.toList());

    setState(() => _isLoading = false);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Escolha os tópicos')),
      body: _isLoading
          ? const Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  CircularProgressIndicator(),
                  SizedBox(height: 16),
                  Text("Carregando tópicos...", style: TextStyle(fontSize: 16)),
                ],
              ),
            )
          : ListView(
              children: topics.map((topic) {
                bool isSelected = selectedTopics.contains(topic);
                return CheckboxListTile(
                  title: Text(topic),
                  value: isSelected,
                  onChanged: (val) async {
                    await updateSubscription(topic, val ?? false);
                  },
                );
              }).toList(),
            ),
    );
  }
}
