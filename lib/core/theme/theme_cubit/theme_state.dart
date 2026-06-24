part of 'theme_cubit.dart';

// no need for sealed class because we have only one state which is themeMode
class ThemeState extends Equatable {
  final ThemeMode themeMode;

  const ThemeState({required this.themeMode});

  @override
  List<Object?> get props => [themeMode];
}
