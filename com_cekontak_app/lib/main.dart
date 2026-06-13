import 'package:flutter/material.dart';
import 'package:flutter_contacts/flutter_contacts.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Cekontak',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.lightBlue),
      ),
      home: const ContactsPage(),
    );
  }
}

class ContactsPage extends StatefulWidget {
  const ContactsPage({super.key});

  @override
  State<ContactsPage> createState() => _ContactsPageState();
}

enum _State { idle, loading, denied, loaded }

class _ContactsPageState extends State<ContactsPage> {
  _State _state = _State.idle;
  List<Contact> _contacts = [];

  Future<void> _requestAndLoad() async {
    setState(() => _state = _State.loading);
    if (!await FlutterContacts.requestPermission(readonly: true)) {
      setState(() => _state = _State.denied);
      return;
    }
    final contacts = await FlutterContacts.getContacts(withProperties: true);
    setState(() {
      _contacts = contacts.where((c) => c.phones.isNotEmpty).toList();
      _state = _State.loaded;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Cekontak'),
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
      ),
      body: _buildBody(),
    );
  }

  Widget _buildBody() {
    switch (_state) {
      case _State.idle:
        return Center(
          child: ElevatedButton.icon(
            onPressed: _requestAndLoad,
            icon: const Icon(Icons.contacts),
            label: const Text('Load Contacts'),
          ),
        );
      case _State.loading:
        return const Center(child: CircularProgressIndicator());
      case _State.denied:
        return Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text('Contacts permission was denied.'),
              const SizedBox(height: 12),
              ElevatedButton(
                onPressed: _requestAndLoad,
                child: const Text('Try Again'),
              ),
            ],
          ),
        );
      case _State.loaded:
        if (_contacts.isEmpty) {
          return const Center(child: Text('No contacts found.'));
        }
        return ListView.builder(
          itemCount: _contacts.length,
          itemBuilder: (context, index) {
            final contact = _contacts[index];
            final phone = contact.phones.first.number;
            return ListTile(
              leading: CircleAvatar(
                child: Text(
                  contact.displayName.isNotEmpty
                      ? contact.displayName[0].toUpperCase()
                      : '?',
                ),
              ),
              title: Text(contact.displayName),
              subtitle: Text(phone),
            );
          },
        );
    }
  }
}
