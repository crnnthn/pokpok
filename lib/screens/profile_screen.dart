import 'package:client/theme/app_colors.dart';
import 'package:client/theme/app_texts_sizes.dart';
import 'package:client/widgets/emojie_list_choice.dart';
import 'package:client/widgets/text_input.dart';
import 'package:flutter/material.dart';
import 'package:client/services/profile_service.dart';
import 'package:go_router/go_router.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final nicknameController = TextEditingController();

  String? selectedEmoji;

  @override
  void dispose() {
    nicknameController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Padding(
          padding: EdgeInsetsGeometry.all(25),
          child: Align(
            alignment: Alignment.topLeft,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  "Bienvenue sur",
                  style: TextStyle(
                    color: AppColors.text,
                    fontSize: AppTextSizes.title,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Row(
                  children: [
                    Text(
                      "Pok",
                      style: TextStyle(
                        color: AppColors.text,
                        fontSize: AppTextSizes.title,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Text(
                      "Pok",
                      style: TextStyle(
                        color: AppColors.primary,
                        fontSize: AppTextSizes.title,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
                Padding(
                  padding: EdgeInsets.symmetric(vertical: 12),
                  child: Text(
                    "Pas de compte : choisis un pseudo et un avatar, c'est tout.",
                    style: TextStyle(
                      color: AppColors.secondaryText,
                      fontSize: AppTextSizes.text,
                    ),
                  ),
                ),
                TextInput(controller: nicknameController),
                SizedBox(height: 12),
                Expanded(
                  child: EmojieListChoice(
                    selectedEmoji: selectedEmoji,
                    onEmojiSelected: (emoji) {
                      setState(() {
                        selectedEmoji = emoji;
                      });
                    },
                  ),
                ),
                Padding(
                  padding: EdgeInsets.only(top: 15, bottom: 5),
                  child: SizedBox(
                    width: double.infinity,
                    height: 45,
                    child: ElevatedButton(
                      onPressed: () async {
                        final nickname = nicknameController.text.trim();
                        final emoji = selectedEmoji;

                        if (nickname.isEmpty || emoji == null) {
                          return;
                        }

                        await ProfileService().createProfile(
                          nickname: nickname,
                          emoji: emoji,
                        );

                        if (!context.mounted) return;

                        context.go('/rules');
                      },
                      child: Text(
                        'Continuer',
                        style: TextStyle(
                          fontSize: AppTextSizes.body,
                          color: AppColors.background,
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
