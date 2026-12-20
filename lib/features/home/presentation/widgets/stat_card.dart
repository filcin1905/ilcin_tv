import 'package:flutter/material.dart';

class StatCard extends StatefulWidget {
  final String title;
  final String count;
  final IconData icon;
  final Color color;
  final bool isActive;  // Veri çekiliyor (bar yavaşça %90'a dolar)
  final bool isWaiting; // Bekliyor (%5'te sabit)
  final bool isTotal;   // Toplam kartı mı?

  const StatCard({
    super.key,
    required this.title,
    required this.count,
    required this.icon,
    required this.color,
    this.isActive = false,
    this.isWaiting = false,
    this.isTotal = false,
  });

  @override
  State<StatCard> createState() => _StatCardState();
}

class _StatCardState extends State<StatCard> with TickerProviderStateMixin {
  late AnimationController _progressController;
  late AnimationController _countController;

  late Animation<double> _progressAnimation;
  late Animation<int> _countAnimation;

  bool get _checkIsTotal => widget.isTotal || widget.title.trim().toUpperCase() == 'TOPLAM';

  @override
  void initState() {
    super.initState();

    _progressController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 4),
    );

    _countController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    );

    _progressAnimation = const AlwaysStoppedAnimation(0.05);
    _countAnimation = const AlwaysStoppedAnimation(0);

    _handleInitialState();
  }

  void _handleInitialState() {
    if (widget.isActive && !_checkIsTotal) {
      _startLoading();
    } else if (widget.isWaiting && !_checkIsTotal) {
      _progressAnimation = const AlwaysStoppedAnimation(0.05);
    } else {
      _countController.value = 1.0;
    }
  }

  void _startLoading() {
    _progressController.duration = const Duration(seconds: 4);
    _progressAnimation = Tween<double>(begin: 0.05, end: 0.90).animate(
      CurvedAnimation(parent: _progressController, curve: Curves.fastOutSlowIn),
    );
    _progressController.forward(from: 0.0);
  }

  void _finishLoading() {
    double currentProgress = _progressAnimation.value;
    _progressController.duration = const Duration(milliseconds: 350);
    _progressAnimation = Tween<double>(begin: currentProgress, end: 1.0).animate(
      CurvedAnimation(parent: _progressController, curve: Curves.easeOut),
    );

    _progressController.forward(from: 0.0);

    _animateCount(
      start: 0,
      end: int.tryParse(widget.count.replaceAll(RegExp(r'[^0-9]'), '')) ?? 0,
    );
  }

  void _animateCount({required int start, required int end}) {
    _countAnimation = IntTween(begin: start, end: end).animate(
      CurvedAnimation(parent: _countController, curve: Curves.easeOut),
    );
    _countController.forward(from: 0.0);
  }

  @override
  void didUpdateWidget(StatCard oldWidget) {
    super.didUpdateWidget(oldWidget);

    if (!_checkIsTotal) {
      if (widget.isActive && !oldWidget.isActive) {
        _startLoading();
      } else if (!widget.isActive && oldWidget.isActive && !widget.isWaiting) {
        _finishLoading();
      } else if (widget.isWaiting && !oldWidget.isWaiting) {
        _progressController.stop();
        _progressAnimation = const AlwaysStoppedAnimation(0.05);
        _countController.reset();
      }
    }

    if (widget.count != oldWidget.count) {
      int startCount = int.tryParse(oldWidget.count.replaceAll(RegExp(r'[^0-9]'), '')) ?? 0;
      int targetCount = int.tryParse(widget.count.replaceAll(RegExp(r'[^0-9]'), '')) ?? 0;
      _animateCount(start: startCount, end: targetCount);
    }
  }

  @override
  void dispose() {
    _progressController.dispose();
    _countController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final bool isTotalCard = _checkIsTotal;
    final bool isSyncing = (widget.isActive || widget.isWaiting) && !isTotalCard;

    return Container(
      height: 56,
      decoration: BoxDecoration(
        color: (isSyncing || isTotalCard)
            ? const Color(0xFF11131B)
            : widget.color.withValues(alpha: 0.16),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(
          color: (isSyncing || isTotalCard)
              ? widget.color.withValues(alpha: 0.25)
              : widget.color.withValues(alpha: 0.35),
          width: 1,
        ),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(10),
        child: Stack(
          alignment: Alignment.center,
          children: [
            // 1. DOLUM BARI
            if (isSyncing)
              Positioned.fill(
                child: AnimatedBuilder(
                  animation: _progressController,
                  builder: (context, child) {
                    return Align(
                      alignment: Alignment.centerLeft,
                      child: FractionallySizedBox(
                        widthFactor: _progressAnimation.value.clamp(0.0, 1.0),
                        heightFactor: 1.0,
                        child: Container(
                          color: widget.color.withValues(alpha: 0.28),
                        ),
                      ),
                    );
                  },
                ),
              ),

            // 2. KART İÇERİĞİ
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              child: isSyncing
                  ? Center(
                      child: Text(
                        widget.isActive ? "GÜNCELLENİYOR" : "BEKLİYOR...",
                        style: TextStyle(
                          color: widget.isActive ? Colors.white : Colors.white60,
                          fontSize: 11,
                          fontWeight: FontWeight.bold,
                          letterSpacing: 1.1,
                        ),
                      ),
                    )
                  : Row(
                      mainAxisAlignment: MainAxisAlignment.start,
                      crossAxisAlignment: CrossAxisAlignment.center, // Dikey tam hizalama
                      children: [
                        // Büyütülen İkon (22 -> 28)
                        Icon(
                          widget.icon,
                          color: widget.color,
                          size: 36,
                        ),
                        const SizedBox(width: 10),

                        // Başlık ve Sayı (Tam Hizalanmış Kolon)
                        Expanded(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisSize: MainAxisSize.min, // İçerik kadar yükseklik alıp ortalar
                            children: [
                              Text(
                                widget.title,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  color: Colors.white.withValues(alpha: 0.60),
                                  fontSize: 11,
                                  fontWeight: FontWeight.bold,
                                  letterSpacing: 0.5,
                                  height: 1.0,
                                ),
                              ),
                              const SizedBox(height: 3),

                              AnimatedBuilder(
                                animation: _countController,
                                builder: (context, child) {
                                  final displayText = _countController.isAnimating
                                      ? _countAnimation.value.toString()
                                      : widget.count;

                                  return Text(
                                    displayText,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 14,
                                      fontWeight: FontWeight.bold,
                                      letterSpacing: 0.5,
                                      height: 1.0,
                                    ),
                                  );
                                },
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
            ),
          ],
        ),
      ),
    );
  }
}