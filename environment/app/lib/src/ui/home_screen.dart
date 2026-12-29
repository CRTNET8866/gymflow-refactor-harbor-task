import 'package:flutter/material.dart';

import '../models/check_in.dart';
import '../state/app_state.dart';

/// Two-tab shell: check-in form and history list.
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key, required this.state});

  final AppState state;

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _tab = 0;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: widget.state,
      builder: (context, _) {
        return Scaffold(
          appBar: AppBar(title: const Text('GymFlow')),
          body: _tab == 0
              ? _CheckInTab(state: widget.state)
              : _HistoryTab(checkIns: widget.state.checkIns),
          bottomNavigationBar: NavigationBar(
            selectedIndex: _tab,
            onDestinationSelected: (index) => setState(() => _tab = index),
            destinations: const [
              NavigationDestination(icon: Icon(Icons.add_circle_outline), label: 'Check in'),
              NavigationDestination(icon: Icon(Icons.list_alt), label: 'History'),
            ],
          ),
        );
      },
    );
  }
}

class _CheckInTab extends StatefulWidget {
  const _CheckInTab({required this.state});

  final AppState state;

  @override
  State<_CheckInTab> createState() => _CheckInTabState();
}

class _CheckInTabState extends State<_CheckInTab> {
  final _classController = TextEditingController();
  String _tag = 'cardio';

  @override
  void dispose() {
    _classController.dispose();
    super.dispose();
  }

  void _submit() {
    final name = _classController.text.trim();
    if (name.isEmpty) {
      return;
    }
    widget.state.logCheckIn(className: name, tag: _tag);
    _classController.clear();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Logged $name')),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Total check-ins: ${widget.state.count}'),
          const SizedBox(height: 12),
          TextField(
            controller: _classController,
            decoration: const InputDecoration(labelText: 'Class name'),
            textInputAction: TextInputAction.done,
            onSubmitted: (_) => _submit(),
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            children: [
              for (final tag in const ['cardio', 'strength', 'mobility'])
                ChoiceChip(
                  label: Text(tag),
                  selected: _tag == tag,
                  onSelected: (_) => setState(() => _tag = tag),
                ),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              FilledButton(onPressed: _submit, child: const Text('Log check-in')),
              const SizedBox(width: 12),
              OutlinedButton(
                onPressed: widget.state.canUndo ? () => widget.state.undoLastCheckIn() : null,
                child: const Text('Undo'),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _HistoryTab extends StatefulWidget {
  const _HistoryTab({required this.checkIns});

  final List<CheckIn> checkIns;

  @override
  State<_HistoryTab> createState() => _HistoryTabState();
}

class _HistoryTabState extends State<_HistoryTab> {
  static const _tags = ['all', 'cardio', 'strength', 'mobility'];
  String _selectedTag = 'all';

  @override
  Widget build(BuildContext context) {
    final visible = _selectedTag == 'all'
        ? widget.checkIns
        : widget.checkIns.where((item) => item.tag == _selectedTag).toList();
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          child: Wrap(
            spacing: 8,
            children: [
              for (final tag in _tags)
                ChoiceChip(
                  label: Text(tag),
                  selected: _selectedTag == tag,
                  onSelected: (_) => setState(() => _selectedTag = tag),
                ),
            ],
          ),
        ),
        Expanded(
          child: visible.isEmpty
              ? const Center(child: Text('No check-ins yet'))
              : ListView.separated(
                  itemCount: visible.length,
                  separatorBuilder: (context, index) => const Divider(height: 1),
                  itemBuilder: (context, index) {
                    final item = visible[index];
                    return ListTile(
                      title: Text(item.className),
                      subtitle: Text('${item.tag} 路 ${item.date.year}-${item.date.month.toString().padLeft(2, '0')}-${item.date.day.toString().padLeft(2, '0')}'),
                    );
                  },
                ),
        ),
      ],
    );
  }
}
