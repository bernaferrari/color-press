import 'package:material_ui/material_ui.dart';
import 'package:google_fonts/google_fonts.dart';

class const PageHeader({
  required final String title,
  required final String subtitle,
  final bool isFeather = false,
  final IconData? iconData,
  super.key,
}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final Color primary = Theme.of(context).colorScheme.primary;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        const SizedBox(height: 24),
        Column(
          mainAxisAlignment: MainAxisAlignment.start,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (iconData != null)
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(shape: BoxShape.circle, color: primary.withValues(alpha: 0.10)),
                child: Icon(iconData, color: primary, size: isFeather ? 22 : 24),
              ),
            Text(
              title,
              style: Theme.of(context).textTheme.headlineMedium!.copyWith(fontWeight: FontWeight.w600, color: primary),
            ),
          ],
        ),
        Text(
          subtitle,
          style: GoogleFonts.hind(fontSize: 16, textStyle: TextStyle(color: primary)),
        ),
        const SizedBox(height: 8),
        Container(
          width: double.infinity,
          height: 4,
          decoration: BoxDecoration(color: primary, borderRadius: BorderRadius.circular(16)),
        ),
      ],
    );
  }
}
