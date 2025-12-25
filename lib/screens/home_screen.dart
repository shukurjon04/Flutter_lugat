import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show rootBundle, Clipboard, ClipboardData;
import 'dart:convert';
import '../model/word.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  List<Word> _allWords = [];
  List<Word> _foundWords = [];
  bool _isLoading = true;
  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _loadDictionary();
  }


  Future<void> _loadDictionary() async {
    try {
      final String response = await rootBundle.loadString('assets/dictionary.json');
      final List<dynamic> data = json.decode(response);

      setState(() {
        _allWords = data.map((json) => Word.fromJson(json)).toList();
        _allWords.sort((a, b) => a.id.compareTo(b.id));

        _foundWords = _allWords;
        _isLoading = false;
      });
      print('Lug‘at yuklandi. Jami so‘zlar: ${_allWords.length}');

    } catch (e) {
      print('>>> Lug‘at yuklanishida KATA XATOLIK: $e');
      setState(() {
        _isLoading = false;
        _showErrorDialog('Lug‘at faylini yuklab bo‘lmadi. "assets/dictionary.json" mavjudligini tekshiring.');
      });
    }
  }


  void _runFilter(String enteredKeyword) {
    List<Word> results = [];
    if (enteredKeyword.isEmpty) {
      results = _allWords;
    } else {
      final keyword = enteredKeyword.toLowerCase();
      results = _allWords
          .where((word) =>
      word.uzbek.toLowerCase().contains(keyword) ||
          word.english.toLowerCase().contains(keyword))
          .toList();
    }


    results.sort((a, b) => a.uzbek.toLowerCase().compareTo(b.uzbek.toLowerCase()));

    setState(() {
      _foundWords = results;
    });
  }

  void _showErrorDialog(String message) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Xatolik'),
        content: Text(message),
        actions: <Widget>[
          TextButton(
            child: const Text('OK'),
            onPressed: () {
              Navigator.of(ctx).pop();
            },
          )
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('🇺🇿🇬🇧 Lug‘at Dasturi'),
        centerTitle: true,
      ),
      body: Padding(
        padding: const EdgeInsets.all(10),
        child: Column(
          children: <Widget>[

            TextField(
              controller: _searchController,
              onChanged: (value) => _runFilter(value),
              decoration: InputDecoration(
                labelText: 'So‘z qidiring (O‘zbekcha / Inglizcha)',
                hintText: 'Misol: oila, family',
                prefixIcon: const Icon(Icons.search),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10.0),
                ),
                contentPadding: const EdgeInsets.symmetric(vertical: 15, horizontal: 10),
              ),
            ),
            const SizedBox(height: 15),


            Expanded(
              child: _buildBody(),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBody() {
    if (_isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (_foundWords.isEmpty) {
      return Center(
        child: Text(
          'Hech qanday so‘z topilmadi.',
          style: TextStyle(fontSize: 18, color: Colors.grey[600]),
        ),
      );
    }

    return ListView.builder(
      itemCount: _foundWords.length,
      itemBuilder: (context, index) {
        final word = _foundWords[index];
        return Card(
          elevation: 1,
          margin: const EdgeInsets.symmetric(vertical: 6, horizontal: 2),
          child: ListTile(
            leading: Text(
              '#${word.id}',
              style: const TextStyle(fontWeight: FontWeight.w300, fontSize: 12, color: Colors.grey),
            ),
            title: Text(
              word.uzbek,
              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 17, color: Colors.blue),
            ),
            subtitle: Text(
              word.english,
              style: const TextStyle(fontSize: 15, fontStyle: FontStyle.italic),
            ),
            trailing: IconButton(
              icon: const Icon(Icons.copy_all, size: 20, color: Colors.grey),
              onPressed: () {
                Clipboard.setData(ClipboardData(text: '${word.uzbek} - ${word.english}'));
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Tarjima nusxalandi!'),
                    duration: Duration(milliseconds: 1000),
                  ),
                );
              },
            ),
          ),
        );
      },
    );
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }
}