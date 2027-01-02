import 'package:constants/constants.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gap/gap.dart';
import 'package:glassmorphism/glassmorphism.dart';
import 'package:go_router/go_router.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:intl/intl.dart';
import 'package:models/models.dart';
import 'package:repositories/repositories.dart';
import 'package:responsive_framework/responsive_framework.dart';
import 'package:share_plus/share_plus.dart';
import 'package:util/util.dart';
import 'package:website/core/utility/launch_google_map.dart';
import 'package:website/core/utility/utility.dart';
import 'package:website/core/widgets/calendar_widget.dart';
import 'package:website/core/widgets/confirm_dialog.dart';
import 'package:website/core/widgets/glass_button.dart';
import 'package:website/core/widgets/loader.dart';
import 'package:website/features/auth/controller/auth_controller.dart';
import 'package:website/features/auth/presentations/login_dialog.dart';
import 'package:website/features/booking/widget/booking_overlap_list.dart';
import 'package:website/features/participant/controller/participant_controller.dart';

import '../provider/booking_provider.dart';

/// A widget that displays the core content for a booking's details.
class BookingDetailsContent extends ConsumerStatefulWidget {
  const BookingDetailsContent({
    super.key,
    required this.booking,
    required this.onOpenOverlap,
  });

  final BookingModel booking;

  /// Opens an overlapping booking. The host decides where, because the list
  /// shows details beside it while the details page is a route of its own.
  final ValueChanged<BookingModel> onOpenOverlap;

  @override
  ConsumerState<BookingDetailsContent> createState() =>
      _BookingDetailsContentState();
}

