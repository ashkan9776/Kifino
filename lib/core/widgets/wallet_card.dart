import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../app/theme/app_spacing.dart';
import '../../app/theme/app_typography.dart';
import '../../features/accounts/domain/entities/account_entity.dart';
import '../design_system/fx/guilloche.dart';
import '../design_system/fx/tilt_3d.dart';
import '../utils/text_normalizer.dart';

/// Material for each kind of account: the card's lit gradient.
List<Color> walletColorsFor(AccountType type, {String? colorHex}) {
  final custom = _parseHex(colorHex);
  if (custom != null) {
    final hsl = HSLColor.fromColor(custom);
    return [
      hsl.withLightness((hsl.lightness + 0.08).clamp(0.0, 0.62)).toColor(),
      hsl.withLightness((hsl.lightness - 0.08).clamp(0.12, 1.0)).toColor(),
      hsl.withLightness(0.1).toColor(),
    ];
  }
  return switch (type) {
    AccountType.bankCard => const [
      Color(0xFF15A59C),
      Color(0xFF0B6E69),
      Color(0xFF0F1B2E),
    ],
    AccountType.cashWallet => const [
      Color(0xFFC79A35),
      Color(0xFF8A6514),
      Color(0xFF2E2108),
    ],
    AccountType.savings => const [
      Color(0xFF6873E6),
      Color(0xFF3540A6),
      Color(0xFF151A4A),
    ],
    AccountType.credit => const [
      Color(0xFFD25B8C),
      Color(0xFF8E2A56),
      Color(0xFF2E0C1E),
    ],
    AccountType.investment => const [
      Color(0xFF3D8FE3),
      Color(0xFF1E5AA0),
      Color(0xFF0C2240),
    ],
    AccountType.crypto => const [
      Color(0xFFE8963E),
      Color(0xFFA65A12),
      Color(0xFF331A05),
    ],
  };
}

Color? _parseHex(String? hex) {
  if (hex == null) return null;
  final v = int.tryParse(hex.replaceFirst('#', ''), radix: 16);
  if (v == null) return null;
  return Color(hex.replaceFirst('#', '').length == 6 ? 0xFF000000 | v : v);
}

/// An account drawn as a real card — engraved guilloché, EMV chip,
/// contactless mark — in the ISO card ratio (85.6 × 54 mm).
class WalletCard extends StatelessWidget {
  final String title;
  final String subtitle;
  final String balance;
  final String? lastFour;
  final AccountType type;
  final String? colorHex;
  final VoidCallback? onTap;

  const WalletCard({
    super.key,
    required this.title,
    required this.subtitle,
    required this.balance,
    required this.type,
    this.lastFour,
    this.colorHex,
    this.onTap,
  });

  factory WalletCard.fromAccount(
    AccountEntity a, {
    Key? key,
    bool hidden = false,
    VoidCallback? onTap,
  }) {
    return WalletCard(
      key: key,
      title: a.bankName?.trim().isNotEmpty == true ? a.bankName! : a.name,
      subtitle: a.bankName?.trim().isNotEmpty == true ? a.name : a.type.titleFa,
      balance: hidden
          ? '••••••'
          : a.currentBalance.format(usePersianDigits: true),
      lastFour: a.cardNumberLastFour,
      type: a.type,
      colorHex: a.colorHex,
      onTap: onTap,
    );
  }

  static const ratio = 85.6 / 54;
  static const radius = BorderRadius.all(Radius.circular(22));

  IconData get _typeIcon => switch (type) {
    AccountType.bankCard => Icons.contactless_outlined,
    AccountType.cashWallet => Icons.payments_outlined,
    AccountType.savings => Icons.savings_outlined,
    AccountType.credit => Icons.credit_score_rounded,
    AccountType.investment => Icons.trending_up_rounded,
    AccountType.crypto => Icons.currency_bitcoin_rounded,
  };

