import 'package:flutter/material.dart';
import 'package:hr_app/core/extensions/extensions.dart';
import 'package:hr_app/core/shared/widgets/animated_switch.dart';
import 'package:shimmer/shimmer.dart';

/// The interactive fingerprint sign action button on the home dashboard.
class SignActionBox extends StatelessWidget {
  final bool isAttended;
  final bool isSignedOut;
  final bool isLoading;
  final VoidCallback onTap;

  const SignActionBox({
    required this.isAttended,
    required this.isSignedOut,
    required this.isLoading,
    required this.onTap,
    super.key,
  });

  @override
  Widget build(BuildContext context) => Container(
    decoration: BoxDecoration(
      color: context.colors.primary,
      borderRadius: const BorderRadiusDirectional.only(
        topStart: Radius.circular(16),
        bottomStart: Radius.circular(16),
      ),
      border: Border.all(color: context.colors.primary, width: 1.5),
    ),
    clipBehavior: Clip.hardEdge,
    child: (isAttended && isSignedOut)
        ? const Padding(
            padding: EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            child: Icon(
              Icons.domain_verification_outlined,
              color: Color(0xFF0B0D14),
              size: 48,
            ),
          )
        : InkWell(
            onTap: isLoading ? null : onTap,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              child: AnimatedSwitch(
                isFadeTransition: true,
                child: isLoading
                    ? Shimmer.fromColors(
                        baseColor: const Color(0x610B0D14),
                        highlightColor: Colors.white,
                        period: const Duration(milliseconds: 400),
                        child: const Icon(
                          Icons.fingerprint,
                          color: Color(0xFF0B0D14),
                          size: 48,
                        ),
                      )
                    : const Icon(
                        Icons.fingerprint,
                        color: Color(0xFF0B0D14),
                        size: 48,
                      ),
              ),
            ),
          ),
  );
}
