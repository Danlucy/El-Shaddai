import 'dart:async';
import 'dart:ui';

import 'package:constants/constants.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:intl_phone_field/intl_phone_field.dart';
import 'package:intl_phone_field/phone_number.dart';
import 'package:models/models.dart';
import 'package:phone_numbers_parser/phone_numbers_parser.dart' as parser;
import 'package:url_launcher/url_launcher.dart';
import 'package:util/util.dart';
import 'package:website/features/profile/controller/profile_controller.dart';

/// Editable text field - editing state controlled by parent
class EditableTextField extends ConsumerStatefulWidget {
  final String fieldName;
  final String label;
  final String? uid;
  final bool canEdit;
  final Map<String, dynamic> userData;
  final int maxLines;
  final bool isPhoneFormat;
  final bool isEditing;
  final VoidCallback? onEditPressed;
  final VoidCallback? onSavePressed;

  const EditableTextField({
    super.key,
    required this.fieldName,
    required this.label,
    required this.uid,
    required this.canEdit,
    required this.userData,
    this.maxLines = 1,
    this.isPhoneFormat = false,
    required this.isEditing,
    this.onEditPressed,
    this.onSavePressed,
  });

  @override
  ConsumerState<EditableTextField> createState() => _EditableTextFieldState();
}

class _EditableTextFieldState extends ConsumerState<EditableTextField> {
  late TextEditingController _controller;
  late FocusNode _focusNode;

  String _initialText = '';
  String _currentValue = '';
  String _initialCountryCode = 'MY';
  String _initialPhoneNumber = '';

