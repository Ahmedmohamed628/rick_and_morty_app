import 'dart:async';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:meta/meta.dart';
import '../../data/model/character_model.dart';
import '../../data/repository/character_repository.dart';

part 'character_state.dart';

class CharacterCubit extends Cubit<CharacterState> {
  CharacterCubit(this._characterRepository)
    : super(const CharacterInitialState()) {
    // Listening to live network changes (WiFi / Mobile Data / None).
    // listen to the internet status (connected or not) after cubit creation.
    _connectivitySubscription = _connectivity.onConnectivityChanged.listen((
      List<ConnectivityResult> results,
    ) {
      // 1- no internet? return and don't complete
      if (results.contains(ConnectivityResult.none)) return;

      // 2- in case there is internet (connection returned), check on the states to get the data automatic
      if ((isNetworkErrorLocked && allCharactersList.isNotEmpty) ||
          (allCharactersList.isEmpty && state is CharacterFailureState)) {
        isNetworkErrorLocked = false; // Unlock the safety flag
        getCharactersFunction(); // Auto-request the next page or the first page immediately
      }
    });
  }

  // --- memory clean up ---
  @override
  Future<void> close() {
    // Cancel connectivity subscription to prevent memory leaks (after cubit destruction => navigate to another screen).
    _connectivitySubscription?.cancel(); // memory leak protection
    return super.close();
  }

  // instance from character repo.
  final CharacterRepository _characterRepository;

  // Instance from connectivity package to check network status.
  final Connectivity _connectivity = Connectivity();

  // Subscription to hold the live network stream and listen to changes.
  StreamSubscription? _connectivitySubscription;

  // Safety flag: if true, blocks scroll listener from sending multiple requests during errors.
  bool isNetworkErrorLocked = false;
  int currentPage = 1;
  List<CharacterModel> allCharactersList =
      []; // the list that have all the characters (before & after pagination)
  bool isPageLoading = false; // to prevent multiple requests at the same time.

  //1- new variables that contain the current filtering status in cubit.
  String? currentName;
  String? currentStatus;
  String? currentSpecies;
  String? currentType;
  String? currentGender;

  Future<void> getCharactersFunction({
    bool isFilter = false,
    String? name,
    String? status,
    String? species,
    String? type,
    String? gender,
  }) async {
    //1- if we reached the end of the pagination (all characters loaded) and the user is not doing filtering,
    // don't send another request to the api because there is no more data to load.
    if (state is CharacterLoadedState &&
        (state as CharacterLoadedState).hasReachedMax &&
        !isFilter)
      return;

    //2- to prevent multiple requests at the same time like pagination (except for the filtering it allows its request).
    //if user pressed on filtering button while the page is still loading, we allow the filtering request to be sent.
    if (isPageLoading && !isFilter) return;

    // if there is previous internet issue return
    if (isNetworkErrorLocked && !isFilter) return;

    //3- at filtering, we reset the page number and the big list to start fresh with the new filter results.
    if (isFilter) {
      currentPage = 1;
      allCharactersList.clear();
      isPageLoading = false;
      isNetworkErrorLocked = false;
      currentName = name;
      currentStatus = status;
      currentSpecies = species;
      currentType = type;
      currentGender = gender;
    }

    //4- to prevent multiple request at the same time (especially for pagination)
    isPageLoading = true;

    //5- loading status according to page number (1 => first page loading, more than 1 => pagination loading)
    if (currentPage == 1) {
      emit(const CharacterFirstPageLoadingState());
    } else {
      emit(
        CharacterPaginationLoadingState(
          oldCharacters: List.from(allCharactersList),
        ),
      );
    }

    // 6- repository calling (taking the current page number).
    final result = await _characterRepository.getCharacters(
      page: currentPage,
      name: currentName,
      status: currentStatus,
      species: currentSpecies,
      type: currentType,
      gender: currentGender,
    );

    // 7- handling success and failure cases using dartZ package (fold method).
    result.fold(
      (failure) {
        // failure case
        isPageLoading = false;
        // request failed? => isNetworkErrorLocked = true, so the scroll won't send many requests
        isNetworkErrorLocked = true;
        emit(CharacterFailureState(errorMessage: failure.message));
      },
      (responseModel) {
        // success case
        isPageLoading = false;
        // in success => isNetworkErrorLocked = false, so we can send request to server asking for the next page
        isNetworkErrorLocked = false;
        // taking the new characters from the response
        final newCharacters = responseModel.results;

        // is it the last page or not (comparing with the pages in api)
        final bool hasReachedMax = currentPage >= responseModel.info.pages;

        //adding the new characters to the big storage list (allCharactersList)
        allCharactersList.addAll(newCharacters);

        // if we reached the end of pagination we can increase the page number for the next request,
        // and if we didn't don't increase it to prevent sending another request to api.
        if (!hasReachedMax) {
          currentPage++;
        }

        // sending success state to the screen with the big list of characters (allCharactersList).
        emit(
          CharacterLoadedState(
            characters: List.from(allCharactersList),
            hasReachedMax: hasReachedMax,
          ),
        );
      },
    );
  }
}
