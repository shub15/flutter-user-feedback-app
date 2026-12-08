import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/app_colors.dart';
import '../../core/app_router.dart';
import '../../core/validators.dart';
import '../../data/models/feedback_draft.dart';
import '../../data/models/owner.dart';
import '../../logic/auth/auth_bloc.dart';
import '../../logic/auth/auth_event.dart';
import '../../logic/export/export_bloc.dart';
import '../../logic/export/export_event.dart';
import '../../logic/export/export_state.dart';
import '../../logic/feedback/feedback_bloc.dart';
import '../../logic/feedback/feedback_event.dart';
import '../../logic/feedback/feedback_state.dart';
import '../widgets/app_button.dart';
import '../widgets/app_card.dart';
import '../widgets/app_text_field.dart';
import '../widgets/export_dialog.dart';
import '../widgets/export_vault_card.dart';
import '../widgets/flow_scaffold.dart';
import '../widgets/flow_top_bar.dart';
import 'bug_description_screen.dart';

class UserDetailsScreen extends StatefulWidget {
  const UserDetailsScreen({super.key});

  @override
  State<UserDetailsScreen> createState() => _UserDetailsScreenState();
}

class _UserDetailsScreenState extends State<UserDetailsScreen> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  late final TextEditingController _emailController;
  late final TextEditingController _contactController;

  @override
  void initState() {
    super.initState();
    final FeedbackDraft draft = context.read<FeedbackBloc>().state.draft;
    _nameController = TextEditingController(text: draft.userName);
    _emailController = TextEditingController(text: draft.userEmail);
    _contactController = TextEditingController(text: draft.userContact);

    final Owner? owner = context.read<AuthBloc>().state.owner;
    if (owner != null) {
      context.read<ExportBloc>().add(ExportCountRequested(ownerUid: owner.uid));
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _contactController.dispose();
    super.dispose();
  }

  void _clearForm() {
    _nameController.clear();
    _emailController.clear();
    _contactController.clear();
    _formKey.currentState?.reset();
  }

  void _continue() {
    FocusManager.instance.primaryFocus?.unfocus();
    if (!(_formKey.currentState?.validate() ?? false)) return;

    context.read<FeedbackBloc>().add(
      UserDetailsSubmitted(
        name: _nameController.text,
        email: _emailController.text,
        contact: _contactController.text,
      ),
    );

    Navigator.of(context)
        .push(slidePageRoute<void>(const BugDescriptionScreen()));
  }

  Future<void> _signOut(Owner owner) async {
    final bool? confirmed = await showDialog<bool>(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          icon: Container(
            width: 54,
            height: 54,
            decoration: const BoxDecoration(
              color: AppColors.dangerSoft,
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.logout_rounded,
              color: AppColors.danger,
              size: 26,
            ),
          ),
          title: const Text(
            'Sign out of Echo?',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontFamily: 'Manrope',
              fontWeight: FontWeight.w800,
              fontSize: 20,
            ),
          ),
          content: Text(
            'Collected feedback stays safely on this device. You will need '
            'to sign in again to continue collecting or exporting.',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontFamily: 'Manrope',
              fontSize: 13,
              height: 1.5,
              color: AppColors.muted,
            ),
          ),
          actionsAlignment: MainAxisAlignment.center,
          actions: <Widget>[
            SoftButton(
              label: 'Stay signed in',
              onPressed: () => Navigator.of(context).pop(false),
              height: 46,
            ),
            SoftButton(
              label: 'Sign out',
              onPressed: () => Navigator.of(context).pop(true),
              height: 46,
              backgroundColor: AppColors.dangerSoft,
              foregroundColor: AppColors.danger,
              borderColor: const Color(0xFFFECACA),
            ),
          ],
        );
      },
    );

    if (confirmed == true && mounted) {
      context.read<FeedbackBloc>().add(const FeedbackReset());
      context.read<AuthBloc>().add(const SignOutRequested());
    }
  }

  Future<void> _export(Owner owner) async {
    await showExportDialog(context, owner);
  }

  @override
  Widget build(BuildContext context) {
    final Owner? owner = context.watch<AuthBloc>().state.owner;
    if (owner == null) return const SizedBox.shrink();

    return BlocListener<FeedbackBloc, FeedbackState>(
      listenWhen: (FeedbackState previous, FeedbackState current) =>
          (current.draft.isEmpty && !previous.draft.isEmpty) ||
          (current.status == FeedbackStatus.submitted &&
              previous.status != FeedbackStatus.submitted),
      listener: (BuildContext context, FeedbackState state) {
        if (state.draft.isEmpty) {
          _clearForm();
        }
        if (state.status == FeedbackStatus.submitted) {
          context.read<ExportBloc>().add(
            ExportCountRequested(ownerUid: owner.uid),
          );
        }
      },
      child: FlowScaffold(
        topBar: OwnerTopBar(
          owner: owner,
          onExport: () => _export(owner),
          onSignOut: () => _signOut(owner),
        ),
        step: 1,
        stepLabel: 'Respondent details',
        title: 'Who’s sharing feedback?',
        subtitle:
            'A few details help us follow up on this report. '
            'Everything is stored locally on this device.',
        bottom: PrimaryButton(
          label: 'Continue',
          icon: Icons.arrow_forward_rounded,
          onPressed: _continue,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            AppCard(
                  child: Form(
                    key: _formKey,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        AppTextField(
                          controller: _nameController,
                          label: 'FULL NAME',
                          hint: 'e.g. Aarav Mehta',
                          prefixIcon: Icons.person_outline_rounded,
                          textCapitalization: TextCapitalization.words,
                          textInputAction: TextInputAction.next,
                          autofillHints: const <String>[AutofillHints.name],
                          validator: Validators.name,
                        ),
                        const SizedBox(height: 20),
                        AppTextField(
                          controller: _emailController,
                          label: 'EMAIL ADDRESS',
                          hint: 'e.g. aarav@company.com',
                          prefixIcon: Icons.alternate_email_rounded,
                          keyboardType: TextInputType.emailAddress,
                          textInputAction: TextInputAction.next,
                          autofillHints: const <String>[AutofillHints.email],
                          validator: Validators.email,
                        ),
                        const SizedBox(height: 20),
                        AppTextField(
                          controller: _contactController,
                          label: 'CONTACT NUMBER',
                          hint: 'e.g. +91 98765 43210',
                          prefixIcon: Icons.phone_outlined,
                          keyboardType: TextInputType.phone,
                          textInputAction: TextInputAction.done,
                          autofillHints: const <String>[
                            AutofillHints.telephoneNumber,
                          ],
                          validator: Validators.contact,
                        ),
                        const SizedBox(height: 18),
                        Row(
                          children: <Widget>[
                            const Icon(
                              Icons.shield_outlined,
                              size: 15,
                              color: AppColors.muted,
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                'Stored on this device only. Never shared '
                                'without an owner-approved export.',
                                style: Theme.of(context).textTheme.bodySmall
                                    ?.copyWith(fontSize: 11.5),
                              ),
                            ),
                          ],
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
            const SizedBox(height: 16),
            BlocBuilder<ExportBloc, ExportState>(
                  buildWhen: (ExportState previous, ExportState current) =>
                      previous.count != current.count,
                  builder: (BuildContext context, ExportState state) {
                    return ExportVaultCard(
                      count: state.count,
                      onExport: () => _export(owner),
                    );
                  },
                )
                .animate()
                .fadeIn(delay: 120.ms, duration: 500.ms)
                .slideY(
                  begin: 0.045,
                  delay: 120.ms,
                  duration: 500.ms,
                  curve: Curves.easeOutCubic,
                ),
            const SizedBox(height: 8),
          ],
        ),
      ),
    );
  }
}
