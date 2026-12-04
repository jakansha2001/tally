import 'package:flutter/material.dart';

/// Design tokens for the demo.
///
/// The app deliberately does **not** share the talk's slide branding. The
/// slides are Google Sans on a cool near-black; an app dressed the same way
/// dissolved into the slide behind it the moment a recording was dropped into
/// a laptop mockup. So this is its own thing: a warm charcoal, a jade house
/// colour, a four-hue set for the four demos, and a different set of
/// typefaces. Warm on cool is what makes the recording read as a screen.
///
/// The second constraint is the room. A projector washes out mid-tones, so
/// surfaces stay dark, text stays bright, type runs a size larger than a
/// normal app, and colour means something instead of decorating.
abstract final class AppFonts {
  /// Headings and numbers. It has mannerisms — tight joins, a condensed
  /// feel — which is the point: the headline is the one place in the app
  /// with a voice of its own.
  static const display = 'Bricolage Grotesque';

  /// Everything you actually read.
  static const sans = 'Inter';

  /// Code, JSON, tool calls. A face the room will recognise from its own
  /// editors.
  static const mono = 'JetBrains Mono';
}

abstract final class AppColors {
  // Paper, not screen. Tally is a ledger, and a ledger is light — it also
  // means the app and the slides behind it share one palette, so the demo
  // does not look like a different product from the deck.
  static const bg = Color(0xFFFBF7EF);          // paper
  static const bgElevated = Color(0xFFF3EBDC);  // sand, one step in
  static const surface = Color(0xFFFFFDF8);     // card
  static const surfaceHigh = Color(0xFFFFFFFF);

  /// Code and tool output sit on the sand rather than the card, so a block
  /// of monospace reads as inset instead of raised.
  static const surfaceCode = Color(0xFFF3EBDC);

  static const border = Color(0xFFE4D9C4);
  static const borderStrong = Color(0xFFD4C6AC);

  /// Pine carries every primary action. Deep enough to own a filled shape
  /// and read white across a room, and the right colour for money without
  /// being the green of a profit chart.
  static const accent = Color(0xFF1E4B2C);
  static const accentBright = Color(0xFF2E6B40);
  static const accentDeep = Color(0xFF15331E);

  /// Text and icons on any filled accent shape. The fills here are dark, so
  /// unlike the old dark theme this is the light one.
  static const onAccent = Color(0xFFFFFDF8);

  // One hue per job, picked at roughly the same weight so no single one
  // shouts. River marks anything the *model* did — a function call is a
  // technical event, not a success or a warning, and it should not borrow
  // the colour of either.
  static const vision = Color(0xFF2E6BE6);   // river
  static const thinking = Color(0xFFF2B23E); // marigold
  static const tool = Color(0xFF2E6BE6);     // river, the model's own colour
  static const voice = Color(0xFF8E6BA8);    // plum

  /// Sand for second-rank detail: rules, dividers inside cards, the odd
  /// label that would otherwise be the third pine thing on screen.
  static const sand = Color(0xFFF3EBDC);

  // Ink, warmed to match the paper.
  static const textPrimary = Color(0xFF241F1B);
  static const textSecondary = Color(0xFF4A4138);
  static const textTertiary = Color(0xFF766A5A);

  // Status. Brick is reserved for destructive and genuinely wrong, so it
  // never competes with pine for attention.
  static const success = Color(0xFF6FA03C);  // hill
  static const warning = Color(0xFFF2B23E);  // marigold
  static const danger = Color(0xFFE2543B);   // brick

  /// The one place that has to shout.
  static const recording = Color(0xFFC0392B);

  // The backdrop: a shallow warm wash, lighter at the top. Flat paper looks
  // like an unstyled prototype; a loud gradient looks generated. This is
  // closer to lighting than decoration, and nothing on top of it shifts.
  static const bgTop = Color(0xFFFDFAF4);
  static const bgBottom = Color(0xFFF6F0E4);
}

abstract final class AppText {
  static const hero = TextStyle(
    fontFamily: AppFonts.display,
    fontSize: 46,
    fontWeight: FontWeight.w700,
    color: AppColors.textPrimary,
    height: 1.08,
    letterSpacing: -1.4,
  );
  static const title = TextStyle(
    fontFamily: AppFonts.display,
    fontSize: 29,
    fontWeight: FontWeight.w700,
    color: AppColors.textPrimary,
    height: 1.2,
    letterSpacing: -0.6,
  );
  static const heading = TextStyle(
    fontFamily: AppFonts.display,
    fontSize: 19,
    fontWeight: FontWeight.w700,
    color: AppColors.textPrimary,
    letterSpacing: -0.2,
  );
  // Sizes run a notch above a normal app: in a conference room the back row
  // is reading this off a projector, not holding the phone.
  static const body = TextStyle(
    fontFamily: AppFonts.sans,
    color: AppColors.textSecondary,
    fontSize: 16.5,
    height: 1.55,
  );
  static const bodySmall = TextStyle(
    fontFamily: AppFonts.sans,
    color: AppColors.textSecondary,
    fontSize: 14.5,
    height: 1.45,
  );
  static const caption = TextStyle(
    fontFamily: AppFonts.sans,
    color: AppColors.textTertiary,
    fontSize: 13,
    height: 1.4,
  );