class _BookingDetailsContentState extends ConsumerState<BookingDetailsContent> {
  @override
  Widget build(BuildContext context) {
    final isDesktop = ResponsiveBreakpoints.of(context).largerThan(TABLET);

    // 1. We use a Stack to separate the Glass Background from the Content
    // This allows the content to determine the height naturally.
    return Stack(
      children: [
        // A. Glass Background (Stretches to fill the stack)
        Positioned.fill(
          child: GlassmorphicContainer(
            width: double.infinity,
            height: double.infinity,
            borderRadius: 20,
            blur: 15,
            border: 2,
            linearGradient: LinearGradient(
              colors: [
                Theme.of(context).colorScheme.surface.withOpac(0.1),
                Theme.of(context).colorScheme.surface.withOpac(0.05),
                Theme.of(context).colorScheme.surface.withOpac(0.05),
              ],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderGradient: LinearGradient(
              colors: [
                Colors.white.withOpac(0.8),

                Colors.white.withOpac(0.1),
                Theme.of(context).colorScheme.surface.withOpac(0.05),
              ],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),
        ),

        // B. Actual Content
        Padding(
          padding: EdgeInsets.all(isDesktop ? 24.0 : 16.0),
          child: ResponsiveRowColumn(
            layout: isDesktop
                ? ResponsiveRowColumnType.ROW
                : ResponsiveRowColumnType.COLUMN,
            rowCrossAxisAlignment: CrossAxisAlignment.start,
            rowSpacing: 40,
            columnSpacing: 20,
            children: [
              // 1. Left/Top Column: Main Details
              ResponsiveRowColumnItem(
                rowFlex: 2,
                child: KeyedSubtree(
                  key: const ValueKey('main_details_column'),
                  child: _MainDetailsColumn(
                    booking: widget.booking,
                    onOpenOverlap: widget.onOpenOverlap,
                  ),
                ),
              ),

              // 2. Right/Bottom Column: Participants
              ResponsiveRowColumnItem(
                rowFlex: 1,
                // IntrinsicHeight ensures the glass container wraps the content snugly
                child: KeyedSubtree(
                  child: IntrinsicHeight(
                    key: const ValueKey('participants_column'),
                    child: Stack(
                      children: [
                        // Inner Glass Background
                        Positioned.fill(
                          child: GlassmorphicContainer(
                            width: double.infinity,
                            height: double.infinity,
                            borderRadius: 20,
                            blur: 15,
                            border: 2,
                            linearGradient: _glassBg(context),
                            borderGradient: _glassBorder(),
                          ),
                        ),
                        // Inner Content
                        _ParticipantsAndActionsColumn(booking: widget.booking),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  LinearGradient _glassBg(BuildContext context) => LinearGradient(
    colors: [
      Theme.of(context).colorScheme.surface.withOpac(0.07),
      Theme.of(context).colorScheme.surface.withOpac(0.05),
      Theme.of(context).colorScheme.surface.withOpac(0.05),
    ],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  LinearGradient _glassBorder() => LinearGradient(
    colors: [Colors.white.withOpac(0.7), Colors.white.withOpac(0.1)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );
}

// -----------------------------------------------------------------------------
// HELPER WIDGETS
// -----------------------------------------------------------------------------

class _MainDetailsColumn extends StatelessWidget {
  const _MainDetailsColumn({
    required this.booking,
    required this.onOpenOverlap,
  });
  final BookingModel booking;
  final ValueChanged<BookingModel> onOpenOverlap;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                booking.title,
                style: Theme.of(context).textTheme.headlineLarge,
                overflow: TextOverflow.ellipsis,
                maxLines: 2,
              ),
            ),
            const Gap(8),
            IconButton(
              padding: const EdgeInsets.all(0),
              onPressed: () async {
                const websiteLink = "https://247.elshaddaiprayeraltar.asia/";
                final String bookingId = booking.id;
                final String linkToShare = '$websiteLink#/booking/$bookingId';

                // Format: "24 March at 9pm"
                // 'd MMMM' = 24 March
                // 'ha' = 9pm (h for 12-hour, a for am/pm)
                final String formattedDate =
                    DateFormat('d MMMM').format(booking.timeRange.start) +
                    " at " +
                    DateFormat(
                      'ha',
                    ).format(booking.timeRange.start).toLowerCase();

                await SharePlus.instance.share(
                  ShareParams(
                    text:
                        'You are invited to join the prayer event "${booking.title}" on $formattedDate.\n\n'
                        'With the EL Shaddai Prayer Altar 24/7 platform, you can conveniently enter the Zoom event with just 1 click:\n'
                        '$linkToShare\n\n'
                        'Please feel free to extend it with your friends.',
                    title: 'Prayer Booking Link',
                  ),
                );
              },
              icon: const Icon(Icons.share_rounded),
            ),
          ],
        ),
        Text(
          'Published by: ${booking.host}',
          style: Theme.of(context).textTheme.titleMedium,
        ),
        const Gap(24),
        // Date and Time Range
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Column(
              children: [
                CalendarWidget(
                  date: booking.timeRange.start,
                  color: Theme.of(context).colorScheme.primary,
                ),
                const Gap(4),
                Text(DateFormat.jm().format(booking.timeRange.start)),
              ],
            ),
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 16.0),
              child: Icon(Icons.arrow_right_alt_outlined, size: 32),
            ),
            Column(
              children: [
                CalendarWidget(
                  date: booking.timeRange.end,
                  color: Theme.of(context).colorScheme.primary,
                ),
                const Gap(4),
                Text(DateFormat.jm().format(booking.timeRange.end)),
              ],
            ),
          ],
        ),
        BookingOverlapList(booking: booking, onOpen: onOpenOverlap),
        const Gap(24),
        // Description
        Text(
          'The Prayer Altar Focus on',
          style: Theme.of(context).textTheme.titleMedium,
        ),
        const Gap(8),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Theme.of(context).colorScheme.secondary.withOpac(0.1),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Text(booking.description),
        ),
        const Gap(24),
        // Location Details
        if (booking.location.address != null) ...[
          Text('Location', style: Theme.of(context).textTheme.titleMedium),
          const Gap(8),
          Row(
            children: [
              const Icon(Icons.location_on, size: 20),
              const Gap(8),
              Expanded(child: Text(booking.location.address!)),
            ],
          ),
        ],
        const Gap(16),
        // Google Map
        if (booking.location.chords != null)
          Column(
            children: [
              ConstrainedBox(
                constraints: const BoxConstraints(maxHeight: 250),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(15),
                  child: GoogleMap(
                    zoomGesturesEnabled: false,
                    initialCameraPosition: CameraPosition(
                      target: booking.location.chords!,
                      zoom: 13,
                    ),
                    markers: {
                      Marker(
                        markerId: const MarkerId("1"),
                        position: booking.location.chords!,
                      ),
                    },
                  ),
                ),
              ),
              const Gap(10),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  OutlinedButton(
                    onPressed: () {
                      booking.location.chords?.openInGoogleMaps();
                    },
                    child: Image.asset(
                      'assets/google_map.png',
                      height: 60,
                      width: 100,
                    ),
                  ),
                  OutlinedButton(
                    onPressed: () {
                      booking.location.chords?.openInWaze();
                    },
                    child: Image.asset(
                      'assets/waze_logo.png',
                      height: 60,
                      width: 100,
                    ),
                  ),
                ],
              ),
            ],
          ),
      ],
    );
  }
}