  Timer? _debounceTimer;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController();
    _focusNode = FocusNode();
    _initializeValues();
  }

  void _initializeValues() {
    _initialText = widget.userData[widget.fieldName]?.toString() ?? '';
    _currentValue = _initialText;

    if (widget.isPhoneFormat && _initialText.isNotEmpty) {
      try {
        final parsed = parser.PhoneNumber.parse(_initialText);
        _initialCountryCode = parsed.isoCode.name;
        _initialPhoneNumber = parsed.nsn;
      } catch (e) {
        _initialCountryCode = 'MY';
        _initialPhoneNumber = _initialText;
      }
      _controller.text = _initialPhoneNumber;
    } else {
      _controller.text = _initialText;
    }
  }

  @override
  void didUpdateWidget(covariant EditableTextField oldWidget) {
    super.didUpdateWidget(oldWidget);
    // When editing starts, request focus
    if (widget.isEditing && !oldWidget.isEditing) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _focusNode.requestFocus();
      });
    }
    // When editing stops, unfocus
    if (!widget.isEditing && oldWidget.isEditing) {
      _focusNode.unfocus();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    _focusNode.dispose();
    _debounceTimer?.cancel();
    super.dispose();
  }

  void _saveField() {
    final newValue = widget.isPhoneFormat
        ? _currentValue
        : _controller.text.trim();
    if (newValue != _initialText && widget.uid != null) {
      ref
          .read(profileControllerProvider(widget.uid!).notifier)
          .updateUserField(widget.fieldName, newValue);
      _initialText = newValue;
    }
  }

  void _onTextChanged(String value) {
    if (!widget.isPhoneFormat) {
      _currentValue = value;
    }
    _debounceTimer?.cancel();
    _debounceTimer = Timer(const Duration(milliseconds: 500), () {
      if (widget.isEditing) _saveField();
    });
  }

  void _handleButtonPress() {
    if (widget.isEditing) {
      _saveField();
      widget.onSavePressed?.call();
    } else {
      widget.onEditPressed?.call();
    }
  }

  Future<void> _openEmail() async {
    try {
      if (await launchUrl(
        Uri(scheme: 'mailto', path: _controller.text.trim()),
      )) {
        return;
      }
    } catch (_) {
      // Show the same message whether the platform rejects or fails to launch.
    }
    if (mounted) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Could not open email app')));
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    final inputDecoration = InputDecoration(
      filled: true,
      fillColor: widget.isEditing
          ? theme.colorScheme.surface.withOpac(0.3)
          : Colors.transparent,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide: BorderSide.none,
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide: BorderSide(color: Colors.white.withOpac(0.1)),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide: BorderSide(color: theme.colorScheme.primary.withOpac(0.5)),
      ),
      contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      hintText: widget.isEditing
          ? 'Enter ${widget.label.toLowerCase()}'
          : 'Not set',
      hintStyle: TextStyle(color: theme.colorScheme.onSurface.withOpac(0.4)),
      counterText: '',
    );

    return ClipRRect(
      borderRadius: BorderRadius.circular(12),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: Colors.white.withOpac(0.2)),
            gradient: LinearGradient(
              colors: [
                theme.colorScheme.surface.withOpac(0.08),
                theme.colorScheme.surface.withOpac(0.04),
              ],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Text(
                      widget.label,
                      maxLines: 3,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.labelLarge?.copyWith(
                        fontWeight: FontWeight.w600,
                        color: theme.colorScheme.primary,
                      ),
                    ),
                  ),
                  if (widget.canEdit)
                    IconButton(
                      icon: Icon(
                        widget.isEditing ? Icons.check : Icons.edit_outlined,
                        size: 18,
                      ),
                      onPressed: _handleButtonPress,
                      tooltip: widget.isEditing ? 'Save' : 'Edit',
                    ),
                ],
              ),
              const SizedBox(height: 8),
              if (widget.isPhoneFormat)
                IntlPhoneField(
                  controller: _controller,
                  focusNode: _focusNode,
                  initialCountryCode: _initialCountryCode,
                  initialValue: _initialPhoneNumber,
                  readOnly: !widget.isEditing,
                  showCountryFlag: true,
                  showDropdownIcon: widget.isEditing,
                  disableLengthCheck: true,
                  autovalidateMode: AutovalidateMode.disabled,
                  style: theme.textTheme.bodyMedium,
                  decoration: inputDecoration,
                  languageCode: 'en',
                  onCountryChanged: (country) {
                    if (!widget.isEditing) return;
                    final number = PhoneNumber(
                      countryCode: country.dialCode,
                      countryISOCode: country.code,
                      number: _controller.text,
                    );
                    _currentValue = number.completeNumber;
                  },
                  onChanged: (phone) {
                    if (!widget.isEditing) return;
                    _currentValue = phone.completeNumber;
                    _onTextChanged(_currentValue);
                  },
                )
              else if (widget.fieldName == UserModel.fields.email &&
                  !widget.isEditing &&
                  _controller.text.trim().isNotEmpty)
                TextButton(onPressed: _openEmail, child: Text(_controller.text))
              else
                TextField(
                  controller: _controller,
                  focusNode: _focusNode,
                  readOnly: !widget.isEditing,
                  maxLines: widget.maxLines,
                  onChanged: widget.isEditing ? _onTextChanged : null,
                  style: theme.textTheme.bodyMedium,
                  decoration: inputDecoration,
                ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Profile avatar backed by Firebase Cloud Storage URL watched via Firestore.
class ProfileImage extends ConsumerStatefulWidget {
  final String? uid;
  final double size;
  final bool canEdit;

  const ProfileImage({
    super.key,
    required this.uid,
    required this.canEdit,
    this.size = 120,
  });

  @override
  ConsumerState<ProfileImage> createState() => _ProfileImageState();
}

class _ProfileImageState extends ConsumerState<ProfileImage> {
  bool _isUpdating = false;

  void _handlePickImage() {
    if (!widget.canEdit || _isUpdating) return;
    unawaited(_pickAndUploadImage());
  }

  Future<void> _pickAndUploadImage() async {
    setState(() => _isUpdating = true);
    try {
      final profileFunction = ref.read(
        profileControllerProvider(widget.uid).notifier,
      );
      final failure = await profileFunction.pickAndSaveImage();
      if (!mounted) return;
      if (failure != null) {
        showFailureSnackBar(context, failure.message);
      }
    } finally {
      if (mounted) {
        setState(() => _isUpdating = false);
      }
    }
  }

  void _handleDeleteImage() {
    if (!widget.canEdit || _isUpdating) return;
    unawaited(_deleteCloudImage());
  }

  Future<void> _deleteCloudImage() async {
    setState(() => _isUpdating = true);
    try {
      final profileFunction = ref.read(
        profileControllerProvider(widget.uid).notifier,
      );
      final failure = await profileFunction.deleteImage();
      if (!mounted) return;
      if (failure != null) {
        showFailureSnackBar(context, failure.message);
      }
    } finally {
      if (mounted) {
        setState(() => _isUpdating = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final imageUrlWatcher = ref.watch(
      profileControllerProvider(widget.uid).select(
        (asyncData) => asyncData.whenData(
          (userData) => userData[UserModel.fields.imageUrl] as String?,
        ),
      ),
    );
    final theme = Theme.of(context);

    return imageUrlWatcher.when(
      data: (imageUrl) {
        final avatar = _WebProfileAvatar(
          size: widget.size,
          imageUrl: imageUrl,
          canEdit: widget.canEdit,
          isUpdating: _isUpdating,
        );
        if (!widget.canEdit) {
          return avatar;
        }
        return MouseRegion(
          cursor: SystemMouseCursors.click,
          child: GestureDetector(
            onTap: _handlePickImage,
            onLongPress: _handleDeleteImage,
            child: avatar,
          ),
        );
      },
      loading: () => SizedBox(
        width: widget.size,
        height: widget.size,
        child: const Center(child: CircularProgressIndicator()),
      ),
      error: (_, __) => Icon(
        Icons.error_outline,
        size: widget.size * 0.5,
        color: theme.colorScheme.error,
      ),
    );
  }
}

class _WebProfileAvatar extends StatelessWidget {
  final double size;
  final String? imageUrl;
  final bool canEdit;
  final bool isUpdating;

  const _WebProfileAvatar({
    required this.size,
    required this.imageUrl,
    required this.canEdit,
    required this.isUpdating,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final hasImage = imageUrl != null && imageUrl!.isNotEmpty;

    final placeholder = ColoredBox(
      color: theme.colorScheme.surface.withOpac(0.3),
      child: Stack(
        alignment: Alignment.center,
        children: [
          Icon(
            Icons.person,
            size: size * 0.5,
            color: theme.colorScheme.onSurface.withOpac(0.5),
          ),
          if (canEdit)
            Positioned(
              bottom: 15,
              child: Icon(
                Icons.camera_alt,
                size: 20,
                color: theme.colorScheme.primary.withOpac(0.8),
              ),
            ),
        ],
      ),
    );

    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(
          color: theme.colorScheme.primary.withOpac(0.3),
          width: 3,
        ),
        boxShadow: [
          BoxShadow(
            color: theme.colorScheme.primary.withOpac(0.2),
            blurRadius: 20,
            spreadRadius: 2,
          ),
        ],
      ),
      child: ClipOval(
        child: Stack(
          fit: StackFit.expand,
          children: [
            if (hasImage)
              Image.network(
                imageUrl!,
                fit: BoxFit.cover,
                width: size,
                height: size,
                loadingBuilder: (context, child, loadingProgress) {
                  if (loadingProgress == null) return child;
                  return const Center(
                    child: CircularProgressIndicator(strokeWidth: 2),
                  );
                },
                errorBuilder: (context, error, stackTrace) => placeholder,
              )
            else
              placeholder,
            if (isUpdating)
              ColoredBox(
                color: Colors.black.withOpac(0.45),
                child: const Center(
                  child: CircularProgressIndicator(strokeWidth: 2.5),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

/// Role display chip
class RoleDisplayWidget extends StatelessWidget {
  final UserRole? role;

  const RoleDisplayWidget({super.key, required this.role});

  @override
  Widget build(BuildContext context) {
    Color roleColor;
    switch (role) {
      case UserRole.admin:
        roleColor = Colors.red.shade300;
        break;
      case UserRole.watchman:
        roleColor = Colors.orange.shade300;
        break;
      case UserRole.watchLeader:
        roleColor = Colors.blue.shade300;
        break;
      case UserRole.intercessor:
        roleColor = Colors.green.shade300;
        break;
      default:
        roleColor = Colors.grey.shade300;
    }

    return ClipRRect(
      borderRadius: BorderRadius.circular(10.0),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 10.0, sigmaY: 5.0),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12.0, vertical: 6.0),
          decoration: BoxDecoration(
            color: Colors.white.withOpac(0.3),
            borderRadius: BorderRadius.circular(10.0),
            border: Border.all(color: Colors.white.withOpac(0.5)),
          ),
          child: Text(
            role?.displayName ?? 'Unknown Role',
            style: (Theme.of(context).textTheme.titleSmall)?.copyWith(
              color: roleColor,
              fontWeight: FontWeight.bold,
              fontSize: 18,
            ),
          ),
        ),
      ),
    );
  }
}

/// Displays when the user's account was created.
class ProfileJoinedDate extends StatelessWidget {
  final DateTime? createdAt;
  final bool centered;

  const ProfileJoinedDate({
    super.key,
    required this.createdAt,
    this.centered = false,
  });

  static final DateFormat _joinedDateFormat = DateFormat('d MMMM yyyy');

  @override
  Widget build(BuildContext context) {
    final joinedAt = createdAt;
    if (joinedAt == null) return const SizedBox.shrink();

    final formattedDate = _joinedDateFormat.format(joinedAt.toLocal());
    final mutedColor = context.colors.onSurfaceVariant;

    return Semantics(
      container: true,
      child: Wrap(
        alignment: centered ? WrapAlignment.center : WrapAlignment.start,
        crossAxisAlignment: WrapCrossAlignment.center,
        spacing: 6,
        runSpacing: 4,
        children: [
          ExcludeSemantics(
            child: Icon(
              Icons.calendar_today_outlined,
              size: 16,
              color: mutedColor,
            ),
          ),
          Text(
            'Joined $formattedDate',
            textAlign: centered ? TextAlign.center : TextAlign.start,
            style: Theme.of(
              context,
            ).textTheme.bodyMedium?.copyWith(color: mutedColor),
          ),
        ],
      ),
    );
  }
}