  @override
  Widget build(BuildContext context) {
    final colors = walletColorsFor(type, colorHex: colorHex);
    const onCard = Color(0xFFF7F4EE);
    final onCardDim = onCard.withValues(alpha: 0.72);

    return Semantics(
      button: onTap != null,
      label: '$title، $subtitle، موجودی $balance',
      excludeSemantics: true,
      child: AspectRatio(
        aspectRatio: ratio,
        child: ClipRRect(
          borderRadius: radius,
          child: Material(
            color: Colors.transparent,
            child: Ink(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topRight,
                  end: Alignment.bottomLeft,
                  colors: colors,
                  stops: const [0, 0.55, 1],
                ),
              ),
              child: InkWell(
                onTap: onTap == null
                    ? null
                    : () {
                        HapticFeedback.selectionClick();
                        onTap!();
                      },
                child: Stack(
                  children: [
                    // Engraving.
                    Positioned.fill(
                      child: RepaintBoundary(
                        child: CustomPaint(
                          painter: GuillochePainter(
                            color: Colors.white.withValues(alpha: 0.11),
                            center: const Alignment(-0.75, 0.95),
                            scale: 1.15,
                          ),
                        ),
                      ),
                    ),
                    // Top light.
                    Positioned.fill(
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.topCenter,
                            end: Alignment.center,
                            colors: [
                              Colors.white.withValues(alpha: 0.14),
                              Colors.white.withValues(alpha: 0),
                            ],
                          ),
                        ),
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.fromLTRB(18, 16, 18, 14),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Expanded(
                                child: Text(
                                  title,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: AppTypography.titleSmall.copyWith(
                                    color: onCard,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                              ),
                              Icon(_typeIcon, color: onCardDim, size: 22),
                            ],
                          ),
                          const SizedBox(height: AppSpacing.sm),
                          const _Chip(),
                          const Spacer(),
                          FittedBox(
                            fit: BoxFit.scaleDown,
                            alignment: AlignmentDirectional.centerStart,
                            child: Text(
                              balance,
                              maxLines: 1,
                              style: AppTypography.moneyHeadline.copyWith(
                                color: onCard,
                                fontSize: 26,
                                shadows: [
                                  Shadow(
                                    color: Colors.black.withValues(alpha: 0.3),
                                    blurRadius: 8,
                                    offset: const Offset(0, 2),
                                  ),
                                ],
                              ),
                            ),
                          ),
                          const SizedBox(height: 6),
                          Row(
                            children: [
                              Expanded(
                                child: Text(
                                  subtitle,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: AppTypography.labelMedium.copyWith(
                                    color: onCardDim,
                                  ),
                                ),
                              ),
                              if (lastFour != null)
                                Directionality(
                                  textDirection: TextDirection.ltr,
                                  child: Text(
                                    '••••  ${TextNormalizer.toPersianDigits(lastFour!)}',
                                    style: AppTypography.labelLarge.copyWith(
                                      color: onCardDim,
                                      letterSpacing: 1.5,
                                      fontFeatures:
                                          AppTypography.tabularFigures,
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
      ),
    );
  }
}

/// The gold EMV contact chip.
class _Chip extends StatelessWidget {
  const _Chip();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 40,
      height: 30,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(6),
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFFF3D98B), Color(0xFFC9A24A), Color(0xFFE8C770)],
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.25),
            blurRadius: 3,
            offset: const Offset(0, 1),
          ),
        ],
      ),
      child: CustomPaint(painter: _ChipLines()),
    );
  }
}

class _ChipLines extends CustomPainter {
  @override
  void paint(Canvas canvas, Size s) {
    final p = Paint()
      ..color = const Color(0xFF8A6A1E).withValues(alpha: 0.55)
      ..strokeWidth = 0.8
      ..style = PaintingStyle.stroke;
    canvas
      ..drawLine(Offset(0, s.height / 3), Offset(s.width, s.height / 3), p)
      ..drawLine(
        Offset(0, s.height * 2 / 3),
        Offset(s.width, s.height * 2 / 3),
        p,
      )
      ..drawLine(Offset(s.width / 2, 0), Offset(s.width / 2, s.height / 3), p)
      ..drawLine(
        Offset(s.width / 2, s.height * 2 / 3),
        Offset(s.width / 2, s.height),
        p,
      )
      ..drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromCenter(
            center: s.center(Offset.zero),
            width: s.width * 0.34,
            height: s.height * 0.34,
          ),
          const Radius.circular(3),
        ),
        p,
      );
  }

  @override
  bool shouldRepaint(_ChipLines old) => false;
}

