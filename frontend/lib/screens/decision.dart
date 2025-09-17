import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter_fortune_wheel/flutter_fortune_wheel.dart';

class DecisionPage extends StatefulWidget {
  const DecisionPage({super.key});

  @override
  State<DecisionPage> createState() => _DecisionPageState();
}

class _DecisionPageState extends State<DecisionPage> {
  final StreamController<int> _selected = StreamController<int>.broadcast();
  final TextEditingController _textController = TextEditingController();

  final List<String> _options = [];
  int? _selectedIndex;   // The option currently highlighted
  int? _lastIndex;       // The last chosen index when spinning

  @override
  void dispose() {
    _selected.close();
    _textController.dispose();
    super.dispose();
  }

  void _addOption() {
    final text = _textController.text.trim();
    if (text.isNotEmpty) {
      setState(() {
        _options.add(text);
      });
      _textController.clear();
    }
  }

  void _spinWheel() {
    if (_options.length < 2) return;
    final randomIndex = Random().nextInt(_options.length);

    // Clear highlight before spin starts
    setState(() {
      _selectedIndex = null;
    });

    // Save the chosen index so we can highlight later
    _lastIndex = randomIndex;

    // Tell wheel to spin
    _selected.add(randomIndex);
  }

  @override
  Widget build(BuildContext context) {
    final accentBlue = Colors.blue.shade600;
    final softBlue = Colors.blue.shade100;
    final neutralGrey = Colors.grey.shade200;
    final backgroundColor = Colors.grey.shade100;

    return Scaffold(
      backgroundColor: backgroundColor,
      appBar: AppBar(
        title: const Text("Decision Wheel"),
        centerTitle: true,
        backgroundColor: Colors.white,
        foregroundColor: Colors.black87,
        elevation: 1,
      ),
      body: Column(
        children: [
          // Input
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Material(
              elevation: 1,
              borderRadius: BorderRadius.circular(16),
              color: Colors.white,
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                child: Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: _textController,
                        decoration: const InputDecoration(
                          hintText: "Enter an option",
                          border: InputBorder.none,
                        ),
                      ),
                    ),
                    IconButton(
                      onPressed: _addOption,
                      icon: Icon(Icons.add_circle, color: accentBlue),
                    ),
                  ],
                ),
              ),
            ),
          ),

          // Chips
          if (_options.isNotEmpty)
  Padding(
    padding: const EdgeInsets.symmetric(horizontal: 16),
    child: Wrap(
      spacing: 8,
      runSpacing: 6,
      children: _options.asMap().entries.map((entry) {
        final idx = entry.key;
        final text = entry.value;
        final isSelected = idx == _selectedIndex;

        return Chip(
          label: Text(
            text,
            style: TextStyle(
              color: isSelected ? Colors.white : accentBlue,
              fontWeight:
                  isSelected ? FontWeight.bold : FontWeight.normal,
            ),
          ),
          backgroundColor: isSelected ? accentBlue : neutralGrey, // 🔴 red for winner
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          deleteIcon: Icon(
            Icons.delete,
            color: isSelected ? Colors.white : accentBlue,
            size: 18,
          ),
          onDeleted: () {
            setState(() {
              _options.removeAt(idx);
              if (_selectedIndex == idx) {
                _selectedIndex = null;
              }
            });
          },
        );
      }).toList(),
    ),
  ),


          const SizedBox(height: 20),

          // Wheel
          Expanded(
            child: _options.length < 2
                ? const Center(
                    child: Text(
                      "Add at least 2 options to spin the wheel",
                      style: TextStyle(color: Colors.black54, fontSize: 16),
                    ),
                  )
                : Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: FortuneWheel(
                      selected: _selected.stream,
                      animateFirst: false,
                      onAnimationEnd: () {
                        setState(() {
                          _selectedIndex = _lastIndex; // ✅ highlight selected
                        });
                      },
                      items: [
                        for (int i = 0; i < _options.length; i++)
                          FortuneItem(
                            child: SizedBox(
                              width: 80,
                              child: Text(
                                _options[i],
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  color: i == _selectedIndex
                                      ? Colors.white
                                      : Colors.black87,
                                  fontWeight: i == _selectedIndex
                                      ? FontWeight.bold
                                      : FontWeight.w500,
                                ),
                              ),
                            ),
                            style: FortuneItemStyle(
                              color: i == _selectedIndex
                                  ? accentBlue // 🎯 highlight winning slice
                                  : (i.isEven ? softBlue : neutralGrey),
                              borderColor: Colors.white,
                              borderWidth: 2,
                            ),
                          ),
                      ],
                    ),
                  ),
          ),

          const SizedBox(height: 20),

          // Spin button
          Padding(
            padding: const EdgeInsets.only(bottom: 40),
            child: ElevatedButton.icon(
              onPressed: _options.length < 2 ? null : _spinWheel,
              icon: const Icon(Icons.casino, color: Colors.white),
              label: const Text(
                "Spin the Wheel",
                style: TextStyle(fontSize: 16, color: Colors.white),
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: accentBlue,
                padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 14),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
                elevation: 3,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
