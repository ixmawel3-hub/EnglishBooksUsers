import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:provider/provider.dart';

import 'store.dart';
import 'screens.dart';
// provider already imported above

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  try {
    await dotenv.load();
  } catch (e) {
    print('Warning: .env file not found or failed to load: $e');
  }
  Map<String, String> _manualEnv = {};
  try {
    print('cwd: ${Directory.current.path}');

    File? found;
    Directory dir = Directory.current;
    for (var i = 0; i < 10; i++) {
      final candidate = File('${dir.path}/.env');
      if (await candidate.exists()) {
        found = candidate;
        break;
      }
      if (dir.parent.path == dir.path) break;
      dir = dir.parent;
    }

    if (found == null) {
      try {
        final exeDir = Directory(Platform.resolvedExecutable).parent;
        final candidate = File('${exeDir.path}/.env');
        if (await candidate.exists()) found = candidate;
      } catch (_) {
        // ignore
      }
    }

    if (found != null) {
      // ignore: avoid_print
      print('Loaded .env from: ${found.path}');
      final lines = await found.readAsLines();
      for (var l in lines) {
        l = l.trim();
        if (l.isEmpty) continue;
        if (l.startsWith('#')) continue;
        final idx = l.indexOf('=');
        if (idx <= 0) continue;
        final key = l.substring(0, idx).trim();
        var value = l.substring(idx + 1).trim();
        if (value.startsWith('"') && value.endsWith('"')) value = value.substring(1, value.length - 1);
        _manualEnv[key] = value;
      }
    } else {
      print('Manual .env not found in cwd or parent dirs');
    }
  } catch (e) {
    print('Manual .env read failed: $e');
  }
  final store = BooksStore();

  runApp(MultiProvider(providers: [
    ChangeNotifierProvider<BooksStore>.value(value: store),
  ], child: MyApp(store: store)));
}

class MyApp extends StatelessWidget {
  final BooksStore? store;
  const MyApp({Key? key, this.store}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    if (store == null) {
      return MaterialApp(
        title: 'Flutter Demo',
        theme: ThemeData(
          colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
        ),
        home: const MyHomePage(title: 'Flutter Demo Home Page'),
      );
    }

    return MultiProvider(
      providers: [
        ChangeNotifierProvider<BooksStore>.value(value: store!),
      ],
      child: MaterialApp(
        title: 'English Books Users',
        theme: ThemeData(primarySwatch: Colors.blue),
        home: const BookListScreen(),
      ),
    );
  }
}

class MyHomePage extends StatefulWidget {
  const MyHomePage({super.key, required this.title});

  final String title;

  @override
  State<MyHomePage> createState() => _MyHomePageState();
}

class _MyHomePageState extends State<MyHomePage> {
  int _counter = 0;

  void _incrementCounter() {
    setState(() {
      _counter++;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
        title: Text(widget.title),
      ),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: <Widget>[
            const Text('You have pushed the button this many times:'),
            Text('$_counter', style: Theme.of(context).textTheme.headlineMedium),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _incrementCounter,
        tooltip: 'Increment',
        child: const Icon(Icons.add),
      ),
    );
  }
}