class _ParticipantsAndActionsColumn extends ConsumerWidget {
  const _ParticipantsAndActionsColumn({super.key, required this.booking});
  final BookingModel booking;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(userProvider).value;

    final participantStream = ref
        .watch(participantRepositoryProvider)
        .getAllParticipants(booking.id);

    final participationFunction = ref.watch(
      participantControllerProvider(booking.id).notifier,
    );

    // 1. If not logged in, show Login lock screen
    if (user == null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(20.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                Icons.lock_outline_rounded,
                size: 48,
                color: Theme.of(context).colorScheme.onSurface.withOpac(0.6),
              ),
              Padding(
                padding: EdgeInsetsGeometry.symmetric(vertical: 15),
                child: Text(
                  'Please login to see the Zoom/Address in order to join the prayer session.',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    color: Theme.of(
                      context,
                    ).colorScheme.onSurface.withOpac(0.8),
                  ),
                ),
              ),
              OutlinedButton(
                onPressed: () {
                  showDialog(
                    context: context,
                    builder: (context) => const GlassLoginDialog(),
                  );
                },
                child: const Text('Register'),
              ),
            ],
          ),
        ),
      );
    }

    void joinMeeting() {
      if (user.currentRole(ref) == UserRole.observer) return;
      launchURL(booking.location.web!);
    }

    return StreamBuilder<List<UserModel>>(
      stream: participantStream,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const SizedBox(height: 200, child: Loader());
        }

        final participants = snapshot.data ?? [];

        // ✅ Check if user is currently in the list
        final bool isJoined = participants.any((p) => p.uid == user.uid);

        // ✅ Check if user is the Host
        final bool isHost = user.uid == booking.userId;

        // ✅ Logic: Show details if Host OR Joined
        final bool canViewDetails =
            isHost || isJoined || user.currentRole(ref).isWatchLeaderOrHigher;

        // ✅ KEY FIX: AnimatedSize wraps the content that changes size
        return AnimatedSize(
          duration: const Duration(milliseconds: 600), // Smooth duration
          curve: Curves.fastOutSlowIn, // Natural physics
          alignment: Alignment.topCenter, // Anchors top, grows down
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
            child: IntrinsicWidth(
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    // --- SECTION A: MEETING INFO (Conditional) ---
                    // Use AnimatedSwitcher for smooth fade between Locked/Unlocked
                    AnimatedSwitcher(
                      duration: const Duration(milliseconds: 400),
                      child: canViewDetails
                          ? Column(
                              key: const ValueKey('unlocked_view'),
                              children: [
                                if (booking.location.web != null) ...[
                                  Text(
                                    'Session Detail',
                                    textAlign: TextAlign.center,
                                    style: Theme.of(
                                      context,
                                    ).textTheme.titleMedium,
                                  ),
                                  const Gap(8),
                                  Row(
                                    mainAxisSize: MainAxisSize.min,
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      // 1. JOIN BUTTON
                                      Flexible(
                                        child: ElevatedButton(
                                          style: ElevatedButton.styleFrom(
                                            padding: const EdgeInsets.symmetric(
                                              horizontal: 16,
                                              vertical: 12,
                                            ),
                                            backgroundColor: Colors.blue,
                                          ),
                                          onPressed: () => joinMeeting(),
                                          child: const Row(
                                            mainAxisSize: MainAxisSize.min,
                                            children: [
                                              Icon(
                                                Icons.videocam_rounded,
                                                color: Colors.white,
                                                size: 20,
                                              ),
                                              Gap(8),
                                              Flexible(
                                                child: Text(
                                                  'Join Zoom',
                                                  style: TextStyle(
                                                    fontSize: 14,
                                                    color: Colors.white,
                                                  ),
                                                  overflow:
                                                      TextOverflow.ellipsis,
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                      ),

                                      // 2. PASSWORD KEY
                                      if (booking.password != null) ...[
                                        const Gap(8),
                                        IconButton(
                                          icon: const Icon(Icons.key),
                                          onPressed: () => showDialog(
                                            context: context,
                                            builder: (context) => Dialog(
                                              child: SizedBox(
                                                width: 350,
                                                height: 60,
                                                child: Stack(
                                                  children: [
                                                    Positioned.fill(
                                                      child: GlassmorphicContainer(
                                                        width: double.infinity,
                                                        height: double.infinity,
                                                        borderRadius: 16,
                                                        blur: 10,
                                                        border: 1,
                                                        linearGradient:
                                                            LinearGradient(
                                                              begin: Alignment
                                                                  .topLeft,
                                                              end: Alignment
                                                                  .bottomRight,
                                                              colors: [
                                                                Colors.white
                                                                    .withOpac(
                                                                      0.2,
                                                                    ),
                                                                Colors.white
                                                                    .withOpac(
                                                                      0.1,
                                                                    ),
                                                              ],
                                                            ),
                                                        borderGradient:
                                                            LinearGradient(
                                                              begin: Alignment
                                                                  .topLeft,
                                                              end: Alignment
                                                                  .bottomRight,
                                                              colors: [
                                                                Colors.white
                                                                    .withOpac(
                                                                      0.5,
                                                                    ),
                                                                Colors.white
                                                                    .withOpac(
                                                                      0.5,
                                                                    ),
                                                              ],
                                                            ),
                                                      ),
                                                    ),
                                                    Center(
                                                      child: SelectableText(
                                                        booking.password ??
                                                            'No Password',
                                                      ),
                                                    ),
                                                  ],
                                                ),
                                              ),
                                            ),
                                          ),
                                        ),
                                      ],
                                    ],
                                  ),
                                  const Gap(16),
                                ],

                                // Host Copy Link
                                if (isHost)
                                  Padding(
                                    padding: const EdgeInsets.only(
                                      bottom: 16.0,
                                    ),
                                    child: GestureDetector(
                                      onTap: () {
                                        Clipboard.setData(
                                          ClipboardData(
                                            text: booking.location.meetingID(),
                                          ),
                                        );
                                        ScaffoldMessenger.of(
                                          context,
                                        ).showSnackBar(
                                          const SnackBar(
                                            content: Text('Meeting ID copied!'),
                                          ),
                                        );
                                      },
                                      child: const Text(
                                        "Click to Copy Zoom ID",
                                        style: TextStyle(
                                          decoration: TextDecoration.underline,
                                          fontSize: 12,
                                          color: Colors.white70,
                                        ),
                                      ),
                                    ),
                                  ),
                              ],
                            )
                          : Container(
                              key: const ValueKey('locked_view'),
                              padding: const EdgeInsets.all(16),
                              decoration: BoxDecoration(
                                color: Colors.black12,
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(color: Colors.white10),
                              ),
                              child: Column(
                                children: [
                                  const Icon(
                                    Icons.lock_clock,
                                    size: 30,
                                    color: Colors.white54,
                                  ),
                                  const Gap(8),
                                  Text(
                                    "Join to view details",
                                    textAlign: TextAlign.center,
                                    style: Theme.of(context).textTheme.bodySmall
                                        ?.copyWith(
                                          color: Colors.white70,
                                          fontStyle: FontStyle.italic,
                                        ),
                                  ),
                                ],
                              ),
                            ),
                    ),

                    const Gap(10),

                    // --- SECTION C: PARTICIPANTS LIST ---
                    Text(
                      'Intercessor',
                      style: TextStyle(
                        foreground: Paint()
                          ..style = PaintingStyle.stroke
                          ..strokeWidth = 1.5
                          ..color = context.colors.primary,
                        fontSize: 20,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    const Gap(8),

                    if (participants.isEmpty)
                      const Padding(
                        padding: EdgeInsets.all(16.0),
                        child: Text('No intercessor yet.'),
                      )
                    else
                      // ✅ KEY FIX 2: Using Column instead of ListView for proper intrinsic sizing
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          for (var i = 0; i < participants.length; i++) ...[
                            if (i > 0) const Divider(),
                            // ✅ KEY FIX 3: AnimatedSwitcher for row insertion/removal
                            AnimatedSwitcher(
                              duration: const Duration(milliseconds: 300),
                              child: ListTile(
                                key: ValueKey(
                                  participants[i].uid,
                                ), // Important!
                                title: Text(
                                  textAlign: TextAlign.start,
                                  participants[i].name,
                                  style: const TextStyle(
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                // Highlight current user
                                tileColor: participants[i].uid == user.uid
                                    ? Colors.white.withOpac(0.1)
                                    : null,
                              ),
                            ),
                          ],
                        ],
                      ),
                    const SizedBox(height: 16),

                    // --- SECTION D: ACTION BUTTONS ---

                    // 1. Join/Leave Button
                    if (isJoined ||
                        (!isHost && user.currentRole(ref) != UserRole.observer))
                      joinButton(
                        user,
                        isJoined,
                        participationFunction,
                        context,
                        ref
                            .watch(participantControllerProvider(booking.id))
                            .isSubmitting,
                      ),

                    // 2. Admin Delete Button
                    if (isHost || user.currentRole(ref) == UserRole.admin)
                      Padding(
                        padding: const EdgeInsets.only(top: 15),
                        child: GlassmorphicButton(
                          backgroundColors: [
                            Theme.of(
                              context,
                            ).colorScheme.errorContainer.withOpac(0.12),
                            Theme.of(
                              context,
                            ).colorScheme.errorContainer.withOpac(0.2),
                          ],
                          borderRadius: 20,
                          text: 'Delete',
                          icon: Icons.delete,
                          onPressed: () => showDialog(
                            context: context,
                            builder: (context) => ConfirmDialog(
                              confirmText: 'Delete',
                              cancelText: 'Cancel',
                              description:
                                  'Are you sure you want to delete this booking?',
                              confirmAction: () {
                                context.pop();
                                ref
                                    .read(currentOrgRepositoryProvider)
                                    .deleteBooking(bookingModel: booking);
                                context.pop();
                              },
                              title: 'Delete Booking',
                            ),
                          ),
                        ),
                      ),
                    if (user.currentRole(ref).isObserver)
                      Text(
                        'Reach out at About Us page for details on joining this booking.',
                        style: TextStyle(
                          color: Theme.of(context).colorScheme.error,
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

// Reusable Join Button Function
OutlinedButton joinButton(
  UserModel? user,
  bool isJoined,
  ParticipantController participationFunction,
  BuildContext context,
  bool isSubmitting,
) {
  return OutlinedButton(
    onPressed: isSubmitting
        ? null
        : () async {
            if (user?.uid != null) {
              try {
                if (isJoined) {
                  await participationFunction.removeParticipant();
                } else {
                  await participationFunction.addParticipant();
                }
              } catch (e) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text('Error: ${e.toString()}')),
                );
              }
            } else {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text("User unavailable, check Internet connection"),
                ),
              );
            }
          },
    child: Text(isSubmitting ? 'Saving...' : (isJoined ? 'Leave' : 'Join')),
  );
}
