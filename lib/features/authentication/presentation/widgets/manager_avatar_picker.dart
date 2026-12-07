import 'dart:io';

import 'package:flutter/material.dart';
import 'package:hr_app/core/extensions/extensions.dart';
import 'package:hr_app/core/utils/image_picker_helper.dart';

class ManagerAvatarPicker extends StatelessWidget {
  final File? image;
  final ValueChanged<File> onImagePicked;

  const ManagerAvatarPicker({
    required this.image,
    required this.onImagePicked,
    super.key,
  });

  Future<void> _handlePick(BuildContext context) async {
    final picked = await ImagePickerHelper.pickAndCropImage(context: context);
    if (picked != null) {
      onImagePicked(picked);
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return Semantics(
      button: true,
      label: image != null ? 'تغيير الصورة الشخصية' : 'إضافة صورة شخصية',
      child: GestureDetector(
        onTap: () => _handlePick(context),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Stack(
              clipBehavior: Clip.none,
              children: [
                Container(
                  width: 96,
                  height: 96,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: colors.surfaceContainer,
                    border: Border.all(
                      color: image != null ? colors.primary : colors.border,
                      width: 1.5,
                    ),
                  ),
                  child: ClipOval(
                    child: image != null
                        ? Image.file(
                            image!,
                            width: 96,
                            height: 96,
                            fit: BoxFit.cover,
                          )
                        : Center(
                            child: Icon(
                              Icons.person_outline_rounded,
                              size: 48,
                              color: colors.primary.withValues(alpha: 0.7),
                            ),
                          ),
                  ),
                ),
                Positioned(
                  bottom: 0,
                  right: 0,
                  child: Container(
                    width: 32,
                    height: 32,
                    decoration: BoxDecoration(
                      color: colors.primary,
                      shape: BoxShape.circle,
                      border: Border.all(color: colors.background, width: 2),
                    ),
                    child: const Icon(
                      Icons.camera_alt_rounded,
                      size: 16,
                      color: Color(0xFF0B0D14),
                    ),
                  ),
                ),
              ],
            ),
            8.ph,
            Text(
              image != null ? 'تغيير الصورة الشخصية' : 'إضافة صورة شخصية *',
              style: context.typography.labelMedium.copyWith(
                color: image != null
                    ? context.colors.primary
                    : context.colors.textSecondary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
