import 'package:equatable/equatable.dart';
import 'package:flutter/material.dart';
import 'package:hydrated_bloc/hydrated_bloc.dart';

part 'theme_state.dart';

// hydrated cubit to save the theme state (light or dark)
class ThemeCubit extends HydratedCubit<ThemeState> {
  ThemeCubit() : super(ThemeState(themeMode: ThemeMode.light));

  // theme toggle function
  void toggleTheme() {
    final newMode =
        state.themeMode == ThemeMode.light ? ThemeMode.dark : ThemeMode.light;

    emit(ThemeState(themeMode: newMode));
  }

  // 1- function that check for a  stored theme or not (at the app initialize), json(map) ==> themeState
  @override
  ThemeState? fromJson(Map<String, dynamic> json) {
    try {
      // get the stored value in json (themeMode)
      final index = json['themeMode'] as int;
      // send the stored value to themeState
      return ThemeState(themeMode: ThemeMode.values[index]);
    } catch (_) {
      //if no stored value return the initial state (light mode)
      return null;
    }
  }

  //2- function that store the state (theme) when the cubit emit a new state,  themeState ==> json(map)
  @override
  Map<String, dynamic>? toJson(ThemeState state) {
    return {
      'themeMode': state.themeMode.index,
    }; // might be index 1 (light) or 2 (dark)
    //ThemeMode is enum class (Enumerated Type),
    // so we can use index to choose (ThemeMode.system [0] / ThemeMode.light [1] / ThemeMode.dark [2])
    // we use index bec memory phone can't understand (ThemeMode.light [dart code]), but understands (json [numbers/string]),
    //so we store its arrangement as (int)
  }
}
