// main.dart
import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'firebase_options.dart';
import 'topic_selection_screen.dart';

/// Handler para mensagens recebidas em background ou terminated
Future<void> _firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  print('Mensagem recebida em background: ${message.messageId}');
}

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);

  // Registrar handler de background
  FirebaseMessaging.onBackgroundMessage(_firebaseMessagingBackgroundHandler);

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Teste Notificação Firebase',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
        useMaterial3: true,
      ),
      home: const NotificationPage(),
    );
  }
}

class NotificationPage extends StatefulWidget {
  const NotificationPage({super.key});

  @override
  State<NotificationPage> createState() => _NotificationPageState();
}

class _NotificationPageState extends State<NotificationPage> {
  String _token = 'Aguardando token...';
  final List<String> _messages = [];

  @override
  void initState() {
    super.initState();
    _initFirebaseMessaging();
  }

  Future<void> _initFirebaseMessaging() async {
    FirebaseMessaging messaging = FirebaseMessaging.instance;

    // 1️⃣ Pedir permissão
    NotificationSettings settings = await messaging.requestPermission(
      alert: true,
      badge: true,
      sound: true,
    );
    print('Permissão: ${settings.authorizationStatus}');

    // 2️⃣ Pegar token inicial
    String? token = await messaging.getToken();
    setState(() => _token = token ?? 'Sem token');
    print('Token inicial FCM: $_token');

    // 3️⃣ Atualização de token
    FirebaseMessaging.instance.onTokenRefresh.listen((newToken) {
      print('Token atualizado: $newToken');
      setState(() => _token = newToken);
    });

    // 4️⃣ Mensagens em foreground
    FirebaseMessaging.onMessage.listen((RemoteMessage message) {
      _handleMessage(message, 'Foreground');
    });

    // 5️⃣ Mensagem inicial (terminated)
    RemoteMessage? initialMessage = await messaging.getInitialMessage();
    if (initialMessage != null) _handleMessage(initialMessage, 'Inicial');

    // 6️⃣ Mensagens quando o app está em background
    FirebaseMessaging.onMessageOpenedApp.listen((RemoteMessage message) {
      _handleMessage(message, 'Background');
    });
  }

  void _handleMessage(RemoteMessage message, String source) {
    String notificationText =
        '$source: ${message.notification?.title ?? 'Sem título'} -> ${message.notification?.body ?? 'Sem corpo'}';
    print(notificationText);
    setState(() => _messages.add(notificationText));
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(notificationText)));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Teste Notificação Firebase')),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            SelectableText(
              'Token do dispositivo:\n$_token',
              style: const TextStyle(fontSize: 12),
            ),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => TopicSelectionScreen(),
                  ),
                );
              },
              child: const Text('Gerenciar Tópicos'),
            ),
            const SizedBox(height: 20),
            const Text('Mensagens recebidas:'),
            Expanded(
              child: ListView.builder(
                itemCount: _messages.length,
                itemBuilder: (context, index) =>
                    ListTile(title: Text(_messages[index])),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
