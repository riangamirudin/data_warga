import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../bloc/navigation/navigation_bloc.dart';
import '../bloc/navigation/navigation_state.dart';
import '../widgets/bottom_nav_bar.dart';
import 'dashboard_page.dart';
import 'data_page.dart';
import 'laporan_page.dart';
import 'pengaturan_page.dart';
import '../../core/di/injection_container.dart' as di;

class MainPage extends StatelessWidget {
  const MainPage({super.key});

  @override
  Widget build(BuildContext context) {
    // Ensure NavigationBloc is provided
    return BlocProvider(
      create: (context) => di.sl<NavigationBloc>(),
      child: BlocBuilder<NavigationBloc, NavigationState>(
        builder: (context, state) {
          return Scaffold(
            body: IndexedStack(
              index: state.currentIndex,
              children: const [
                DashboardPage(),
                DataPage(),
                LaporanPage(),
                PengaturanPage(),
              ],
            ),
            bottomNavigationBar: const BottomNavBar(),
          );
        },
      ),
    );
  }
}

