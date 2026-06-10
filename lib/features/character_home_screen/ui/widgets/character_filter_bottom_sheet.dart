import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../logic/character_cubit/character_cubit.dart';

class CharacterFilterBottomSheet extends StatefulWidget {
  const CharacterFilterBottomSheet({super.key});

  @override
  State<CharacterFilterBottomSheet> createState() =>
      _CharacterFilterBottomSheetState();
}

class _CharacterFilterBottomSheetState
    extends State<CharacterFilterBottomSheet> {
  // متغيرات مؤقتة لحفظ الاختيارات داخل الـ Bottom Sheet قبل الضغط على Apply
  String? selectedStatus;
  String? selectedGender;
  final TextEditingController _speciesController = TextEditingController();
  final TextEditingController _typeController = TextEditingController();

  // الخيارات المتاحة حسب الـ API لـ Rick and Morty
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
    // 📡 بنقرأ الحالات الحالية المتسيفة في الكيوبت عشان لو اليوزر كان مفلتر قبل كدة نثبتها له في الـ UI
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
    return GestureDetector(
      onTap: () => FocusScope.of(context).unfocus(),
      child: Container(
        padding: EdgeInsets.only(
          top: 24,
          left: 20,
          right: 20,
          bottom:
              MediaQuery.of(context).viewInsets.bottom +
              24, // حماية من كيبورد الموبايل عند الكتابة
        ),
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
        ),
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              // هيدر الـ Bottom Sheet
              _buildHeader(context),
              const Divider(height: 30, thickness: 0.5),

              // 1. قسم الـ Status
              _buildSectionTitle('Status'),
              const SizedBox(height: 8),
              // _buildStatusFilter(),
              _buildChipFilter(
                options: statusOptions,
                selectedValue: selectedStatus,
                onSelected: (newValue) {
                  setState(() {
                    selectedStatus = newValue; // تحديث الـ Status
                  });
                },
              ),
              const SizedBox(height: 20),

              // 2. قسم الـ Gender
              _buildSectionTitle('Gender'),
              const SizedBox(height: 8),
              // _buildGenderFilter(),
              _buildChipFilter(
                options: genderOptions,
                selectedValue: selectedGender,
                onSelected: (newValue) {
                  setState(() {
                    selectedGender = newValue; // تحديث الـ Gender
                  });
                },
              ),
              const SizedBox(height: 20),

              // 3. قسم الـ Species (Text Field نظيف)
              _buildSectionTitle('Species'),
              const SizedBox(height: 8),
              _buildInputField(
                controller: _speciesController,
                hint: 'e.g. Human, Alien',
              ),
              const SizedBox(height: 20),

              // 4. قسم الـ Type (Text Field نظيف)
              _buildSectionTitle('Type'),
              const SizedBox(height: 8),
              _buildInputField(
                controller: _typeController,
                hint: 'e.g. Parasite, Superhuman',
              ),
              const SizedBox(height: 30),

              // أزرار التحكم (Reset & Apply)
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
        const Text(
          'Filter Characters',
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
            color: Colors.black87,
          ),
        ),
        IconButton(
          onPressed: () {
            FocusScope.of(context).unfocus();
            Navigator.pop(context);
          },
          icon: const Icon(Icons.close, color: Colors.black45),
        ),
      ],
    );
  }

  Widget _buildSectionTitle(String title) {
    return Text(
      title,
      style: const TextStyle(
        fontSize: 15,
        fontWeight: FontWeight.bold,
        color: Colors.black54,
      ),
    );
  }

  // // Chips لفلترة الـ Status
  // Widget _buildStatusFilter() {
  //   return Wrap(
  //     spacing: 10,
  //     children: statusOptions.map((status) {
  //       final isSelected = selectedStatus?.toLowerCase() == status.toLowerCase();
  //       return ChoiceChip(
  //         label: Text(status),
  //         selected: isSelected,
  //         selectedColor: Colors.deepPurple.withOpacity(0.2),
  //         checkmarkColor: Colors.deepPurple,
  //         labelStyle: TextStyle(
  //           color: isSelected ? Colors.deepPurple : Colors.black87,
  //           fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
  //         ),
  //         onSelected: (selected) {
  //           setState(() {
  //             selectedStatus = selected ? status : null;
  //           });
  //         },
  //       );
  //     }).toList(),
  //   );
  // }
  //
  // // Chips لفلترة الـ Gender
  // Widget _buildGenderFilter() {
  //   return Wrap(
  //     spacing: 10,
  //     children: genderOptions.map((gender) {
  //       final isSelected = selectedGender?.toLowerCase() == gender.toLowerCase();
  //       return ChoiceChip(
  //         label: Text(gender),
  //         selected: isSelected,
  //         selectedColor: Colors.deepPurple.withOpacity(0.2),
  //         checkmarkColor: Colors.deepPurple,
  //         labelStyle: TextStyle(
  //           color: isSelected ? Colors.deepPurple : Colors.black87,
  //           fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
  //         ),
  //         onSelected: (selected) {
  //           setState(() {
  //             selectedGender = selected ? gender : null;
  //           });
  //         },
  //       );
  //     }).toList(),
  //   );
  // }
  Widget _buildChipFilter({
    required List<String> options, // لستة الاختيارات (Status أو Gender)
    required String?
    selectedValue, // القيمة المختارة حالياً المتسيفة في الـ State
    required ValueChanged<String?>
    onSelected, // الدالة اللي هتقولنا نحدث أنهي متغير برة
  }) {
    return Wrap(
      spacing: 10,
      children:
          options.map((option) {
            final isSelected =
                selectedValue?.toLowerCase() == option.toLowerCase();
            return ChoiceChip(
              label: Text(option),
              selected: isSelected,
              selectedColor: Colors.deepPurple.withOpacity(0.2),
              checkmarkColor: Colors.deepPurple,
              labelStyle: TextStyle(
                color: isSelected ? Colors.deepPurple : Colors.black87,
                fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
              ),
              onSelected: (selected) {
                // بنباصي القيمة الجديدة للدالة اللي جاية من برة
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
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: const TextStyle(color: Colors.black26, fontSize: 14),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 12,
        ),
        filled: true,
        fillColor: Colors.grey[100],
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
        // زرار تصفية كل الفلاتر (Reset)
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
              // بننادي الكيوبت يصفر الفلترة ويجيب الداتا الأصلية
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
            child: const Text(
              'Reset All',
              style: TextStyle(
                color: Colors.black54,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ),
        const SizedBox(width: 12),
        // زرار تطبيق الفلتر (Apply)
        Expanded(
          child: ElevatedButton(
            onPressed: () {
              final cubit = context.read<CharacterCubit>();
              FocusScope.of(context).unfocus();
              // 🚀 تنفيذ الفلترة عن طريق استدعاء دالة الكيوبت وتمرير الداتا المؤقتة
              cubit.getCharactersFunction(
                isFilter: true,
                name: cubit.currentName,
                // بنحافظ على اسم البحث المكتوب في الـ Search Bar
                status: selectedStatus,
                gender: selectedGender,
                species:
                    _speciesController.text.trim().isEmpty
                        ? null
                        : _speciesController.text.trim(),
                type:
                    _typeController.text.trim().isEmpty
                        ? null
                        : _typeController.text.trim(),
              );
              Navigator.pop(context);
            },
            style: ElevatedButton.styleFrom(
              padding: const EdgeInsets.symmetric(vertical: 14),
              backgroundColor: Colors.deepPurple,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            child: const Text(
              'Apply Filter',
              style: TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ),
      ],
    );
  }
}