  /// Small section label — tracked a little, never shouting. The old all-caps
  /// styling was doing work that colour and spacing do now.
  static const label = TextStyle(
    fontFamily: AppFonts.sans,
    color: AppColors.accent,
    fontSize: 12.5,
    letterSpacing: 0.4,
    fontWeight: FontWeight.w600,
  );
  static const mono = TextStyle(
    fontFamily: AppFonts.mono,
    fontSize: 13,
    height: 1.5,
    color: AppColors.textSecondary,
  );
}

/// Crisper than the slides on purpose — another small thing keeping the two
/// from looking like the same artefact.
abstract final class AppRadius {
  static const card = 10.0;
  static const button = 10.0;
  static const pill = 999.0;
  static const bubble = 14.0;
}

/// App-wide spacing scale, so padding is never a magic number.
abstract final class Gap {
  static const xs = SizedBox(height: 4);
  static const sm = SizedBox(height: 8);
  static const md = SizedBox(height: 16);
  static const lg = SizedBox(height: 24);
  static const xl = SizedBox(height: 36);

  static const wSm = SizedBox(width: 8);
  static const wMd = SizedBox(width: 14);
}

/// How much room the window has.
///
/// The demo runs on a phone, on a laptop, and full screen on a Mac mirrored
/// to a projector — a 10x range in width. Laying it out once for the middle
/// case leaves the big case looking like a phone app stranded in the dark.
enum AppSize {
  /// Phones, and a small desktop window.
  compact,

  /// A normal laptop window.
  medium,

  /// Full screen on a Mac, which is how the demo is actually shown.
  expanded;

  static AppSize of(BuildContext context) =>
      fromWidth(MediaQuery.sizeOf(context).width);

  static AppSize fromWidth(double width) => width < 700
      ? AppSize.compact
      : width < 1180
      ? AppSize.medium
      : AppSize.expanded;

  bool get isExpanded => this == AppSize.expanded;
}

/// Keeps content in a readable column, and lets that column grow with the
/// window instead of stranding it in the middle of a big empty screen.
///
/// Phones fall through at full width; a laptop window gets a measured column;
/// full screen gets a wider one, because at that size the line length is no
/// longer the thing that hurts — the empty margins are.
class PageWidth extends StatelessWidget {
  const PageWidth({
    super.key,
    required this.child,
    this.medium = 820,
    this.expanded = 1120,
  });

  final Widget child;
  final double medium;
  final double expanded;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final size = AppSize.fromWidth(constraints.maxWidth);
        final max = switch (size) {
          AppSize.compact => double.infinity,
          AppSize.medium => medium,
          AppSize.expanded => expanded,
        };
        return Align(
          alignment: Alignment.topCenter,
          child: ConstrainedBox(
            constraints: BoxConstraints(maxWidth: max),
            child: child,
          ),
        );
      },
    );
  }
}

/// The horizontal inset that centres a column of the same width [PageWidth]
/// would produce.
///
/// Scrolling screens use this instead of [PageWidth]: a [ListView] inside a
/// constrained box puts its scrollbar against the *column's* edge, which on a
/// wide window floats in the middle of the screen. Padding the list keeps the
/// scrollbar where it belongs, at the window edge.
double pageInset(
  double width, {
  double medium = 820,
  double expanded = 1120,
  double gutter = 24,
}) {
  final column = switch (AppSize.fromWidth(width)) {
    AppSize.compact => width,
    AppSize.medium => medium,
    AppSize.expanded => expanded,
  };
  return ((width - column) / 2).clamp(gutter, double.infinity);
}

/// A scrolling page whose content is centred while it is shorter than the
/// window, and scrolls normally once it is taller.
///
/// It measures the viewport itself, because inside a [SingleChildScrollView]
/// the incoming `maxHeight` is infinite — asking for it there yields an
/// infinitely tall child and nothing renders at all.
class CentredScrollView extends StatelessWidget {
  const CentredScrollView({
    super.key,
    required this.child,
    this.padding = EdgeInsets.zero,
  });

  final Widget child;
  final EdgeInsets padding;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final available = constraints.maxHeight - padding.vertical;
        return SingleChildScrollView(
          padding: padding,
          child: ConstrainedBox(
            constraints: BoxConstraints(
              minHeight: available.isFinite && available > 0 ? available : 0,
            ),
            child: child,
          ),
        );
      },
    );
  }
}

