import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/constants/app_colors.dart';
import '../../logic/character_cubit/character_cubit.dart';

class CharacterFilterBottomSheet extends StatefulWidget {
  const CharacterFilterBottomSheet({super.key});

  @override
  State<CharacterFilterBottomSheet> createState() =>
      _CharacterFilterBottomSheetState();
}

class _CharacterFilterBottomSheetState
    extends State<CharacterFilterBottomSheet> {
  // temporary variables to hold the selections inside the bottom sheet before applying filtering
  String? selectedStatus;
  String? selectedGender;
  final TextEditingController _speciesController = TextEditingController();
  final TextEditingController _typeController = TextEditingController();

  final List<String> statusOptions = ['Alive', 'Dead', 'Unknown'];
  final List<String> genderOptions = [
    'Female',
    'Male',
    'Genderless',
    'Unknown',
  ];

  @override
  void initState() {
    super.initState();
    //  بنقرأ الحالات الحالية المتسيفة في الكيوبت عشان لو اليوزر كان مفلتر قبل كدة نثبتها له في الـ UI
    // reading the current selections from the cubit to pre-fill the UI if the user had previously applied filters.
    final cubit = context.read<CharacterCubit>();
    selectedStatus = cubit.currentStatus;
    selectedGender = cubit.currentGender;
    _speciesController.text = cubit.currentSpecies ?? '';
    _typeController.text = cubit.currentType ?? '';
  }

  @override
  void dispose() {
    _speciesController.dispose();
    _typeController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDarkMode = Theme
        .of(context)
        .brightness == Brightness.dark;
    return GestureDetector(
      onTap: () => FocusScope.of(context).unfocus(),
      child: Container(
        padding: EdgeInsets.only(
          top: 24,
          left: 20,
          right: 20,
          bottom: MediaQuery
              .of(context)
              .viewInsets
              .bottom + 24, // protect bottom sheet from keyboard at typing.
        ),
        decoration: BoxDecoration(
          color: isDarkMode ? Theme
              .of(context)
              .cardTheme
              .color : AppColors.lightSurface,
          borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
        ),
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              // Bottom Sheet header
              _buildHeader(context),
              Divider(height: 30, thickness: 0.5, color: Theme
                  .of(context)
                  .hintColor
                  .withOpacity(0.3)),

              // 1- status
              _buildSectionTitle('Status'),
              const SizedBox(height: 8),
              _buildChipFilter(
                options: statusOptions,
                selectedValue: selectedStatus,
                onSelected: (newValue) {
                  setState(() {
                    selectedStatus = newValue; // Status update
                  });
                },
              ),
              const SizedBox(height: 20),

              // 2- gender
              _buildSectionTitle('Gender'),
              const SizedBox(height: 8),
              _buildChipFilter(
                options: genderOptions,
                selectedValue: selectedGender,
                onSelected: (newValue) {
                  setState(() {
                    selectedGender = newValue; // Gender update
                  });
                },
              ),
              const SizedBox(height: 20),

              // 3- species text field
              _buildSectionTitle('Species'),
              const SizedBox(height: 8),
              _buildInputField(
                controller: _speciesController, hint: 'e.g. Human, Alien',),
              const SizedBox(height: 20),

              // 4- type text field
              _buildSectionTitle('Type'),
              const SizedBox(height: 8),
              _buildInputField(controller: _typeController,
                hint: 'e.g. Parasite, Superhuman',),
              const SizedBox(height: 30),

              // Reset & Apply buttons
              _buildActionButtons(context),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text('Filter Characters', style: Theme
            .of(context)
            .textTheme
            .bodyLarge
            ?.copyWith(fontSize: 20),),
        IconButton(
          onPressed: () {
            FocusScope.of(context).unfocus();
            Navigator.pop(context);
          },
          icon: Icon(Icons.close, color: Theme
              .of(context)
              .hintColor),
        ),
      ],
    );
  }

  Widget _buildSectionTitle(String title) {
    return Text(title, style: Theme
        .of(context)
        .textTheme
        .bodyMedium,);
  }

  Widget _buildChipFilter({
    required List<String> options, // (Status or Gender) list
    required String? selectedValue, // current selected value saved in the state
    required ValueChanged<
        String?>onSelected, // call back function decide which variable to update outside the widget
  }) {
    return Wrap(
      spacing: 10,
      children:
          options.map((option) {
            final isSelected = selectedValue?.toLowerCase() ==
                option.toLowerCase();
            return ChoiceChip(
              label: Text(option),
              selected: isSelected,
              selectedColor: AppColors.primaryColor.withOpacity(0.2),
              checkmarkColor: AppColors.primaryColor,
              labelStyle: TextStyle(
                color: isSelected ? AppColors.primaryColor : Theme
                    .of(context)
                    .textTheme
                    .bodyMedium
                    ?.color,
                fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
              ),
              onSelected: (selected) {
                // passing the new value to the callback function from outside
                onSelected(selected ? option : null);
              },
            );
          }).toList(),
    );
  }

  Widget _buildInputField({
    required TextEditingController controller,
    required String hint,
  }) {
    return TextField(
      controller: controller,
      style: Theme
          .of(context)
          .textTheme
          .bodyMedium
          ?.copyWith(color: AppColors.blackColor),
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: const TextStyle(color: Colors.black26, fontSize: 14),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16, vertical: 12,),
        filled: true,
        fillColor: AppColors.darkTextPrimary,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide.none,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide.none,
        ),
      ),
    );
  }

  Widget _buildActionButtons(BuildContext context) {
    return Row(
      children: [
        // Reset button (reset all filters).
        Expanded(
          child: OutlinedButton(
            onPressed: () {
              FocusScope.of(context).unfocus();
              setState(() {
                selectedStatus = null;
                selectedGender = null;
                _speciesController.clear();
                _typeController.clear();
              });
              // calling cubit to reset the filters and fetch the original data
              context.read<CharacterCubit>().getCharactersFunction(
                isFilter: true,
              );
              Navigator.pop(context);
            },
            style: OutlinedButton.styleFrom(
              padding: const EdgeInsets.symmetric(vertical: 14),
              side: const BorderSide(color: Colors.grey),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            child: Text('Reset All', style: TextStyle(color: Theme
                .of(context)
                .hintColor, fontWeight: FontWeight.bold)),
          ),
        ),
        const SizedBox(width: 12),

        // Apply button (for filtering)
        Expanded(
          child: ElevatedButton(
            onPressed: () {
              final cubit = context.read<CharacterCubit>();
              FocusScope.of(context).unfocus();
              // Applying the filter by calling the cubit's function and passing the temporary data
              cubit.getCharactersFunction(
                isFilter: true,
                name: cubit.currentName,
                status: selectedStatus,
                gender: selectedGender,
                // saving the current search name in the search bar
                species: _speciesController.text
                    .trim()
                    .isEmpty ? null : _speciesController.text.trim(),
                type: _typeController.text
                    .trim()
                    .isEmpty ? null : _typeController.text.trim(),
              );
              Navigator.pop(context);
            },
            style: ElevatedButton.styleFrom(
              padding: const EdgeInsets.symmetric(vertical: 14),
              backgroundColor: AppColors.primaryColor,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            child: const Text('Apply Filter', style: TextStyle(
              color: AppColors.lightSurface, fontWeight: FontWeight.bold,),
            ),
          ),
        ),
      ],
    );
  }
}
