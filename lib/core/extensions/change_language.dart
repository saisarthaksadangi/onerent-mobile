 

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:unibooker_classify/core/utils/common_widgets.dart';
import 'package:unibooker_classify/core/extensions/workspace.dart';
import 'package:unibooker_classify/presentation/cubits/common_use/localizations_cubit.dart';
import 'package:unibooker_classify/presentation/widgets/user/project_bar.dart';
 import '../services/data_store.dart';
import '../utils/theme/project_colors.dart';

class ChangeLanguages extends StatefulWidget {
  const ChangeLanguages({super.key});

  @override
  State<ChangeLanguages> createState() => _ChangeLanguagesState();
}

class _ChangeLanguagesState extends State<ChangeLanguages> {
  int _value = 1;

  @override
  void initState() {
    super.initState();
    _value = box.get("lanValue") ?? 1;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: notifires.getbgcolor,
      appBar: CustomAppBars(
          title: "Language",
          backgroundColor: getColorBasedOnActiveModuleId(),
          titleColor: whiteColor),
      body: BlocBuilder<LanguageCubit, LanguageState>(
        builder: (context, state) {
          return Padding(
            padding: const EdgeInsets.all(15),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(16),
              child: Container(
                decoration: BoxDecoration(
                  color: notifires.getbgcolor,
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.08),
                      blurRadius: 12,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: ListView.separated(
                  itemCount: locale.length,
                  physics: const BouncingScrollPhysics(),
                  padding: const EdgeInsets.all(5),
                  itemBuilder: (context, index) {
                    final bool isSelected = index == _value;

                    return _buildLanguageItem(index, isSelected);
                  },
                  separatorBuilder: (context, index) {
                    return Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 10),
                      child: Divider(
                        height: 1,
                        thickness: 1,
                        color:
                            notifires.getwhiteblackColor.withValues(alpha: 0.1),
                      ),
                    );
                  },
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildLanguageItem(int index, bool isSelected) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: () {
          _changeLanguage(context, index);
        },
        borderRadius: BorderRadius.circular(12),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeInOut,
          decoration: BoxDecoration(
            color: isSelected
                ? getColorBasedOnActiveModuleId().withValues(alpha: 0.08)
                : Colors.transparent,
            borderRadius: BorderRadius.circular(12),
            border: isSelected
                ? Border.all(
                    color:
                        getColorBasedOnActiveModuleId().withValues(alpha: 0.3),
                    width: 1.5,
                  )
                : null,
          ),
          padding: const EdgeInsets.symmetric(
            horizontal: 10,
            vertical: 10,
          ),
          child: Row(
            children: [
              // Language flag/icon
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: isSelected
                        ? [
                            getColorBasedOnActiveModuleId()
                                .withValues(alpha: 0.3),
                            getColorBasedOnActiveModuleId()
                                .withValues(alpha: 0.1),
                          ]
                        : [
                            notifires.getwhiteblackColor.withValues(alpha: 0.1),
                            notifires.getwhiteblackColor
                                .withValues(alpha: 0.05),
                          ],
                  ),
                  shape: BoxShape.circle,
                ),
                child: Center(
                  child: Text(
                    locale[index]['name']![0],
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                      color: isSelected
                          ? getColorBasedOnActiveModuleId()
                          : notifires.getwhiteblackColor.withValues(alpha: 0.7),
                    ),
                  ),
                ),
              ),

              const SizedBox(width: 16),

              // Language name
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      locale[index]['name'] ?? "",
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight:
                            isSelected ? FontWeight.w600 : FontWeight.normal,
                        color: notifires.getwhiteblackColor,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      _getLanguageCode(locale[index]['locale']),
                      style: TextStyle(
                        fontSize: 12,
                        color:
                            notifires.getwhiteblackColor.withValues(alpha: 0.5),
                      ),
                    ),
                  ],
                ),
              ),

              // Selection indicator
              AnimatedContainer(
                duration: const Duration(milliseconds: 300),
                width: 24,
                height: 24,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: isSelected
                      ? getColorBasedOnActiveModuleId()
                      : Colors.transparent,
                  border: Border.all(
                    color: isSelected
                        ? getColorBasedOnActiveModuleId()
                        : notifires.getwhiteblackColor.withValues(alpha: 0.3),
                    width: 2,
                  ),
                ),
                child: isSelected
                    ? const Icon(
                        Icons.check,
                        color: Colors.white,
                        size: 16,
                      )
                    : null,
              ),
            ],
          ),
        ),
      ),
    );
  }

  String _getLanguageCode(String? localeCode) {
    if (localeCode == null) return "";
    return localeCode.split('_').first.toUpperCase();
  }

  void _changeLanguage(BuildContext context, int index) {
    context.read<LanguageCubit>().changeLanguage(locale[index]['locale']);
    box.put('lCode', locale[index]['locale']);
    setState(() {
      _value = index;
      box.put("lanValue", _value);
    });

    // Provide subtle haptic feedback
    // HapticFeedback.lightImpact(); // Uncomment if you have haptic feedback package
  }
}
