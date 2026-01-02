import 'package:flutter/material.dart';

class ReportCommentInput extends StatefulWidget {
  final void Function(String, bool) onSubmit;
  final bool canSuggestSolution;

  const ReportCommentInput({
    super.key,
    required this.onSubmit,
    this.canSuggestSolution = false,
  });

  @override
  State<ReportCommentInput> createState() => _ReportCommentInputState();
}

class _ReportCommentInputState extends State<ReportCommentInput> {
  final TextEditingController _controller = TextEditingController();
  bool _isSolutionSuggestion = false;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _submit() {
    final text = _controller.text.trim();
    if (text.isNotEmpty) {
      widget.onSubmit(text, _isSolutionSuggestion);
      _controller.clear();
      setState(() {
        _isSolutionSuggestion = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        if (widget.canSuggestSolution)
          CheckboxListTile(
            title: const Text('This is a solution suggestion'),
            value: _isSolutionSuggestion,
            onChanged: (value) {
              setState(() {
                _isSolutionSuggestion = value ?? false;
              });
            },
            controlAffinity: ListTileControlAffinity.leading,
            dense: true,
          ),
        Row(
          children: [
            Expanded(
              child: TextField(
                controller: _controller,
                decoration: InputDecoration(
                  hintText: 'Add a comment...',
                  border: const OutlineInputBorder(),
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 12,
                  ),
                  suffixIcon: IconButton(
                    icon: const Icon(Icons.send),
                    onPressed: _submit,
                  ),
                ),
                maxLines: 3,
                minLines: 1,
                textInputAction: TextInputAction.send,
                onSubmitted: (_) => _submit,
              ),
            ),
          ],
        ),
      ],
    );
  }
}