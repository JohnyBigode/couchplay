import 'dart:async';

import 'dart:convert';

import 'package:uuid/uuid.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:flutter/material.dart';
import 'package:web_socket_channel/web_socket_channel.dart';
import 'qr_scanner_page.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  // This widget is the root of your application.
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Flutter Demo',
      theme: ThemeData(
        // This is the theme of your application.
        //
        // TRY THIS: Try running your application with "flutter run". You'll see
        // the application has a purple toolbar. Then, without quitting the app,
        // try changing the seedColor in the colorScheme below to Colors.green
        // and then invoke "hot reload" (save your changes or press the "hot
        // reload" button in a Flutter-supported IDE, or press "r" if you used
        // the command line to start the app).
        //
        // Notice that the counter didn't reset back to zero; the application
        // state is not lost during the reload. To reset the state, use hot
        // restart instead.
        //
        // This works for code too, not just values: Most code changes can be
        // tested with just a hot reload.
        colorScheme: .fromSeed(seedColor: Colors.deepPurple),
      ),
      home: const MyHomePage(title: 'Flutter Demo Home Page'),
    );
  }
}

class MyHomePage extends StatefulWidget {
  const MyHomePage({super.key, required this.title});


  // This widget is the home page of your application. It is stateful, meaning
  // that it has a State object (defined below) that contains fields that affect
  // how it looks.

  // This class is the configuration for the state. It holds the values (in this
  // case the title) provided by the parent (in this case the App widget) and
  // used by the build method of the State. Fields in a Widget subclass are
  // always marked "final".

  final String title;

  @override
  State<MyHomePage> createState() => _MyHomePageState();
}

class _MyHomePageState extends State<MyHomePage> {
  bool isConnecting = false;
  bool isConnected = false;

  Future<void> _scanQrCode() async {
  final String? scannedAddress = await Navigator.push<String>(
    context,
    MaterialPageRoute(
      builder: (context) => const QrScannerPage(),
    ),
  );

    if (!mounted) return;

    if (scannedAddress != null) {
      await _connectToHost(scannedAddress);
    }
  }


  final TextEditingController _addressController = TextEditingController();
  int _counter = 0;
  WebSocketChannel? channel;

   Future<String> _getOrCreateClientId() async {
    final prefs = SharedPreferencesAsync();

    final savedId = await prefs.getString('client_id');

    if (savedId != null) {
      return savedId;
    } else {
      final newId = const Uuid().v4();
      await prefs.setString('client_id', newId);
      debugPrint('Generated and saved new client_id: $newId');
      return newId;
    }
  }


  Future<void> _connectToHost(String address) async {
    if (isConnecting || isConnected) {
      debugPrint('Already connecting. Please wait.');
      return;
    }

    address = address.trim();

    if(address.isEmpty){
      debugPrint('error: invalid ipv4 input.');
      return;
    }

      try {
        isConnecting = true;
        channel = WebSocketChannel.connect(
          Uri.parse('ws://$address:9080')
        );
        debugPrint('Connecting to ws://$address:9080');

      await channel!.ready;

      isConnecting = false;
      isConnected = true;

      channel!.stream.listen(
        (message) {
          debugPrint('Received: $message');
        },
        onDone: () {
          debugPrint('Connection closed!');
          isConnected = false;
          isConnecting = false;
        },
        onError: (error) {
          debugPrint('WebSocket error: $error');
          isConnected = false;
          isConnecting = false;
        },
      );

      final clientId = await _getOrCreateClientId();
      debugPrint('JOIN client ID: $clientId');

      Map<String, dynamic> message = {
        'type': 'JOIN',
        'client_id': clientId,
        'name': 'joao'
      };

      final jsonMessage = jsonEncode(message);

      debugPrint('success!');
      channel!.sink.add(jsonMessage);
    } catch (error) {
      debugPrint('Connection error: $error');
      isConnecting = false;
      isConnected = false;
    }



  }


  


  @override
  Widget build(BuildContext context) {

     

  
    // This method is rerun every time setState is called, for instance as done
    // by the _incrementCounter method above.
    //
    // The Flutter framework has been optimized to make rerunning build methods
    // fast, so that you can just rebuild anything that needs updating rather
    // than having to individually change instances of widgets.
    return Scaffold(
      appBar: AppBar(
        // TRY THIS: Try changing the color here to a specific color (to
        // Colors.amber, perhaps?) and trigger a hot reload to see the AppBar
        // change color while the other colors stay the same.
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
        // Here we take the value from the MyHomePage object that was created by
        // the App.build method, and use it to set our appbar title.
        title: Text(widget.title),
      ),
      body: Center(
        // Center is a layout widget. It takes a single child and positions it
        // in the middle of the parent.
        child: Column(
          // Column is also a layout widget. It takes a list of children and
          // arranges them vertically. By default, it sizes itself to fit its
          // children horizontally, and tries to be as tall as its parent.
          //
          // Column has various properties to control how it sizes itself and
          // how it positions its children. Here we use mainAxisAlignment to
          // center the children vertically; the main axis here is the vertical
          // axis because Columns are vertical (the cross axis would be
          // horizontal).
          //
          // TRY THIS: Invoke "debug painting" (choose the "Toggle Debug Paint"
          // action in the IDE, or press "p" in the console), to see the
          // wireframe for each widget.
          mainAxisAlignment: .center,
          children: [
            TextField(
              controller: _addressController,
              decoration: InputDecoration(
              labelText: 'Host IP Address',
                hintText: '192.168.1.42',
              ),
            ),
            ElevatedButton(
              onPressed: _scanQrCode,
              child: const Text('Scan QR Code'),
            ),

            const Text('You have pushed the button this many times:'),
            Text(
              '$_counter',
              style: Theme.of(context).textTheme.headlineMedium,
            ),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _connectToHost(_addressController.text), 
        tooltip: 'Connect to Host',
        child: const Icon(Icons.add),
      ),
    );
  }
}



