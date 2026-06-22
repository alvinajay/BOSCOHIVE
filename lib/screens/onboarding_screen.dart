import 'package:flutter/material.dart';
import 'username_screen.dart';

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  int _selectedSem = 1;
  String _selectedDiv = 'A';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Your Details')),
      body: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Which semester are you in?',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 16),
            Wrap(
              spacing: 10,
              children: List.generate(8, (i) {
                final sem = i + 1;
                return ChoiceChip(
                  label: Text('Sem $sem'),
                  selected: _selectedSem == sem,
                  onSelected: (_) => setState(() => _selectedSem = sem),
                  selectedColor: Colors.deepPurple,
                  labelStyle: TextStyle(
                      color: _selectedSem == sem ? Colors.white : Colors.black),
                );
              }),
            ),
            const SizedBox(height: 32),
            const Text('Which division?',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 16),
            Row(
              children: ['A', 'B'].map((div) => Padding(
                padding: const EdgeInsets.only(right: 12),
                child: ChoiceChip(
                  label: Text('Division $div'),
                  selected: _selectedDiv == div,
                  onSelected: (_) => setState(() => _selectedDiv = div),
                  selectedColor: Colors.deepPurple,
                  labelStyle: TextStyle(
                      color: _selectedDiv == div ? Colors.white : Colors.black),
                ),
              )).toList(),
            ),
            const Spacer(),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () => Navigator.pushReplacement(context,
                    MaterialPageRoute(builder: (_) => UsernameScreen(
                        sem: _selectedSem, division: _selectedDiv))),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.deepPurple,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                ),
                child: const Text('Continue',
                    style: TextStyle(color: Colors.white, fontSize: 16)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}