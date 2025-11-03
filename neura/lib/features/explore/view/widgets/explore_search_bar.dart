import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:iconsax/iconsax.dart';
import '../../bloc/explore_bloc.dart';

class ExploreSearchBar extends StatelessWidget implements PreferredSizeWidget {
  const ExploreSearchBar({super.key});

  @override
  Widget build(BuildContext context) {
    return AppBar(
      title: TextField(
        decoration: InputDecoration(
          hintText: 'Search public notes...',
          hintStyle: TextStyle(color: Colors.grey.shade500),
          prefixIcon: Icon(Iconsax.search_normal, color: Colors.grey.shade500),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide.none,
          ),
          filled: true,
          fillColor: Theme.of(context).cardColor,
          contentPadding: EdgeInsets.zero,
        ),
        onChanged: (query) {
          context.read<ExploreBloc>().add(ExploreSearchQueryChanged(query));
        },
      ),
    );
  }

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);
}
