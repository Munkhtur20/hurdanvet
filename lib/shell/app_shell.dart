import 'package:flutter/material.dart';

import '../home/home_page.dart';
import '../livestock/animals_page.dart';
import '../models/models.dart';
import '../profile/profile_page.dart';
import '../racehorse/racehorse_page.dart';
import '../vet_call/vet_call_page.dart';

/// Доод навигацтай үндсэн бүтэц (5 таб).
class AppShell extends StatefulWidget {
  const AppShell({super.key, required this.profile});
  final AppUser profile;

  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> {
  int _tab = 0;

  @override
  Widget build(BuildContext context) {
    final p = widget.profile;
    return Scaffold(
      body: IndexedStack(
        index: _tab,
        children: [
          HomePage(profile: p),
          RacehorsePage(profile: p),
          AnimalsPage(profile: p),
          VetCallPage(profile: p),
          ProfilePage(profile: p),
        ],
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _tab,
        onDestinationSelected: (i) => setState(() => _tab = i),
        destinations: const [
          NavigationDestination(
              icon: Icon(Icons.calendar_month_outlined), label: 'Хуваарь'),
          NavigationDestination(
              icon: Icon(Icons.emoji_events_outlined), label: 'Хурдан морь'),
          NavigationDestination(icon: Icon(Icons.pets_outlined), label: 'Миний мал'),
          NavigationDestination(
              icon: Icon(Icons.medical_services_outlined), label: 'Дуудлага'),
          NavigationDestination(icon: Icon(Icons.person_outline), label: 'Профайл'),
        ],
      ),
    );
  }
}
