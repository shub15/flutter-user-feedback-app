import 'package:flutter/services.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/app_colors.dart';
import '../../core/app_router.dart';
import '../../core/validators.dart';
import '../../data/models/feedback_draft.dart';
import '../../data/models/owner.dart';
import '../../logic/auth/auth_bloc.dart';
import '../../logic/feedback/feedback_bloc.dart';
import '../../logic/feedback/feedback_event.dart';
import '../widgets/app_button.dart';
import '../widgets/app_card.dart';
import '../widgets/app_text_field.dart';
import '../widgets/flow_scaffold.dart';
import '../widgets/flow_top_bar.dart';
import '../widgets/owner_avatar.dart';
import 'media_collection_screen.dart';

class BugDescriptionScreen extends StatefulWidget {
  const BugDescriptionScreen({super.key});

  @override
  State<BugDescriptionScreen> createState() => _BugDescriptionScreenState();
}

class _BugDescriptionScreenState extends State<BugDescriptionScreen> {
  static const List<String> _suggestions = <String>[
    'App crash',
    'Visual glitch',
    'Slow performance',
    'Login issue',
    'Payment issue',
    'Something else',
  ];

  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  late final TextEditingController _titleController;
  late final TextEditingController _descriptionController;
  String? _selectedSuggestion;

  @override
  void initState() {
    super.initState();
    final FeedbackDraft draft = context.read<FeedbackBloc>().state.draft;
    _titleController = TextEditingController(text: draft.issueTitle);
    _descriptionController = TextEditingController(text: draft.description);
    _selectedSuggestion = _suggestions.contains(draft.issueTitle)
        ? draft.issueTitle
        : null;
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  void _selectSuggestion(String suggestion) {
    HapticFeedback.selectionClick();
    setState(() {
      _selectedSuggestion = suggestion;
      _titleController.text = suggestion;
      _titleController.selection = TextSelection.collapsed(
        offset: _titleController.text.length,
      );
    });
  }

  void _continue() {
    FocusManager.instance.primaryFocus?.unfocus();
    if (!(_formKey.currentState?.validate() ?? false)) return;

    context.read<FeedbackBloc>().add(
      BugDetailsSubmitted(
        title: _titleController.text,
        description: _descriptionController.text,
      ),
    );

    Navigator.of(context)
        .push(slidePageRoute<void>(const MediaCollectionScreen()));
  }

  @override
  Widget build(BuildContext context) {
    final Owner? owner = context.watch<AuthBloc>().state.owner;

    return FlowScaffold(
      topBar: FlowTopBar(
        onBack: () => Navigator.of(context).pop(),
        trailing: owner == null
            ? null
            : OwnerAvatar(owner: owner, size: 36, showBorder: false),
      ),
      step: 2,
      stepLabel: 'Bug',
      title: 'What went wrong?',
      subtitle: 'A short title and clear steps.',
      bottom: PrimaryButton(
        label: 'Next',
        icon: Icons.arrow_forward_rounded,
        onPressed: _continue,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: _suggestions
                .map((String suggestion) {
                  return _SuggestionChip(
                    label: suggestion,
                    selected: _selectedSuggestion == suggestion,
                    onTap: () => _selectSuggestion(suggestion),
                  );
                })
                .toList(growable: false),
          ),
          const SizedBox(height: 20),
          AppCard(
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      AppTextField(
                        controller: _titleController,
                        label: 'TITLE',
                        hint: 'Short summary',
                        prefixIcon: Icons.bolt_outlined,
                        textCapitalization: TextCapitalization.sentences,
                        textInputAction: TextInputAction.next,
                        validator: Validators.issueTitle,
                        onChanged: (String value) {
                          if (_selectedSuggestion != null &&
                              value != _selectedSuggestion) {
                            setState(() => _selectedSuggestion = null);
                          }
                        },
                      ),
                      const SizedBox(height: 20),
                      AppTextField(
                        controller: _descriptionController,
                        label: 'DESCRIPTION',
                        hint: 'What happened, and what did you expect?',
                        prefixIcon: Icons.notes_rounded,
                        textCapitalization: TextCapitalization.sentences,
                        textInputAction: TextInputAction.newline,
                        maxLines: 6,
                        maxLength: 1200,
                        validator: Validators.description,
                      ),
                    ],
                  ),
                ),
              )
              .animate()
              .fadeIn(duration: 500.ms)
              .slideY(
                begin: 0.045,
                duration: 500.ms,
                curve: Curves.easeOutCubic,
              ),
          const SizedBox(height: 8),
        ],
      ),
    );
  }
}

class _SuggestionChip extends StatelessWidget {
  const _SuggestionChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      selected: selected,
      label: label,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(10),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            curve: Curves.easeOut,
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
            decoration: BoxDecoration(
              color: selected ? AppColors.primarySoft : Colors.white,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(
                color: selected ? AppColors.primary : AppColors.border,
                width: selected ? 1.3 : 1,
              ),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                if (selected) ...<Widget>[
                  const Icon(
                    Icons.check_rounded,
                    size: 13,
                    color: AppColors.primary,
                  ),
                  const SizedBox(width: 5),
                ],
                Text(
                  label,
                  style: TextStyle(
                    fontFamily: 'Manrope',
                    fontSize: 12,
                    fontWeight: selected ? FontWeight.w700 : FontWeight.w600,
                    color: selected ? AppColors.primary : AppColors.inkSoft,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
