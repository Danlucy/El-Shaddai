import 'package:constants/constants.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gap/gap.dart';
import 'package:go_router/go_router.dart';
import 'package:mobile/features/profile/widget/role_display.dart';
import 'package:mobile/features/user_management/controller/user_management_controller.dart';
import 'package:models/models.dart';
import 'package:util/util.dart';
import 'package:url_launcher/url_launcher.dart';

import 'package:mobile/core/widgets/confirm_dialog.dart';
import 'package:mobile/features/auth/controller/auth_controller.dart';
import 'package:mobile/features/home/widgets/general_drawer.dart';
import 'package:mobile/features/profile/controller/profile_controller.dart';
import 'package:mobile/features/profile/widget/profile_text_field_widgets.dart';

class ProfileScreen extends ConsumerStatefulWidget {
  const ProfileScreen({super.key, this.userModel});
  final UserModel? userModel;

  @override
  ConsumerState createState() => _ProfileScreenState();
}

class _ProfileScreenState extends ConsumerState<ProfileScreen> {
  int? editableFieldIndex;

  List<String> getNullableStringFields() {
    if (widget.userModel == null) return [];

    // Manually define required fields using constants
    var requiredFields = {
      UserModel.fields.email,
      UserModel.fields.name,
      UserModel.fields.uid,
      UserModel.fields.roles,
      UserModel.fields.imageUrl,
      UserModel.fields.fcmToken,
    };

    return widget.userModel!
        .toJson()
        .entries
        .where(
          (entry) =>
              !requiredFields.contains(entry.key) && // Exclude required fields
              (entry.value == null || entry.value is String?),
        ) // Keep only nullable String fields
        .map((entry) => entry.key)
        .toList();
  }

  @override
  Widget build(BuildContext context) {
    final user = ref.watch(userProvider).value;
    final userDataState = ref.watch(
      profileControllerProvider(widget.userModel?.uid),
    );
    final bool ableToEdit =
        user?.uid == widget.userModel?.uid ||
        user?.currentRole(ref) == UserRole.admin;
    return Scaffold(
      appBar: AppBar(
        title: const Text('Profile'),
        actions: [
          IconButton(
            icon: const Icon(Icons.close),
            onPressed: () {
              GoRouter.of(context).pop(); // Use GoRouter.of(context).pop()
            },
          ),
        ],
      ),
      drawer: const GeneralDrawer(),
      body: userDataState.when(
        loading: () => const Center(
          child: CircularProgressIndicator(),
        ), // ✅ Single Loading Indicator
        error: (error, stack) =>
            const Center(child: Text('Error loading profile')),
        data: (userData) => widget.userModel != null
            ? Padding(
                padding: const EdgeInsets.all(16.0),
                child: SingleChildScrollView(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      Stack(
                        alignment: AlignmentGeometry.bottomCenter,
                        children: [
                          ProfileImage(
                            radius: 70,
                            uid: widget.userModel?.uid,
                            ableToEdit:
                                user?.uid == widget.userModel?.uid ||
                                user?.currentRole(ref) == UserRole.admin,
                          ),
                          Transform.translate(
                            offset: Offset(0, 15),
                            child: RoleDisplayWidget(
                              role: widget.userModel?.currentRole(ref),
                            ),
                          ),
                        ],
                      ),
                      Gap(20),
                      Text(
                        widget.userModel!.name,
                        style: const TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      TextButton(
                        onPressed: () async {
                          try {
                            final opened = await launchUrl(
                              Uri(
                                scheme: 'mailto',
                                path: widget.userModel!.email,
                              ),
                            );
                            if (!opened && context.mounted) {
                              showFailureSnackBar(
                                context,
                                'Could not open email app',
                              );
                            }
                          } catch (_) {
                            if (context.mounted) {
                              showFailureSnackBar(
                                context,
                                'Could not open email app',
                              );
                            }
                          }
                        },
                        child: Text(widget.userModel!.email),
                      ),

                      /// ✅ **Pass `userData` to all fields after loading**
                      ...getNullableStringFields().map((field) {
                        final isPhoneNumber =
                            field == UserModel.fields.phoneNumber;
                        final index = getNullableStringFields().indexOf(field);

                        return Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              UserModelX.getLabel(field),
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            Padding(
                              padding: const EdgeInsets.only(bottom: 25.0),
                              child: EditableTextField(
                                uid: widget
                                    .userModel!
                                    .uid, // Ensure it's the viewed user's uid
                                fieldName: field,
                                isEditable: editableFieldIndex == index,
                                isPhoneFormat: isPhoneNumber,

                                onEdit: () {
                                  setState(() {
                                    editableFieldIndex =
                                        (editableFieldIndex == index)
                                        ? null
                                        : index;
                                  });
                                },
                                ableToEdit: ableToEdit,
                                userData: userData,
                              ),
                            ),
                          ],
                        );
                      }),
                      if (user?.uid == widget.userModel!.uid)
                        OutlinedButton(
                          onPressed: () {
                            showDialog(
                              context: context, // Use the screen's context
                              builder: (dialogContext) {
                                // Named dialogContext for clarity
                                return GestureDetector(
                                  onTap: () {
                                    GoRouter.of(dialogContext).pop();
                                  },
                                  child: AlertDialog(
                                    backgroundColor: Colors.transparent,
                                    content: GestureDetector(
                                      onTap:
                                          () {}, // Prevent dialog from closing on content tap
                                      child: ConfirmDialog(
                                        title: 'Delete Account',
                                        confirmText: 'Delete',
                                        description:
                                            'Are you sure you want to delete your Account?',
                                        cancelText: 'Cancel',
                                        confirmAction: () {
                                          ref
                                              .read(
                                                userManagementControllerProvider
                                                    .notifier,
                                              )
                                              .deleteUserAccount(
                                                context,
                                                user!.uid,
                                              ); // Pass screen context
                                          GoRouter.of(
                                            dialogContext,
                                          ).pop(); // Pop dialog after action
                                        },
                                      ),
                                    ),
                                  ),
                                );
                              },
                            );
                          },
                          child: const Text(
                            'Delete Account',
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              color: Colors.red,
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              )
            : const Center(
                child: Text(
                  'User Not Found \nCheck Internet Connection',
                  textAlign: TextAlign.center,
                  style: errorStyle,
                ),
              ),
      ),
    );
  }
}
