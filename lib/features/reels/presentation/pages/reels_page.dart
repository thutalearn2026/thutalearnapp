import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:thuta_learn/core/core.dart';
import 'package:thuta_learn/features/reels/reels.dart';

class ReelsPage extends StatelessWidget {
  final bool isActive;

  const ReelsPage({
    super.key,
    this.isActive = true,
  });

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => getIt<ReelsBloc>()..add(OnGetReels()),
      child: _ReelsView(
        isActive: isActive,
      ),
    );
  }
}

class _ReelsView extends StatefulWidget {
  final bool isActive;

  const _ReelsView({
    required this.isActive,
  });

  @override
  State<_ReelsView> createState() {
    return _ReelsViewState();
  }
}

class _ReelsViewState extends State<_ReelsView> {
  int _currentIndex = 0;
  bool _isMuted = false;

  void _onPageChanged(int index) {
    setState(() {
      _currentIndex = index;
    });
  }

  void _toggleMute() {
    setState(() {
      _isMuted = !_isMuted;
    });
  }

  void _retry() {
    context.read<ReelsBloc>().add(OnGetReels());
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        toolbarHeight: 0,
      ),
      body: AnnotatedRegion<SystemUiOverlayStyle>(
        value: const SystemUiOverlayStyle(
          statusBarColor: Colors.transparent,
          statusBarIconBrightness: Brightness.light,
          statusBarBrightness: Brightness.dark,
          systemNavigationBarColor: Colors.black,
          systemNavigationBarIconBrightness: Brightness.light,
        ),
        child: ColoredBox(
          color: Colors.black,
          child: BlocConsumer<ReelsBloc, ReelsState>(
            listenWhen: (previous, current) {
              return previous.reels.length != current.reels.length;
            },
            listener: (context, state) {
              if (state.reels.isNotEmpty &&
                  _currentIndex >= state.reels.length) {
                setState(() {
                  _currentIndex = 0;
                });
              }
            },
            builder: (context, state) {
              return Stack(
                fit: StackFit.expand,
                children: [
                  _buildContent(state),
                  _FixedReelsHeader(
                    isMuted: _isMuted,
                    onMutePressed: _toggleMute,
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }

  Widget _buildContent(ReelsState state) {
    if (state.status == ReelsStatus.initial ||
        (state.status == ReelsStatus.loading && state.reels.isEmpty)) {
      return const _ReelsLoadingView();
    }

    if (state.status == ReelsStatus.failure && state.reels.isEmpty) {
      return _ReelsErrorView(
        message: state.message ?? 'Unable to load reels.',
        onRetry: _retry,
      );
    }

    if (state.status == ReelsStatus.success && state.reels.isEmpty) {
      return const _ReelsEmptyView();
    }

    return PageView.builder(
      scrollDirection: Axis.vertical,
      physics: const BouncingScrollPhysics(),
      itemCount: state.reels.length,
      onPageChanged: _onPageChanged,
      itemBuilder: (context, index) {
        final reel = state.reels[index];

        return ReelVideoView(
          key: ValueKey(reel.id),
          reel: reel,
          isActive: widget.isActive && index == _currentIndex,
          isMuted: _isMuted,
        );
      },
    );
  }
}

class _FixedReelsHeader extends StatelessWidget {
  final bool isMuted;
  final VoidCallback onMutePressed;

  const _FixedReelsHeader({
    required this.isMuted,
    required this.onMutePressed,
  });

  @override
  Widget build(BuildContext context) {
    final statusBarHeight = MediaQuery.paddingOf(context).top;

    return Positioned(
      top: statusBarHeight + 32,
      left: 20,
      right: 20,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Icon(
                Icons.smart_display_rounded,
                color: Colors.white,
                size: 32,
              ),
              SizedBox(width: 9),
              TtText(
                'Reels',
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ],
          ),
          const Spacer(),
          TtZoomTap(
            onTap: onMutePressed,
            child: Container(
              width: 52,
              height: 52,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.black.withValues(
                  alpha: 0.32,
                ),
                border: Border.all(
                  color: Colors.white.withValues(
                    alpha: 0.30,
                  ),
                ),
              ),
              child: AnimatedSwitcher(
                duration: const Duration(milliseconds: 180),
                child: Icon(
                  isMuted ? Icons.volume_off_rounded : Icons.volume_up_rounded,
                  key: ValueKey(isMuted),
                  color: Colors.white,
                  size: 27,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ReelsLoadingView extends StatelessWidget {
  const _ReelsLoadingView();

  @override
  Widget build(BuildContext context) {
    return const Center(
      child: CircularProgressIndicator(
        color: Colors.white,
        strokeWidth: 2.5,
      ),
    );
  }
}

class _ReelsErrorView extends StatelessWidget {
  final String message;
  final VoidCallback onRetry;

  const _ReelsErrorView({
    required this.message,
    required this.onRetry,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.error_outline_rounded,
              color: Colors.white70,
              size: 56,
            ),
            const SizedBox(height: 16),
            const TtText(
              'Unable to load reels',
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: Colors.white,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            TtText(
              message,
              fontSize: 14,
              height: 1.4,
              color: Colors.white70,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 20),
            SizedBox(
              width: 150,
              child: TtButton(
                onTap: onRetry,
                child: const TtText(
                  'Try Again',
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: Colors.white,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ReelsEmptyView extends StatelessWidget {
  const _ReelsEmptyView();

  @override
  Widget build(BuildContext context) {
    return const Center(
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: 32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.video_library_outlined,
              color: Colors.white70,
              size: 60,
            ),
            SizedBox(height: 16),
            TtText(
              'No reels available yet',
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: Colors.white,
              textAlign: TextAlign.center,
            ),
            SizedBox(height: 8),
            TtText(
              'Please check again later.',
              fontSize: 14,
              color: Colors.white70,
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}
