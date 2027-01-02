import 'dart:async';

import 'package:constants/constants.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:intl_phone_field/intl_phone_field.dart';
import 'package:intl_phone_field/phone_number.dart';
import 'package:mobile/features/profile/controller/profile_controller.dart';
import 'package:models/models.dart';
import 'package:phone_numbers_parser/phone_numbers_parser.dart' as dad;
import 'package:util/util.dart';

class EditableTextField extends ConsumerStatefulWidget {
  final String fieldName;
  final bool isEditable;
  final bool isPhoneFormat;
  final VoidCallback onEdit;
  final String? uid;
  final bool ableToEdit;
  final Map<String, dynamic> userData; // ✅ Pass data instead of refetching

  const EditableTextField({
    super.key,
    required this.fieldName,
    required this.ableToEdit,
    required this.uid,
    required this.isEditable,
    required this.onEdit,
    required this.userData,
    required this.isPhoneFormat, // ✅ Accept data from parent
  });

  @override
  EditableTextFieldState createState() => EditableTextFieldState();
}

class EditableTextFieldState extends ConsumerState<EditableTextField> {
  late TextEditingController _controller;
  late FocusNode _focusNode;
  String _initialText = '';
  String _currentValue = ''; // Store the current value (phone number or text)
  String _initialCountryCode = 'MY'; // Default to Malaysia
  String _initialPhoneNumber = '';

  Timer? _debounceTimer; // For debouncing text input

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController();
    _focusNode = FocusNode();

    // ✅ Set initial text from passed userData
    _initialText = widget.userData[widget.fieldName]?.toString() ?? '';
    _currentValue = _initialText; // Initialize with initial value

    if (widget.isPhoneFormat) {
      if (_initialText.isNotEmpty) {
        try {
          final parsedPhoneNumber = dad.PhoneNumber.parse(_initialText);
          _initialCountryCode = parsedPhoneNumber.isoCode.name;
          _initialPhoneNumber = parsedPhoneNumber.nsn;
        } catch (e) {
          debugPrint('Error parsing phone number: $e'); // Use debugPrint
          // Handle the error (e.g., set default country code or show a message)
          _initialCountryCode = 'MY'; // Default to Malaysia if parsing fails
          _initialPhoneNumber = _initialText; // Use the full number as fallback
        }
      }
      _controller.text =
          _initialPhoneNumber; // Set the national number to the controller
    } else {
      _controller.text = _initialText;
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    _focusNode.dispose();
    _debounceTimer?.cancel(); // Cancel the timer when the widget is disposed
    super.dispose();
  }

  void saveField() {
    final newValue = _currentValue.trim();
    if (newValue != _initialText && widget.uid != null) {
      ref
          .read(
            profileControllerProvider(widget.uid!).notifier,
          ) // Ensure correct uid
          .updateUserField(widget.fieldName, newValue);
      _initialText = newValue;
    }
  }

  void _onTextChanged(String newValue) {
    _currentValue = newValue; // Store the text value immediately

    _scheduleSave();
  }