/// Accounts as a deck of cards you flip through: the centred card faces
/// you, its neighbours turn away in perspective and dim. The front card
/// leans under the finger ([Tilt3D]).
class WalletCarousel extends StatefulWidget {
  final List<AccountEntity> accounts;
  final bool hidden;
  final ValueChanged<AccountEntity>? onTap;

  const WalletCarousel({
    super.key,
    required this.accounts,
    this.hidden = false,
    this.onTap,
  });

  @override
  State<WalletCarousel> createState() => _WalletCarouselState();
}

class _WalletCarouselState extends State<WalletCarousel> {
  final _controller = PageController(viewportFraction: 0.82);
  int _page = 0;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final accounts = widget.accounts;
    final isRtl = Directionality.of(context) == TextDirection.rtl;
    return LayoutBuilder(
      builder: (context, constraints) {
        final cardWidth = constraints.maxWidth * 0.82 - 12;
        final height = cardWidth / WalletCard.ratio + 34;
        return Column(
          children: [
            SizedBox(
              height: height,
              child: PageView.builder(
                controller: _controller,
                clipBehavior: Clip.none,
                itemCount: accounts.length,
                onPageChanged: (i) {
                  HapticFeedback.selectionClick();
                  setState(() => _page = i);
                },
                itemBuilder: (context, i) => AnimatedBuilder(
                  animation: _controller,
                  builder: (context, child) {
                    final page =
                        _controller.hasClients &&
                            _controller.position.haveDimensions
                        ? _controller.page ?? _page.toDouble()
                        : _page.toDouble();
                    final delta = (i - page).clamp(-1.5, 1.5);
                    final turn = (isRtl ? -delta : delta) * 0.55;
                    final m = Matrix4.identity()
                      ..setEntry(3, 2, 0.0012)
                      ..rotateY(-turn);
                    return Opacity(
                      opacity: (1 - delta.abs() * 0.4).clamp(0.0, 1.0),
                      child: Transform.scale(
                        scale: 1 - delta.abs() * 0.1,
                        child: Transform(
                          transform: m,
                          alignment: Alignment.center,
                          child: child,
                        ),
                      ),
                    );
                  },
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(6, 6, 6, 28),
                    child: Tilt3D(
                      borderRadius: WalletCard.radius,
                      idleFloat: false,
                      maxAngle: 0.16,
                      shadowColor: walletColorsFor(
                        accounts[i].type,
                        colorHex: accounts[i].colorHex,
                      )[1],
                      child: WalletCard.fromAccount(
                        accounts[i],
                        hidden: widget.hidden,
                        onTap: widget.onTap == null
                            ? null
                            : () => widget.onTap!(accounts[i]),
                      ),
                    ),
                  ),
                ),
              ),
            ),
            if (accounts.length > 1) _Dots(count: accounts.length, page: _page),
          ],
        );
      },
    );
  }
}

class _Dots extends StatelessWidget {
  final int count;
  final int page;

  const _Dots({required this.count, required this.page});

  @override
  Widget build(BuildContext context) {
    final primary = Theme.of(context).colorScheme.primary;
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        for (var i = 0; i < count; i++)
          AnimatedContainer(
            duration: const Duration(milliseconds: 260),
            curve: Curves.easeOutCubic,
            margin: const EdgeInsets.symmetric(horizontal: 3),
            width: i == page ? 18 : 6,
            height: 6,
            decoration: BoxDecoration(
              color: i == page ? primary : primary.withValues(alpha: 0.25),
              borderRadius: BorderRadius.circular(3),
            ),
          ),
      ],
    );
  }
}
