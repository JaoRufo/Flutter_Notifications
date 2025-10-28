import 'package:flutter/material.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:shared_preferences/shared_preferences.dart';

class TopicSelectionScreen extends StatefulWidget {
  const TopicSelectionScreen({super.key});

  @override
  State<TopicSelectionScreen> createState() => _TopicSelectionScreenState();
}

class _TopicSelectionScreenState extends State<TopicSelectionScreen> {
  final topics = ['esportes', 'politica', 'ciencia', 'ti'];
  final selectedTopics = <String>{};
  bool _isLoadingTopics = true;
  final Set<String> _updatingTopics = {};

  @override
  void initState() {
    super.initState();
    _initializeTopics();
  }

  Future<void> _initializeTopics() async {
    setState(() => _isLoadingTopics = true);
    final prefs = await SharedPreferences.getInstance();
    final savedTopics = prefs.getStringList('selectedTopics') ?? [];

    final futures = savedTopics.map((topic) async {
      if (!selectedTopics.contains(topic)) {
        await FirebaseMessaging.instance.subscribeToTopic(topic);
        print("Reinscrito em $topic (persistência)");
      }
    });

    await Future.wait(futures);

    setState(() {
      selectedTopics.addAll(savedTopics);
      _isLoadingTopics = false;
    });
  }

  Future<void> updateSubscription(String topic, bool subscribe) async {
    setState(() => _updatingTopics.add(topic));
    final prefs = await SharedPreferences.getInstance();

    try {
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
    } catch (e) {
      print('Erro ao atualizar $topic: $e');
    }

    setState(() => _updatingTopics.remove(topic));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Escolha os tópicos')),
      body: _isLoadingTopics
          ? const Center(child: CircularProgressIndicator())
          : ListView(
              children: topics.map((topic) {
                bool isSelected = selectedTopics.contains(topic);
                bool isUpdating = _updatingTopics.contains(topic);

                return CheckboxListTile(
                  title: Text(topic),
                  value: isSelected,
                  onChanged: isUpdating
                      ? null
                      : (val) => updateSubscription(topic, val ?? false),
                  secondary: isUpdating
                      ? const SizedBox(
                          width: 16,
                          height: 16,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : null,
                );
              }).toList(),
            ),
    );
  }
}
