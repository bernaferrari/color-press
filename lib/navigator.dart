import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import 'blocs/blocs.dart';
import 'example/screens/about.dart';
import 'example/screens/export_colors.dart';
import 'gradient.dart';
import 'screen_colors_compare/colors_compare_screen.dart';
import 'screen_single_color/screen_single.dart';
import 'studio/studio.dart';

class const ColorPressApp({super.key, final GlobalKey<ScaffoldMessengerState>? messenger}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) => MaterialApp(
    scaffoldMessengerKey: messenger,
    title: 'Color Press',
    debugShowCheckedModeBanner: false,
    theme: ThemeData(
      fontFamily: 'Jakarta',
      scaffoldBackgroundColor: const Color(0xfffdfcf9),
      colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xff222226)).copyWith(
        primary: const Color(0xff202023),
        surface: const Color(0xfffdfcf9),
        onSurface: const Color(0xff202023),
      ),
      iconButtonTheme: const IconButtonThemeData(style: ButtonStyle(iconSize: WidgetStatePropertyAll(20))),
      dividerColor: const Color(0xffe5e4df),
    ),
    home: const Studio(),
    routes: {
      '/gradient': (_) => const GradientScreen(),
      '/settings': (context) => AboutScreen(toExportPage: () => Navigator.pushNamed(context, '/colorExport')),
      '/colorExport': (_) => const ExportColorsScreen(),
      '/singleColor': (_) => const ScreenSingle(),
      '/multiColor': (_) => BlocProvider(
        create: (context) => MultipleContrastCompareCubit(context.read<ColorsCubit>()),
        child: const ColorsCompareScreen(),
      ),
    },
  );
}
