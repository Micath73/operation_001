import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:operation_001/theme.dart';
import 'package:operation_001/prayer_completion_screen.dart';
import 'package:operation_001/prayer_model.dart';

class PrayerSession extends StatefulWidget {
  final List<PrayerStep> prayerSteps;
  final bool isAmharic;
  final String? mysteryTitle;

  const PrayerSession({
    super.key,
    required this.prayerSteps,
    this.mysteryTitle,
    this.isAmharic = false,
  });

  @override
  State<PrayerSession> createState() => _PrayerSessionState();
}

class _PrayerSessionState extends State<PrayerSession> {
  int _currentIndex = 0;
  double _currentPosition = 0.0;
  final double _totalDuration = 150.0;
  bool _isPlaying = false;
  double _textScale = 1.0; // Font size scale factor (0.8x to 1.6x)

  String _formatDuration(double seconds) {
    final int totalSeconds = seconds.toInt();
    final int minutes = totalSeconds ~/ 60;
    final int remainingSeconds = totalSeconds % 60;
    final String secondsStr = remainingSeconds < 10
        ? '0$remainingSeconds'
        : '$remainingSeconds';
    return '$minutes:$secondsStr';
  }

  void _nextPrayer() {
    if (widget.prayerSteps.isEmpty) return;

    if (_currentIndex < widget.prayerSteps.length - 1) {
      setState(() {
        _currentIndex++;
        _currentPosition = 0.0;
      });
    } else {
      if (!mounted) return;
      Navigator.of(context).pop(true);
    }
  }

