import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:lottie/lottie.dart';
import 'package:skeletonizer/skeletonizer.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/routes.dart';
import '../../../../core/constants/strings.dart';
import '../../../../core/theme/theme_cubit/theme_cubit.dart';
import '../../data/model/character_model.dart';
import '../../logic/character_cubit/character_cubit.dart';
import '../widgets/character_card.dart';
import '../widgets/character_filter_bottom_sheet.dart';
import '../widgets/search_bar_text_field.dart';
import '../widgets/user_image.dart';

// stateful widget because we need to listen to the scroll controller to implement pagination.
class CharacterHomeScreen extends StatefulWidget {
  const CharacterHomeScreen({super.key});

  @override
  State<CharacterHomeScreen> createState() => _CharacterHomeScreenState();
}

class _CharacterHomeScreenState extends State<CharacterHomeScreen> {
  final ScrollController _scrollController = ScrollController();
  Timer? _debounce;

  // to prevent multiple requests (snack bar) when network connection is lost and the user is still scrolling to bottom to load more cards.

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
  }

  @override
  void dispose() {
    _scrollController.removeListener(_onScroll);
    _scrollController.dispose();
    _debounce
        ?.cancel(); // to cancel any pending debounce timer when the widget is disposed, preventing memory leaks and unintended behavior.
    super.dispose();
  }

  void _onScroll() {
    if (!_scrollController.hasClients) return;

    final cubit = context.read<CharacterCubit>();
    final currentState = cubit.state;
    final double lockPosition =
        _scrollController.position.maxScrollExtent * 0.8;

    if (cubit.isNetworkErrorLocked) return;

    if (currentState is CharacterPaginationLoadingState) {
      if (_scrollController.position.pixels > lockPosition) {
        return;
      }
    }

    if (cubit.isPageLoading) return;

    if (currentState is! CharacterPaginationLoadingState &&
        _scrollController.position.pixels >= lockPosition) {
      cubit.getCharactersFunction();
    }
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => FocusScope.of(context).unfocus(),
      // to hide the keyboard when tapping outside the search bar
      child: Scaffold(
        backgroundColor: Theme
            .of(context)
            .scaffoldBackgroundColor,
        appBar: _buildHomeScreenAppBar(context),
        body: BlocConsumer<CharacterCubit, CharacterState>(
          listener: (context, state) {
            if (state is CharacterFailureState) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text('❌ ${state.errorMessage}',
                    style: TextStyle(color: AppColors.lightSurface),
                  ),
                  backgroundColor: AppColors.redColor,
                ),
              );
            }
          },
          builder: (context, state) {
            final cubit = context.read<CharacterCubit>();
            final characters = cubit.allCharactersList;
            // Check if first page loading
            final isFirstPageLoading =
                state is CharacterFirstPageLoadingState ||
                state is CharacterInitialState;
            //Check if loading a new card (Pagination)
            final isPaginationLoading =
                state is CharacterPaginationLoadingState;

            if (!isFirstPageLoading && characters.isEmpty) {
              return Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Lottie.asset('assets/lottie/no_internet.json', width: 250,
                      height: 250,
                      fit: BoxFit.contain,),
                    Text(
                        'No characters found 😢 \n Please check your internet connection.',
                        textAlign: TextAlign.center,
                        style: Theme
                            .of(context)
                            .textTheme
                            .bodyLarge
                    ),
                  ],
                ),
              );
            }

            return _CharactersGrid(
              scrollController: _scrollController,
              characters: characters,
              isFirstPageLoading: isFirstPageLoading,
              isPaginationLoading: isPaginationLoading,
            );
          },
        ),
      ),
    );
  }

  //appbar with user name, profile picture, search bar and filter button
  PreferredSizeWidget _buildHomeScreenAppBar(BuildContext context) {
    return PreferredSize(
      preferredSize: const Size.fromHeight(140),
      child: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Hello', style: Theme
                .of(context)
                .textTheme
                .bodySmall),
            SizedBox(height: 2),
            Text(appUserName, style: Theme
                .of(context)
                .textTheme
                .bodyLarge),
          ],
        ),
        actions: [
          BlocBuilder<ThemeCubit, ThemeState>(
            builder: (context, state) {
              return IconButton(
                onPressed: () => context.read<ThemeCubit>().toggleTheme(),
                icon: Icon(
                  state.themeMode == ThemeMode.light
                      ? Icons.dark_mode_outlined
                      : Icons.light_mode_outlined,
                ),
                // Dynamically fetches the text color of the AppBar title from the current theme
                // to apply it to the icon, ensuring automatic color switching between Light and Dark modes.
                color: Theme
                    .of(context)
                    .appBarTheme
                    .titleTextStyle
                    ?.color,
              );
            },),
          UserImage(imageUrl: 'https://i.pravatar.cc/150?img=33')],
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(50),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
            child: SearchBarTextField(
              onChanged: (query) {
                // if there is an active timer from the previous character, cancel it immediately to reset the debounce delay.
                if (_debounce?.isActive ?? false) _debounce!.cancel();
                _debounce = Timer(const Duration(milliseconds: 350), () {
                  //if user is still typing, we send the search query to filter the list based on it,
                  // and we also reset the other filters to null to avoid any conflict with previous searches or filters.
                  final cubit = context.read<CharacterCubit>();
                  cubit.getCharactersFunction(
                    isFilter: true,
                    name: query.trim().isEmpty ? null : query,
                    status: cubit.currentStatus,
                    species: cubit.currentSpecies,
                    type: cubit.currentType,
                    gender: cubit.currentGender,
                  );
                });
              },
              onFilterTap: () => _showFilterBottomSheet(context),
            ),
          ),
        ),
      ),
    );
  }

  //bottom sheet to show filters options (not implemented yet, just a placeholder)
  void _showFilterBottomSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder:
          (_) => BlocProvider.value(
            value: context.read<CharacterCubit>(),
            child: CharacterFilterBottomSheet(),
          ),
    ).then((_) {
      // to un focus on the keyboard
      FocusManager.instance.primaryFocus?.unfocus();
    });
  }
}

