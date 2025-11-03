import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:iconsax/iconsax.dart';

import '../cubit/navigation_cubit.dart';
import '../../home/view/home_page.dart';
import '../../note_capture/view/capture_page.dart';
import '../../settings/view/settings_page.dart';
import '../../explore/view/explore_page.dart';

class MainNavigationPage extends StatelessWidget {
  const MainNavigationPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => NavigationCubit(),
      child: BlocBuilder<NavigationCubit, NavigationState>(
        builder: (context, state) {
          final pages = [
            const HomePage(),
            const ExplorePage(),
            const CapturePage(),
            const SettingsPage(),
          ];

          return Scaffold(
            body: pages[state.index],
            bottomNavigationBar: BottomNavigationBar(
              currentIndex: state.index,
              onTap: (index) =>
                  context.read<NavigationCubit>().changeTab(index),
              selectedItemColor: Theme.of(context).colorScheme.primary,
              unselectedItemColor: Colors.grey,
              type: BottomNavigationBarType.fixed,
              items: const [
                BottomNavigationBarItem(
                  icon: Icon(Iconsax.home),
                  label: 'Home',
                ),
                BottomNavigationBarItem(
                  icon: Icon(Iconsax.discover),
                  label: 'Explore',
                ),
                BottomNavigationBarItem(
                  icon: Icon(Iconsax.microphone_2),
                  label: 'Capture',
                ),
                BottomNavigationBarItem(
                  icon: Icon(Iconsax.setting_2),
                  label: 'Settings',
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