  void _previousPrayer() {
    if (_currentIndex > 0) {
      setState(() {
        _currentIndex--;
        _currentPosition = 0.0;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final ac = AppColors.of(context);

    if (widget.prayerSteps.isEmpty) {
      return Scaffold(
        backgroundColor: ac.scrimColor,
        appBar: AppBar(
          backgroundColor: Colors.transparent,
          elevation: 0,
          iconTheme: IconThemeData(color: ac.onImage),
        ),
        body: Center(
          child: Text(
            'No prayer steps available.',
            style: theme.textTheme.bodyMedium?.copyWith(color: ac.onImageMuted),
          ),
        ),
      );
    }

    final currentStep = widget.prayerSteps[_currentIndex];
    final String currentTitle = widget.isAmharic
        ? currentStep.titleAm
        : currentStep.titleEn;
    final String currentContent = widget.isAmharic
        ? currentStep.contentAm
        : currentStep.contentEn;

    final bool isMysteryStep =
        currentStep.sectionHeader == null &&
        (currentTitle.contains('Mystery') || currentTitle.contains('ምሥጢር'));

    return Scaffold(
      backgroundColor: ac.scrimColor,
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: Icon(Icons.arrow_back, color: ac.onImage),
          onPressed: () {
            if (_currentIndex > 0) {
              _previousPrayer();
            } else {
              Navigator.of(context).pop();
            }
          },
        ),
        title: Text(
          currentStep.sectionHeader ??
              (widget.isAmharic ? 'የጸሎት ጊዜ' : 'Prayer Session'),
          style: theme.textTheme.titleLarge?.copyWith(
            color: ac.onImage,
            fontWeight: FontWeight.bold,
          ),
        ),
        centerTitle: true,
        actions: [
          IconButton(
            icon: Text(
              'A-',
              style: TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 16,
                color: ac.onImage,
              ),
            ),
            tooltip: 'Decrease text size',
            onPressed: () =>
                setState(() => _textScale = (_textScale - 0.1).clamp(0.8, 1.6)),
          ),
          IconButton(
            icon: Text(
              'A+',
              style: TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 16,
                color: ac.onImage,
              ),
            ),
            tooltip: 'Increase text size',
            onPressed: () =>
                setState(() => _textScale = (_textScale + 0.1).clamp(0.8, 1.6)),
          ),
          const SizedBox(width: 4),
        ],
      ),
      body: Stack(
        children: [
          Positioned.fill(
            child: AnimatedSwitcher(
              duration: const Duration(milliseconds: 500),
              child: ArtworkDim(
                child: Image.asset(
                  currentStep.imagePath,
                  key: ValueKey<String>(currentStep.imagePath),
                  fit: BoxFit.cover,
                  width: double.infinity,
                  height: double.infinity,
                  errorBuilder: (context, error, stackTrace) => Container(
                    color: ac.scrimColor,
                    child: Center(
                      child: Icon(
                        Icons.image_not_supported_rounded,
                        color: ac.onImage.withValues(alpha: 0.38),
                        size: 48,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
          Positioned.fill(
            child: ClipRect(
              child: BackdropFilter(
                filter: ImageFilter.blur(sigmaX: 15.0, sigmaY: 15.0),
                child: Container(color: ac.scrimColor.withValues(alpha: 0.40)),
              ),
            ),
          ),
          Positioned.fill(
            child: SafeArea(
              child: Column(
                children: [
                  Expanded(
                    child: SingleChildScrollView(
                      physics: const BouncingScrollPhysics(),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // Audio Player Card
                          Container(
                            height: 110,
                            margin: const EdgeInsets.symmetric(
                              horizontal: 16,
                              vertical: 8,
                            ),
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(16),
                              border: Border.all(
                                color: ac.onImage.withValues(alpha: 0.18),
                                width: 1.2,
                              ),
                            ),
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(16),
                              child: BackdropFilter(
                                filter: ImageFilter.blur(
                                  sigmaX: 5.0,
                                  sigmaY: 5.0,
                                ),
                                child: Container(
                                  color: ac.onImage.withValues(alpha: 0.08),
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 12,
                                  ),
                                  child: Row(
                                    children: [
                                      Container(
                                        height: 80,
                                        width: 80,
                                        decoration: BoxDecoration(
                                          color: ac.onImage.withValues(
                                            alpha: 0.24,
                                          ),
                                          borderRadius: BorderRadius.circular(
                                            12,
                                          ),
                                        ),
                                        child: ClipRRect(
                                          borderRadius: BorderRadius.circular(
                                            12,
                                          ),
                                          child: Image.asset(
                                            currentStep.imagePath,
                                            fit: BoxFit.cover,
                                            errorBuilder:
                                                (context, error, stackTrace) =>
                                                    Icon(
                                                      Icons.music_note_rounded,
                                                      color: ac.onImageMuted,
                                                    ),
                                          ),
                                        ),
                                      ),
                                      const SizedBox(width: 12),
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          mainAxisAlignment:
                                              MainAxisAlignment.center,
                                          children: [
                                            Row(
                                              children: [
                                                Expanded(
                                                  child: Text(
                                                    currentTitle,
                                                    style: theme
                                                        .textTheme
                                                        .bodyMedium
                                                        ?.copyWith(
                                                          fontWeight:
                                                              FontWeight.bold,
                                                          color: ac.onImage,
                                                        ),
                                                    overflow:
                                                        TextOverflow.ellipsis,
                                                  ),
                                                ),
                                                IconButton(
                                                  padding: EdgeInsets.zero,
                                                  constraints:
                                                      const BoxConstraints(),
                                                  onPressed: () {
                                                    setState(() {
                                                      _isPlaying = !_isPlaying;
                                                    });
                                                  },
                                                  icon: Icon(
                                                    _isPlaying
                                                        ? Icons.pause_rounded
                                                        : Icons
                                                              .play_arrow_rounded,
                                                    color: ac.goldReadable,
                                                  ),
                                                ),
                                              ],
                                            ),
                                            const SizedBox(height: 4),
                                            Row(
                                              children: [
                                                Text(
                                                  _formatDuration(
                                                    _currentPosition,
                                                  ),
                                                  style: theme
                                                      .textTheme
                                                      .labelSmall
                                                      ?.copyWith(
                                                        color: ac.onImage
                                                            .withValues(
                                                              alpha: 0.7,
                                                            ),
                                                      ),
                                                ),
                                                Expanded(
                                                  child: SliderTheme(
                                                    data: SliderTheme.of(context).copyWith(
                                                      trackHeight: 3,
                                                      padding: EdgeInsets.zero,
                                                      activeTrackColor:
                                                          ac.goldDecorative,
                                                      inactiveTrackColor: Colors
                                                          .white
                                                          .withValues(
                                                            alpha: 0.2,
                                                          ),
                                                      thumbColor:
                                                          ac.goldDecorative,
                                                      thumbShape:
                                                          const RoundSliderThumbShape(
                                                            enabledThumbRadius:
                                                                6,
                                                          ),
                                                      overlayShape:
                                                          const RoundSliderOverlayShape(
                                                            overlayRadius: 12,
                                                          ),
                                                    ),
                                                    child: Slider(
                                                      value: _currentPosition,
                                                      min: 0.0,
                                                      max: _totalDuration,
                                                      onChanged: (newValue) {
                                                        setState(() {
                                                          _currentPosition =
                                                              newValue;
                                                        });
                                                      },
                                                    ),
                                                  ),
                                                ),
                                                Text(
                                                  _formatDuration(
                                                    _totalDuration,
                                                  ),
                                                  style: theme
                                                      .textTheme
                                                      .labelSmall
                                                      ?.copyWith(
                                                        color: ac.onImage
                                                            .withValues(
                                                              alpha: 0.7,
                                                            ),
                                                      ),
                                                ),
                                              ],
                                            ),
                                          ],
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(height: 16),

                          // Scripture / Prayer Card with Text Scaling
                          Padding(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 16.0,
                            ),
                            child: CustomPaint(
                              painter: GradientBorderPainter(
                                strokeWidth: 1.5,
                                radius: 20,
                                gradient: LinearGradient(
                                  colors: [
                                    ac.onImage.withValues(alpha: 0.65),
                                    ac.goldDecorative.withValues(alpha: 0.45),
                                    colorScheme.primary.withValues(alpha: 0.50),
                                    ac.onImage.withValues(alpha: 0.30),
                                  ],
                                  begin: Alignment.topLeft,
                                  end: Alignment.bottomRight,
                                ),
                              ),
                              child: Container(
                                width: double.infinity,
                                padding: const EdgeInsets.all(22.0),
                                decoration: BoxDecoration(
                                  color: ac.containerHigh.withValues(
                                    alpha: 0.45,
                                  ),
                                  borderRadius: BorderRadius.circular(20),
                                ),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      currentTitle,
                                      style: theme.textTheme.headlineLarge
                                          ?.copyWith(
                                            fontWeight: FontWeight.bold,
                                            color: ac.onImage,
                                            fontSize:
                                                (theme
                                                        .textTheme
                                                        .headlineLarge
                                                        ?.fontSize ??
                                                    28) *
                                                _textScale,
                                            shadows: [
                                              Shadow(
                                                blurRadius: 8,
                                                color: ac.scrimColor.withValues(
                                                  alpha: 0.5,
                                                ),
                                                offset: const Offset(0, 2),
                                              ),
                                            ],
                                          ),
                                    ),
                                    const SizedBox(height: 12),
                                    Divider(
                                      color: ac.onImage.withValues(alpha: 0.25),
                                      thickness: 1,
                                    ),
                                    const SizedBox(height: 12),
                                    Text(
                                      currentContent,
                                      style: theme.textTheme.bodyLarge
                                          ?.copyWith(
                                            fontWeight: FontWeight.w500,
                                            color: ac.onImage.withValues(
                                              alpha: 0.95,
                                            ),
                                            fontSize:
                                                (theme
                                                        .textTheme
                                                        .bodyLarge
                                                        ?.fontSize ??
                                                    16) *
                                                _textScale,
                                            shadows: [
                                              Shadow(
                                                blurRadius: 6,
                                                color: ac.scrimColor.withValues(
                                                  alpha: 0.8,
                                                ),
                                                offset: const Offset(1, 1),
                                              ),
                                            ],
                                          ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),

                          if (isMysteryStep) ...[
                            const SizedBox(height: 18),
                            Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 16.0,
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Padding(
                                    padding: const EdgeInsets.only(
                                      left: 4.0,
                                      bottom: 8.0,
                                    ),
                                    child: Text(
                                      widget.isAmharic
                                          ? 'የምስጢሩ ጸሎቶች sequence:'
                                          : 'PRAYER SEQUENCE',
                                      style: theme.textTheme.labelSmall
                                          ?.copyWith(
                                            fontWeight: FontWeight.bold,
                                            color: ac.goldDecorative,
                                            letterSpacing: 1.1,
                                          ),
                                    ),
                                  ),
                                  Wrap(
                                    spacing: 8.0,
                                    runSpacing: 8.0,
                                    children: [
                                      _buildPrayerBadge(
                                        context,
                                        widget.isAmharic
                                            ? 'አባታችን ሆይ'
                                            : 'Our Father',
                                      ),
                                      _buildPrayerBadge(
                                        context,
                                        widget.isAmharic
                                            ? '10x ጸጋ የሞለሽ'
                                            : '10x Hail Mary',
                                      ),
                                      _buildPrayerBadge(
                                        context,
                                        widget.isAmharic
                                            ? 'ስብሐት ለአብ'
                                            : 'Glory Be',
                                      ),
                                      _buildPrayerBadge(
                                        context,
                                        widget.isAmharic
                                            ? 'የፋጢማ ጸሎት'
                                            : 'Fatima Prayer',
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                          ],
                          const SizedBox(height: 30),
                        ],
                      ),
                    ),
                  ),

                  // Bottom Navigation Buttons
                  Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 20.0,
                      vertical: 12.0,
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        if (_currentIndex > 0)
                          OutlinedButton.icon(
                            style: OutlinedButton.styleFrom(
                              side: BorderSide(
                                color: ac.onImage.withValues(alpha: 0.3),
                              ),
                              padding: const EdgeInsets.symmetric(
                                horizontal: 18,
                                vertical: 12,
                              ),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(25),
                              ),
                            ),
                            onPressed: _previousPrayer,
                            icon: Icon(
                              Icons.arrow_back_rounded,
                              color: ac.onImage,
                              size: 18,
                            ),
                            label: Text(
                              widget.isAmharic ? 'ወደ ኋላ' : 'BACK',
                              style: theme.textTheme.labelSmall?.copyWith(
                                color: ac.onImage,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          )
                        else
                          const SizedBox.shrink(),
                        ElevatedButton.icon(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: colorScheme.primary,
                            foregroundColor: colorScheme.onPrimary,
                            padding: const EdgeInsets.symmetric(
                              horizontal: 24,
                              vertical: 12,
                            ),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(25),
                            ),
                            elevation: 6,
                          ),
                          onPressed: _nextPrayer,
                          label: Text(
                            _currentIndex == widget.prayerSteps.length - 1
                                ? (widget.isAmharic ? 'ጨርስ' : 'FINISH')
                                : (widget.isAmharic
                                      ? 'ቀጣይ ጸሎት'
                                      : 'NEXT PRAYER'),
                            style: theme.textTheme.bodyMedium?.copyWith(
                              color: colorScheme.onPrimary,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          icon: Icon(
                            _currentIndex == widget.prayerSteps.length - 1
                                ? Icons.check_circle_rounded
                                : Icons.arrow_forward_rounded,
                            color: colorScheme.onPrimary,
                            size: 18,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPrayerBadge(BuildContext context, String label) {
    final theme = Theme.of(context);
    final ac = AppColors.of(context);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: ac.onImage.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: ac.goldDecorative.withValues(alpha: 0.35)),
      ),
      child: Text(
        label,
        style: theme.textTheme.labelSmall?.copyWith(
          color: ac.onImage,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}
