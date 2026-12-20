import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:thuta_learn/core/extension/tt_animated_dialog.dart';
import 'package:thuta_learn/core/injector/injector.dart';
import 'package:thuta_learn/core/utils/color_utils.dart';
import 'package:thuta_learn/features/profile/presentation/blocs/blocs.dart';

class FeedbackPage extends StatelessWidget {
  const FeedbackPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => getIt<FeedbackBloc>(),
      child: const _FeedbackView(),
    );
  }
}

class _FeedbackView extends StatefulWidget {
  const _FeedbackView();

  @override
  State<_FeedbackView> createState() => _FeedbackViewState();
}

class _FeedbackViewState extends State<_FeedbackView> {
  final _formKey = GlobalKey<FormState>();
  final _messageController = TextEditingController();

  static const _background = Color(0xFFF4F5F6);
  static const _navy = ColorUtils.primaryColor;
  static const _fieldBorder = OutlineInputBorder(
    borderRadius: BorderRadius.all(Radius.circular(10)),
    borderSide: BorderSide(color: Color(0xFFCCD5E0)),
  );

  @override
  void dispose() {
    _messageController.dispose();
    super.dispose();
  }

  void _submit() {
    final bloc = context.read<FeedbackBloc>();

    if (bloc.state.isSubmitting) return;
    if (_formKey.currentState?.validate() != true) return;

    FocusScope.of(context).unfocus();

    bloc.add(
      OnSubmitFeedback(message: _messageController.text.trim()),
    );
  }

  Future<void> _onFeedbackStateChanged(
      BuildContext context,
      FeedbackState state,
      ) async {
    final messenger = ScaffoldMessenger.of(context);

    if (state.status == FeedbackStatus.failure) {
      messenger
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            content: Text(
              state.errorMessage ?? 'Unable to submit feedback. Please try again.',
            ),
          ),
        );
      return;
    }

    if (state.status != FeedbackStatus.success) return;

    final feedbackRoute = ModalRoute.of(context);
    if (feedbackRoute?.isCurrent != true) return;

    messenger.hideCurrentSnackBar();
    _messageController.clear();

    await context.showTtAnimatedDialog<void>(
      barrierDismissible: false,
      dialog: const _FeedbackThankYouDialog(),
    );

    if (!context.mounted || feedbackRoute?.isCurrent != true) return;

    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<FeedbackBloc, FeedbackState>(
      listenWhen: (previous, current) => previous.status != current.status,
      listener: _onFeedbackStateChanged,
      builder: (context, state) {
        return _buildPage(context, isSubmitting: state.isSubmitting);
      },
    );
  }

  Widget _buildPage(
      BuildContext context, {
        required bool isSubmitting,
      }) {
    return Scaffold(
      backgroundColor: _background,
      appBar: AppBar(
        backgroundColor: _background,
        foregroundColor: _navy,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        automaticallyImplyLeading: false,
        centerTitle: false,
        leadingWidth: 52,
        titleSpacing: 4,
        leading: IconButton(
          tooltip: MaterialLocalizations.of(context).backButtonTooltip,
          onPressed: () => Navigator.of(context).maybePop(),
          icon: const Icon(
            Icons.arrow_back_ios_new_rounded,
            size: 19,
          ),
        ),
        title: const Text(
          'Feedback',
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
      body: SafeArea(
        top: false,
        child: SingleChildScrollView(
          keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.manual,
          padding: const EdgeInsets.fromLTRB(15, 28, 15, 32),
          child: Align(
            alignment: Alignment.topCenter,
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 520),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const Padding(
                      padding: EdgeInsets.symmetric(horizontal: 7),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Icon(
                                Icons.sms_outlined,
                                size: 24,
                                color: ColorUtils.secondaryColor,
                              ),
                              SizedBox(width: 12),
                              Expanded(
                                child: Text(
                                  'Help us improve',
                                  style: TextStyle(
                                    color: _navy,
                                    fontSize: 22,
                                    height: 1.2,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          SizedBox(height: 8),
                          Text(
                            'Tell us what’s working or what we can do better.',
                            style: TextStyle(
                              color: Color(0xFF626C7B),
                              fontSize: 14,
                              height: 1.3,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 50),
                    Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(color: const Color(0xFFD9E1EB)),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Your feedback',
                            style: TextStyle(
                              color: _navy,
                              fontSize: 15,
                              height: 1.25,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const SizedBox(height: 14),
                          Semantics(
                            label: 'Your feedback',
                            child: TextFormField(
                              controller: _messageController,
                              readOnly: isSubmitting,
                              minLines: 7,
                              maxLines: 7,
                              keyboardType: TextInputType.multiline,
                              textInputAction: TextInputAction.newline,
                              style: const TextStyle(
                                color: _navy,
                                fontSize: 14,
                                height: 1.28,
                              ),
                              decoration: InputDecoration(
                                isDense: true,
                                hintText: 'Share your thoughts…',
                                hintStyle: const TextStyle(
                                  color: Color(0xFF737F90),
                                  fontSize: 14,
                                ),
                                filled: true,
                                fillColor: const Color(0xFFEDF0F3),
                                contentPadding: const EdgeInsets.all(12),
                                border: _fieldBorder,
                                enabledBorder: _fieldBorder,
                                focusedBorder: _fieldBorder.copyWith(
                                  borderSide: const BorderSide(color: _navy),
                                ),
                              ),
                              validator: (value) {
                                if (value == null || value.trim().isEmpty) {
                                  return 'Please enter your feedback.';
                                }
                                return null;
                              },
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 33),
                    FilledButton(
                      style: FilledButton.styleFrom(
                        backgroundColor: const Color(0xFF1D3759),
                        foregroundColor: Colors.white,
                        disabledBackgroundColor: const Color(0xFF1D3759),
                        minimumSize: const Size.fromHeight(50),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 8,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                      ),
                      onPressed: isSubmitting ? null : _submit,
                      child: isSubmitting
                          ? const SizedBox.square(
                        dimension: 20,
                        child: CircularProgressIndicator(
                          color: Colors.white,
                          strokeWidth: 2,
                          semanticsLabel: 'Submitting feedback',
                        ),
                      )
                          : const Text(
                        'Submit Feedback',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _FeedbackThankYouDialog extends StatelessWidget {
  const _FeedbackThankYouDialog();

  @override
  Widget build(BuildContext context) {
    return Dialog(
      elevation: 0,
      backgroundColor: Colors.white,
      surfaceTintColor: Colors.transparent,
      insetPadding: const EdgeInsets.symmetric(horizontal: 28, vertical: 24),
      constraints: const BoxConstraints(maxWidth: 360),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(24),
      ),
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const CircleAvatar(
              radius: 31,
              backgroundColor: ColorUtils.secondaryBackgroundColor,
              child: Icon(
                Icons.check_rounded,
                color: ColorUtils.secondaryColor,
                size: 32,
              ),
            ),
            const SizedBox(height: 18),
            const Text(
              'Thank you!',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: ColorUtils.primaryColor,
                fontSize: 22,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              'Your feedback has been submitted.',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: ColorUtils.greyTextColor,
                fontSize: 14,
                height: 1.4,
              ),
            ),
            const SizedBox(height: 24),
            SizedBox(
              width: double.infinity,
              child: FilledButton(
                style: FilledButton.styleFrom(
                  backgroundColor: ColorUtils.primaryColor,
                  foregroundColor: Colors.white,
                  minimumSize: const Size.fromHeight(48),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
                onPressed: () => Navigator.of(context).pop(),
                child: const Text(
                  'Done',
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}