  void _scheduleSave() {
    // Cancel any existing timer
    _debounceTimer?.cancel();

    // Set a new timer
    _debounceTimer = Timer(const Duration(milliseconds: 400), () {
      // Only save if the field is currently editable
      if (widget.isEditable) {
        saveField(); // Save after 700ms of no further typing
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    if (widget.isPhoneFormat) {
      return IntlPhoneField(
        controller: _controller,
        focusNode: _focusNode,
        onCountryChanged: (countryCode) {
          if (!widget.ableToEdit) return;
          // When the country code changes, rebuild the complete phone number
          // using the current national number and the new country code.
          PhoneNumber number = PhoneNumber(
            countryCode: countryCode.dialCode,
            countryISOCode: countryCode.code,
            number: _controller.text,
          );
          _currentValue = number.completeNumber;
          saveField(); // Save immediately on country change
        },
        onChanged: (number) {
          if (!widget.ableToEdit) return;
          _currentValue = number.completeNumber; // Store the full number
          _scheduleSave();
        },
        initialCountryCode: _initialCountryCode,
        initialValue: _initialPhoneNumber,
        autovalidateMode: AutovalidateMode.disabled,
        disableLengthCheck: true,
        readOnly: !widget.isEditable,
        showCountryFlag: true,
        decoration: InputDecoration(
          border: const OutlineInputBorder(),
          contentPadding: const EdgeInsets.symmetric(horizontal: 8),
          suffixIcon: widget.ableToEdit
              ? IconButton(
                  padding: EdgeInsets.zero,
                  iconSize: 16,
                  onPressed: widget.onEdit, // Simply call onEdit
                  icon: const Icon(Icons.edit),
                )
              : null,
        ),
      );
    } else {
      return TextField(
        controller: _controller,
        maxLines: null,
        focusNode: _focusNode,
        onChanged: widget.ableToEdit
            ? _onTextChanged // Use the debounced handler only if editable
            : null,
        textCapitalization: TextCapitalization.sentences,
        readOnly: !widget.isEditable,
        decoration: InputDecoration(
          border: const OutlineInputBorder(),
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 8,
            vertical: 5,
          ),
          suffixIcon: widget.ableToEdit
              ? IconButton(
                  padding: EdgeInsets.zero,
                  iconSize: 16,
                  onPressed: () {
                    _focusNode.requestFocus(); // Request focus
                    widget.onEdit(); // Toggle edit mode
                  },
                  icon: const Icon(Icons.edit),
                )
              : null,
        ),
      );
    }
  }
}

class ProfileImage extends ConsumerStatefulWidget {
  final String? uid;
  final bool ableToEdit;
  final double radius;
  final String? imageUrl;
  final bool useStream;

  const ProfileImage({
    super.key,
    required this.radius,
    required this.uid,
    required this.ableToEdit,
    this.imageUrl,
    this.useStream = true,
  });

  @override
  ConsumerState<ProfileImage> createState() => _ProfileImageState();
}

class _ProfileImageState extends ConsumerState<ProfileImage> {
  bool _isUpdating = false;

  void _handlePickImage() {
    if (!widget.ableToEdit || _isUpdating) return;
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
    if (!widget.ableToEdit || _isUpdating) return;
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
    if (!widget.useStream) {
      return _ProfileAvatarCircle(
        radius: widget.radius,
        imageUrl: widget.imageUrl,
        isUpdating: false,
      );
    }

    final imageUrlWatcher = ref.watch(
      profileControllerProvider(widget.uid).select(
        (asyncData) => asyncData.whenData(
          (userData) => userData[UserModel.fields.imageUrl] as String?,
        ),
      ),
    );

    return imageUrlWatcher.when(
      data: (imageUrl) {
        final avatar = _ProfileAvatarCircle(
          radius: widget.radius,
          imageUrl: imageUrl,
          isUpdating: _isUpdating,
        );
        if (!widget.ableToEdit) {
          return avatar;
        }
        return GestureDetector(
          onTap: _handlePickImage,
          onLongPress: _handleDeleteImage,
          child: avatar,
        );
      },
      loading: () => SizedBox(
        width: widget.radius * 2,
        height: widget.radius * 2,
        child: const Center(child: CircularProgressIndicator()),
      ),
      error: (error, stack) => _ProfileAvatarCircle(
        radius: widget.radius,
        imageUrl: null,
        isUpdating: false,
      ),
    );
  }
}

class _ProfileAvatarCircle extends StatelessWidget {
  final double radius;
  final String? imageUrl;
  final bool isUpdating;

  const _ProfileAvatarCircle({
    required this.radius,
    required this.imageUrl,
    required this.isUpdating,
  });

  @override
  Widget build(BuildContext context) {
    final diameter = radius * 2;
    final hasImage = imageUrl != null && imageUrl!.isNotEmpty;

    return DecoratedBox(
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(color: Colors.grey.withOpac(0.5), width: 1.5),
      ),
      child: SizedBox(
        width: diameter,
        height: diameter,
        child: ClipOval(
          child: Stack(
            fit: StackFit.expand,
            children: [
              ColoredBox(
                color: Colors.grey.shade300,
                child: hasImage
                    ? Image.network(
                        imageUrl!,
                        fit: BoxFit.cover,
                        width: diameter,
                        height: diameter,
                        loadingBuilder: (context, child, loadingProgress) {
                          if (loadingProgress == null) return child;
                          return const Center(
                            child: CircularProgressIndicator(strokeWidth: 2),
                          );
                        },
                        errorBuilder: (context, error, stackTrace) => Icon(
                          Icons.person,
                          size: radius,
                          color: Colors.white,
                        ),
                      )
                    : Icon(Icons.person, size: radius, color: Colors.white),
              ),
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
      ),
    );
  }
}

class ProfileJoinedDate extends StatelessWidget {
  final DateTime? createdAt;

  const ProfileJoinedDate({super.key, required this.createdAt});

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
        alignment: WrapAlignment.center,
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
            textAlign: TextAlign.center,
            style: Theme.of(
              context,
            ).textTheme.bodyMedium?.copyWith(color: mutedColor),
          ),
        ],
      ),
    );
  }
}