/// The app's backdrop: a shallow top-to-bottom wash with a jade bloom behind
/// the top-left (where headlines live) and a rose one in the far corner.
///
/// It is painted once, under everything, by wrapping [MaterialApp.builder] —
/// so every screen gets it and no screen has to remember to. Scaffolds are
/// transparent for the same reason.
class AppBackground extends StatelessWidget {
  const AppBackground({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [AppColors.bgTop, AppColors.bgBottom],
        ),
      ),
      child: Stack(
        children: [
          // Blooms are sized from the window, so they stay soft whether this
          // is a phone or a full-screen Mac.
          Positioned.fill(
            child: IgnorePointer(
              child: CustomPaint(painter: const _BloomPainter()),
            ),
          ),
          child,
        ],
      ),
    );
  }
}

class _BloomPainter extends CustomPainter {
  const _BloomPainter();

  @override
  void paint(Canvas canvas, Size size) {
    void bloom(Offset centre, double radius, Color color) {
      final rect = Rect.fromCircle(center: centre, radius: radius);
      canvas.drawRect(
        rect,
        Paint()
          ..shader = RadialGradient(
            colors: [color, color.withValues(alpha: 0)],
          ).createShader(rect),
      );
    }

    final reach = size.longestSide;
    bloom(
      Offset(size.width * .12, size.height * .02),
      reach * .62,
      AppColors.thinking.withValues(alpha: .10),
    );
    bloom(
      Offset(size.width * .95, size.height * .92),
      reach * .55,
      AppColors.vision.withValues(alpha: .05),
    );
  }

  @override
  bool shouldRepaint(_BloomPainter oldDelegate) => false;
}

ThemeData buildAppTheme() {
  final base = ThemeData(
    useMaterial3: true,
    brightness: Brightness.light,
    fontFamily: AppFonts.sans,
    colorScheme:
        ColorScheme.fromSeed(
          seedColor: AppColors.accent,
          brightness: Brightness.light,
        ).copyWith(
          primary: AppColors.accent,
          onPrimary: AppColors.onAccent,
          surface: AppColors.bg,
          error: AppColors.danger,
        ),
  );
  return base.copyWith(
    // Transparent, so the one backdrop painted in `main.dart` shows through
    // every screen.
    scaffoldBackgroundColor: Colors.transparent,
    appBarTheme: const AppBarTheme(
      backgroundColor: Colors.transparent,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      scrolledUnderElevation: 0,
      iconTheme: IconThemeData(color: AppColors.textPrimary),
      titleTextStyle: AppText.heading,
    ),
    dividerTheme: const DividerThemeData(color: AppColors.border, space: 1),
    snackBarTheme: SnackBarThemeData(
      backgroundColor: AppColors.surfaceHigh,
      contentTextStyle: const TextStyle(
        fontFamily: AppFonts.sans,
        color: AppColors.textPrimary,
        fontSize: 14.5,
      ),
      behavior: SnackBarBehavior.floating,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppRadius.button),
      ),
    ),
    bottomSheetTheme: const BottomSheetThemeData(
      backgroundColor: AppColors.surface,
      surfaceTintColor: Colors.transparent,
    ),
    progressIndicatorTheme: const ProgressIndicatorThemeData(
      color: AppColors.accent,
    ),
  );
}

/// Primary call to action: a flat jade fill, no gradient and no glow.
class PrimaryButton extends StatelessWidget {
  const PrimaryButton({
    super.key,
    required this.label,
    this.onPressed,
    this.icon,
    this.busy = false,
  });

  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;
  final bool busy;

  @override
  Widget build(BuildContext context) {
    final enabled = onPressed != null && !busy;
    final ink = enabled ? AppColors.onAccent : AppColors.textTertiary;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: enabled ? AppColors.accent : AppColors.surfaceHigh,
        borderRadius: BorderRadius.circular(AppRadius.button),
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: enabled ? onPressed : null,
          borderRadius: BorderRadius.circular(AppRadius.button),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 17, horizontal: 20),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                if (busy)
                  SizedBox(
                    width: 16,
                    height: 16,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: ink,
                    ),
                  )
                else if (icon != null)
                  Icon(icon, size: 18, color: ink),
                if (busy || icon != null) Gap.wSm,
                Text(
                  label,
                  style: TextStyle(
                    fontFamily: AppFonts.sans,
                    color: ink,
                    fontWeight: FontWeight.w600,
                    fontSize: 15.5,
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

/// Small chip used for feature tags and status.
class TagChip extends StatelessWidget {
  const TagChip({super.key, required this.label, required this.color});

  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: .12),
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: color.withValues(alpha: .28)),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontFamily: AppFonts.sans,
          color: color,
          fontSize: 12,
          letterSpacing: 0.1,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}

/// Standard elevated container — one place to change card styling.
class AppCard extends StatelessWidget {
  const AppCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(18),
    this.color,
    this.borderColor,
  });

  final Widget child;
  final EdgeInsets padding;
  final Color? color;
  final Color? borderColor;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: padding,
      decoration: BoxDecoration(
        color: color ?? AppColors.surface,
        borderRadius: BorderRadius.circular(AppRadius.card),
        border: Border.all(color: borderColor ?? AppColors.border),
      ),
      child: child,
    );
  }
}
