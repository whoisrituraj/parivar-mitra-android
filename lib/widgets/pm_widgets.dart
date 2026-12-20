import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

abstract final class PmColors {
  static const canvas = Color(0xFFF3F7FA);
  static const forest = Color(0xFF103E49);
  static const ink = Color(0xFF122D40);
  static const muted = Color(0xFF4E6576);
  static const mint = Color(0xFFE3F3EE);
  static const lime = Color(0xFFE8E7AD);
  static const warm = Color(0xFFF7EDD6);
  static const sky = Color(0xFFE9EFF7);
  static const border = Color(0xFFD6E4EB);
  static const rose = Color(0xFFFBE8E7);
  static const red = Color(0xFF981F32);
  static const masthead = LinearGradient(
    colors: [Color(0xFF112B48), Color(0xFF087A72)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );
  static const feature = LinearGradient(
    colors: [Color(0xFFF7F1C1), Color(0xFFDCE99E)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );
}

ThemeData pmTheme() {
  final base = ThemeData(
    useMaterial3: true,
    colorScheme: ColorScheme.fromSeed(
      seedColor: PmColors.forest,
      primary: PmColors.forest,
      onPrimary: Colors.white,
      surface: Colors.white,
      onSurface: PmColors.ink,
      onSurfaceVariant: PmColors.muted,
      error: PmColors.red,
      outlineVariant: PmColors.border,
    ),
  );
  final rounded =
      RoundedRectangleBorder(borderRadius: BorderRadius.circular(16));
  final text = base.textTheme;
  return base.copyWith(
    scaffoldBackgroundColor: PmColors.canvas,
    textTheme: text.copyWith(
      headlineSmall: text.headlineSmall?.copyWith(fontWeight: FontWeight.w800),
      titleLarge: text.titleLarge?.copyWith(fontWeight: FontWeight.w800),
      titleMedium: text.titleMedium?.copyWith(fontWeight: FontWeight.w700),
    ),
    appBarTheme: const AppBarTheme(
      backgroundColor: PmColors.forest,
      foregroundColor: Colors.white,
      surfaceTintColor: Colors.transparent,
      systemOverlayStyle: SystemUiOverlayStyle.light,
      centerTitle: false,
      elevation: 0,
    ),
    cardTheme: CardThemeData(
      color: Colors.white,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      shape: rounded.copyWith(side: const BorderSide(color: PmColors.border)),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        minimumSize: const Size(48, 52),
        shape: rounded,
        textStyle: const TextStyle(fontWeight: FontWeight.w700),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        minimumSize: const Size(48, 48),
        backgroundColor: PmColors.mint,
        side: const BorderSide(color: PmColors.border),
        shape: rounded,
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: Colors.white,
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(15)),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(15),
        borderSide: const BorderSide(color: PmColors.border),
      ),
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
    ),
    navigationBarTheme: const NavigationBarThemeData(
      height: 70,
      backgroundColor: Colors.white,
      surfaceTintColor: Colors.transparent,
      indicatorColor: PmColors.mint,
      labelTextStyle: WidgetStatePropertyAll(
        TextStyle(
            color: PmColors.forest, fontSize: 11, fontWeight: FontWeight.w700),
      ),
    ),
  );
}

class PmLogo extends StatelessWidget {
  final double size;
  const PmLogo({super.key, this.size = 46});

  @override
  Widget build(BuildContext context) => Container(
        width: size,
        height: size,
        padding: const EdgeInsets.all(4),
        decoration: BoxDecoration(
          color: Colors.white,
          border: Border.all(color: PmColors.border),
          borderRadius: BorderRadius.circular(14),
        ),
        child: Image.asset('assets/images/logo.png', fit: BoxFit.contain),
      );
}

class PmIntro extends StatelessWidget {
  final String title;
  final String? subtitle;
  final Color color;
  final IconData? icon;
  const PmIntro(this.title,
      {super.key, this.subtitle, this.color = PmColors.mint, this.icon});

  @override
  Widget build(BuildContext context) => PmCard(
        color: color,
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (icon != null) ...[
              Icon(icon, color: PmColors.forest, size: 24),
              const SizedBox(height: 8),
            ],
            Text(title, style: Theme.of(context).textTheme.headlineSmall),
            if (subtitle != null) ...[
              const SizedBox(height: 4),
              Text(subtitle!, style: const TextStyle(color: PmColors.muted)),
            ],
          ],
        ),
      );
}

class PmCard extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry padding;
  final Color color;
  final VoidCallback? onTap;
  const PmCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(16),
    this.color = Colors.white,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) => SizedBox(
        width: double.infinity,
        child: Material(
          color: color,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(22),
            side: const BorderSide(color: PmColors.border),
          ),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: onTap,
            child: Padding(padding: padding, child: child),
          ),
        ),
      );
}

class SectionTitle extends StatelessWidget {
  final String title;
  final String? subtitle;
  final Widget? trailing;
  const SectionTitle(this.title, {super.key, this.subtitle, this.trailing});

  @override
  Widget build(BuildContext context) => Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: Theme.of(context).textTheme.titleLarge),
                if (subtitle != null)
                  Text(subtitle!, style: Theme.of(context).textTheme.bodySmall),
              ],
            ),
          ),
          if (trailing != null) trailing!,
        ],
      );
}

class EmptyState extends StatelessWidget {
  final String text;
  final IconData icon;
  const EmptyState(this.text, {super.key, this.icon = Icons.inbox_outlined});

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 24, horizontal: 12),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            CircleAvatar(
              radius: 24,
              backgroundColor: PmColors.mint,
              foregroundColor: PmColors.forest,
              child: Icon(icon, size: 24),
            ),
            const SizedBox(height: 12),
            Text(text, textAlign: TextAlign.center),
          ],
        ),
      );
}

class StatusPill extends StatelessWidget {
  final String status;
  final String? label;
  const StatusPill(this.status, {super.key, this.label});

  @override
  Widget build(BuildContext context) {
    final action = const {
      'payment_pending',
      'quotation_sent',
      'customer_approval_pending',
      'customer_confirmation_pending',
      'disputed',
    }.contains(status);
    return DecoratedBox(
      decoration: BoxDecoration(
        color: action ? PmColors.warm : PmColors.mint,
        borderRadius: BorderRadius.circular(99),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        child: Text(
          label ?? status.replaceAll('_', ' '),
          style: const TextStyle(
              color: PmColors.ink, fontSize: 12, fontWeight: FontWeight.w700),
        ),
      ),
    );
  }
}

class ErrorBox extends StatelessWidget {
  final String text;
  const ErrorBox(this.text, {super.key});

  @override
  Widget build(BuildContext context) => PmCard(
        color: PmColors.rose,
        padding: const EdgeInsets.all(12),
        child: Row(
          children: [
            const Icon(Icons.error_outline, color: PmColors.red),
            const SizedBox(width: 10),
            Expanded(
                child: Text(text, style: const TextStyle(color: PmColors.red))),
          ],
        ),
      );
}
