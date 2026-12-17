import 'package:flutter/material.dart';
import '../../app/theme.dart';
import '../../services/clipboard_service.dart';

class ClipboardScreen extends StatefulWidget {
  const ClipboardScreen({super.key});

  @override
  State<ClipboardScreen> createState() => _ClipboardScreenState();
}

class _ClipboardScreenState extends State<ClipboardScreen> {
  List<String> _history = [];

  @override
  void initState() {
    super.initState();
    _loadHistory();
  }

  void _loadHistory() {
    setState(() => _history = ClipboardService.history);
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Text('CLIPBOARD', style: AppTheme.sectionTitle),
                const Spacer(),
                if (_history.isNotEmpty)
                  TextButton(
                    onPressed: () {
                      ClipboardService.clearHistory();
                      _loadHistory();
                    },
                    child: const Text('Clear All', style: TextStyle(color: Color(0xFFEF4444))),
                  ),
              ],
            ),
            const SizedBox(height: 16),
            Expanded(
              child: _history.isEmpty
                  ? Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.content_paste, size: 48, color: AppTheme.textMuted),
                          const SizedBox(height: 16),
                          Text('No clipboard entries yet', style: Theme.of(context).textTheme.bodyMedium),
                          const SizedBox(height: 8),
                          Text(
                            'Copy some text to see it here',
                            style: Theme.of(context).textTheme.bodySmall,
                          ),
                        ],
                      ),
                    )
                  : ListView.builder(
                      itemCount: _history.length,
                      itemBuilder: (context, index) {
                        final entry = _history[index];
                        return Padding(
                          padding: const EdgeInsets.only(bottom: 8),
                          child: GestureDetector(
                            onTap: () {
                              ClipboardService.copyToClipboard(entry);
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: const Text('Copied to clipboard'),
                                  backgroundColor: AppTheme.accentColor,
                                  behavior: SnackBarBehavior.floating,
                                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                                ),
                              );
                            },
                            child: Container(
                              padding: const EdgeInsets.all(12),
                              decoration: AppTheme.cardDecoration,
                              child: Row(
                                children: [
                                  Expanded(
                                    child: Text(
                                      entry,
                                      style: const TextStyle(color: AppTheme.textPrimary, fontSize: 13),
                                      maxLines: 3,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  Icon(Icons.copy, color: AppTheme.textMuted, size: 16),
                                ],
                              ),
                            ),
                          ),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }
}