// a separate widget for the characters grid to keep the code organized and readable.
class _CharactersGrid extends StatelessWidget {
  final ScrollController scrollController;
  final List<CharacterModel> characters;
  final bool isFirstPageLoading;
  final bool isPaginationLoading;

  const _CharactersGrid({
    required this.scrollController,
    required this.characters,
    required this.isFirstPageLoading,
    required this.isPaginationLoading,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Expanded(
          child: Skeletonizer(
            enabled: isFirstPageLoading,
            child: GridView.builder(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              controller: scrollController,
              itemCount: isFirstPageLoading ? 6 : characters.length +
                  (isPaginationLoading ? 2 : 0),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                mainAxisSpacing: 10,
                crossAxisSpacing: 10,
                childAspectRatio: 0.7,
              ),
              // Prepare items (cashing) before they appear on screen for smooth scrolling and image loading.
              cacheExtent: 500,
              itemBuilder: (context, index) {
                //1- loading state for the first page: show skeletons and don't try to build the real cards
                if (isFirstPageLoading) {
                  return const CharacterCard(
                    name: 'Loading Character Name',
                    status: 'Alive',
                    species: 'Human',
                    gender: 'Male',
                  );
                }
                //at pagination loading state, the last 2 items will be skeletons, and the rest will be real character cards.
                if (index >= characters.length) {
                  return const Skeletonizer(
                    enabled: true,
                    child: CharacterCard(
                      name: 'Loading More...',
                      status: 'Alive',
                      species: 'Alien',
                      gender: 'Female',
                    ),
                  );
                }
                final character = characters[index];
                return GestureDetector(
                  onTap:
                      () => Navigator.pushNamed(
                        context,
                        Routes.characterDetailsScreen,
                        arguments: character,
                      ),
                  child: CharacterCard(
                    id: character.id,
                    image: character.image,
                    name: character.name,
                    species: character.species,
                    status: character.status,
                    type: character.type,
                    gender: character.gender,
                  ),
                );
              },
            ),
          ),
        ),
      ],
    );
  }
}
