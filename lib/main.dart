import 'package:flutter/material.dart';
import 'package:git_fluent/repositories/word_repo.dart';
import 'models/word.dart';
import 'providers/word_provider.dart';
import 'repositories/word_repo.dart';
import 'services/dict.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

void main() {
  // Whatever db you got
  // final repository = dfjhkajsdhfakljd....
  final WordRepository repository = MockWordRepository();
  runApp(ChangeNotifierProvider(create: (_) => WordProvider(repository)..loadWords(),child: const GitFluentApp(),),);
}

class GitFluentApp extends StatelessWidget {
  const GitFluentApp({super.key});


  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'GitFluentApp',
      theme: ThemeData(
        colorScheme: .fromSeed(seedColor: Colors.deepPurple),
      ),
      home: const MyHomePage(title: ''),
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

          mainAxisAlignment: .center,
          children: [
            const Text('You have pushed the button this many times:'),
            Text(
              '$_counter',
              style: Theme.of(context).textTheme.headlineMedium,
            ),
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
