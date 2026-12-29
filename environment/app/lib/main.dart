import 'package:flutter/material.dart';

import 'src/data/check_in_repository.dart';
import 'src/state/app_state.dart';
import 'src/ui/home_screen.dart';

void main() {
  final repository = CheckInRepository();
  final state = AppState(repository: repository);
  runApp(GymFlowApp(state: state));
}

/// Root widget of the GymFlow baseline app.
class GymFlowApp extends StatelessWidget {
  const GymFlowApp({super.key, required this.state});

  final AppState state;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'GymFlow',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF2E7D6B)),
        useMaterial3: true,
      ),
      home: HomeScreen(state: state),
    );
  }
}
