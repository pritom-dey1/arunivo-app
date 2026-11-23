import 'dart:ui';
import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../appointments/data/appointments_state_controller.dart';
import '../../../appointments/data/models/appointment_model.dart';
import '../../data/doctor_profile_mapper.dart';
import '../../data/models/doctor_model.dart';

enum BookingStep { form, payment, success }

/// Interactive bottom sheet for scheduling an online video consultation,
/// selecting dates via date cards or calendar picker, selecting slots,
/// entering symptoms, and completing payment.
class DoctorBookingSheet extends StatefulWidget {
  final DoctorModel doctor;

  const DoctorBookingSheet({super.key, required this.doctor});

  static Future<void> show(
    BuildContext context, {
    required DoctorModel doctor,
  }) {
    return showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      transitionAnimationController: AnimationController(
        vsync: Navigator.of(context),
        duration: const Duration(milliseconds: 380),
        reverseDuration: const Duration(milliseconds: 280),
      ),
      builder: (context) => DoctorBookingSheet(doctor: doctor),
    );
  }

  @override
  State<DoctorBookingSheet> createState() => _DoctorBookingSheetState();
}

class _DoctorBookingSheetState extends State<DoctorBookingSheet> {
  BookingStep _currentStep = BookingStep.form;

  // Form selections
  late DateTime _selectedDateTime;
  late String _selectedTime;
  final TextEditingController _symptomsController = TextEditingController();

  // Payment selection
  String _selectedPaymentMethod = 'bKash';
  bool _isProcessing = false;

  late final List<DateTime> _quickDates;

  static const List<String> _weekdays = [
    'Mon',
    'Tue',
    'Wed',
    'Thu',
    'Fri',
    'Sat',
    'Sun',
  ];
  static const List<String> _months = [
    'Jan',
    'Feb',
    'Mar',
    'Apr',
    'May',
    'Jun',
    'Jul',
    'Aug',
    'Sep',
    'Oct',
    'Nov',
    'Dec',
  ];

  late final List<String> _availableTimes;

  final List<String> _quickSymptoms = const [
    'Fever',
    'Cold & Cough',
    'Headache',
    'Chest Pain',
    'Routine Follow-up',
  ];

  @override
  void initState() {
    super.initState();
    _quickDates = DoctorProfileMapper.upcomingAvailableDates(
      widget.doctor.availableDays,
      count: 14,
    );
    _selectedDateTime = _quickDates.first;
    _availableTimes = DoctorProfileMapper.generateTimeSlots(
      visitingHours: widget.doctor.visitingHours,
      startTime: widget.doctor.visitingStartTime,
      endTime: widget.doctor.visitingEndTime,
    );
    _selectedTime = _firstAvailableSlotForDate(_selectedDateTime);
  }

  Set<String> _bookedSlotsForDate(DateTime date) {
    return AppointmentsStateController()
        .appointments
        .where(
          (a) =>
              a.status != AppointmentStatus.cancelled &&
              (a.doctorUserId == widget.doctor.id ||
                  a.doctorName.toLowerCase() ==
                      widget.doctor.name.toLowerCase()) &&
              a.dateTime.year == date.year &&
              a.dateTime.month == date.month &&
              a.dateTime.day == date.day,
        )
        .map((a) => a.timeSlot.split(RegExp(r'\s*(?:–|—|-)\s*')).first.trim())
        .toSet();
  }

  String _firstAvailableSlotForDate(DateTime date) {
    final booked = _bookedSlotsForDate(date);
    for (final slot in _availableTimes) {
      final start = slot.split(RegExp(r'\s*(?:–|—|-)\s*')).first.trim();
      if (!booked.contains(start) && !booked.contains(slot)) return slot;
    }
    return _availableTimes.first;
  }

  @override
  void dispose() {
    _symptomsController.dispose();
    super.dispose();
  }

  String _formatWeekday(DateTime date) {
    final now = DateTime.now();
    if (date.year == now.year &&
        date.month == now.month &&
        date.day == now.day) {
      return 'Today';
    }
    final tomorrow = now.add(const Duration(days: 1));
    if (date.year == tomorrow.year &&
        date.month == tomorrow.month &&
        date.day == tomorrow.day) {
      return 'Tmrw';
    }
    return _weekdays[date.weekday - 1];
  }

  String _formatMonth(DateTime date) {
    return _months[date.month - 1];
  }

  String _formatFullDate(DateTime date) {
    final now = DateTime.now();
    final dayStr = date.day.toString().padLeft(2, '0');
    final monthStr = _formatMonth(date);
    if (date.year == now.year &&
        date.month == now.month &&
        date.day == now.day) {
      return 'Today, $dayStr $monthStr ${date.year}';
    }
    final tomorrow = now.add(const Duration(days: 1));
    if (date.year == tomorrow.year &&
        date.month == tomorrow.month &&
        date.day == tomorrow.day) {
      return 'Tomorrow, $dayStr $monthStr ${date.year}';
    }
    final weekday = _weekdays[date.weekday - 1];
    return '$weekday, $dayStr $monthStr ${date.year}';
  }

  Future<void> _pickCustomDate(BuildContext context) async {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);

    bool isDaySelectable(DateTime date) {
      final normalized = DateTime(date.year, date.month, date.day);
      if (normalized.isBefore(today)) return false;
      return DoctorProfileMapper.isDateAvailable(
        normalized,
        widget.doctor.availableDays,
      );
    }

    // Ensure initialDate is a valid selectable day
    DateTime validInitial = DateTime(
      _selectedDateTime.year,
      _selectedDateTime.month,
      _selectedDateTime.day,
    );
    if (!isDaySelectable(validInitial)) {
      final nextValid = _quickDates.where(isDaySelectable).firstOrNull;
      if (nextValid != null) {
        validInitial = nextValid;
      } else {
        // Search upcoming 90 days for the first selectable day
        for (var offset = 0; offset < 90; offset++) {
          final candidate = today.add(Duration(days: offset));
          if (isDaySelectable(candidate)) {
            validInitial = candidate;
            break;
          }
        }
      }
    }

    final hasSelectableDays = isDaySelectable(validInitial);

    final picked = await showDatePicker(
      context: context,
      initialDate: validInitial,
      firstDate: today,
      lastDate: today.add(const Duration(days: 90)),
      selectableDayPredicate: hasSelectableDays ? isDaySelectable : null,
      helpText: 'Select an Available Appointment Date',
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.light(
              primary: AppColors.primary,
              onPrimary: Colors.white,
              onSurface: AppColors.navy,
            ),
          ),
          child: child!,
        );
      },
    );

    if (picked != null) {
      final pickedDate = DateTime(picked.year, picked.month, picked.day);
      setState(() {
        _selectedDateTime = pickedDate;
        final exists = _quickDates.any(
          (d) =>
              d.year == pickedDate.year &&
              d.month == pickedDate.month &&
              d.day == pickedDate.day,
        );
        if (!exists) {
          _quickDates.insert(0, pickedDate);
        }
        final booked = _bookedSlotsForDate(pickedDate);
        if (booked.contains(_selectedTime)) {
          _selectedTime = _firstAvailableSlotForDate(pickedDate);
        }
      });
    }
  }

  void _onQuickSymptomTap(String symptom) {
    setState(() {
      final current = _symptomsController.text.trim();
      if (current.isEmpty) {
        _symptomsController.text = symptom;
      } else if (!current.contains(symptom)) {
        _symptomsController.text = '$current, $symptom';
      }
    });
  }

  Future<void> _processPayment() async {
    setState(() => _isProcessing = true);
    await Future.delayed(const Duration(milliseconds: 900));
    if (!mounted) return;

    // Persist the newly booked appointment in AppointmentsStateController & Supabase
    AppointmentsStateController().bookAppointment(
      doctorId: widget.doctor.id,
      doctorName: widget.doctor.name,
      specialty: widget.doctor.specialty,
      doctorAvatar: widget.doctor.avatarUrl ?? widget.doctor.imageAsset ?? '',
      dateTime: _selectedDateTime,
      timeSlot: DoctorProfileMapper.slotRangeLabel(_selectedTime),
      chamberOrHospital:
          '${widget.doctor.chamberAddress}, ${widget.doctor.chamberArea}',
      symptomsSummary: _symptomsController.text.trim(),
      consultationFee: widget.doctor.consultationFee.toDouble(),
      consultationType: widget.doctor.consultationMode,
    );

    setState(() {
      _isProcessing = false;
      _currentStep = BookingStep.success;
    });
  }

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;

    return ClipRRect(
      borderRadius: const BorderRadius.vertical(
        top: Radius.circular(28),
      ),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 24, sigmaY: 24),
        child: Container(
          constraints: BoxConstraints(
            maxHeight: MediaQuery.of(context).size.height * 0.90,
          ),
          padding: EdgeInsets.only(bottom: bottomInset),
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.92),
            borderRadius: const BorderRadius.vertical(
              top: Radius.circular(28),
            ),
            border: Border.all(
              color: Colors.white.withValues(alpha: 0.95),
              width: 1.5,
            ),
            boxShadow: [
              BoxShadow(
                color: const Color(0xFF0F172A).withValues(alpha: 0.14),
                blurRadius: 30,
                offset: const Offset(0, -8),
              ),
            ],
          ),
          child: SafeArea(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Handle Bar
                const SizedBox(height: AppSpacing.sm),
                Container(
                  width: 38,
                  height: 4,
                  decoration: BoxDecoration(
                    color: AppColors.border,
                    borderRadius: AppSpacing.roundedFull,
                  ),
                ),
                const SizedBox(height: AppSpacing.xs),

                // Scrollable Content
                Flexible(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.xl,
                    ),
                    child: AnimatedSwitcher(
                      duration: const Duration(milliseconds: 200),
                      child: _buildCurrentStepContent(),
                    ),
                  ),
                ),

                // Sticky Bottom Action Bar
                _buildBottomActionBar(),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildCurrentStepContent() {
    switch (_currentStep) {
      case BookingStep.form:
        return _buildBookingFormStep();
      case BookingStep.payment:
        return _buildPaymentStep();
      case BookingStep.success:
        return _buildSuccessStep();
    }
  }

  /// Step 1: Select date, online slot, and describe symptoms
  Widget _buildBookingFormStep() {
    return Column(
      key: const ValueKey('step_form'),
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Title & Doctor Summary Pill
        const SizedBox(height: AppSpacing.xs),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Appointment Booking',
                  style: AppTypography.headlineSmall,
                ),
                const SizedBox(height: 2),
                Text(
                  'Online Video Consultation',
                  style: AppTypography.bodySmall.copyWith(
                    color: AppColors.primary,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
            IconButton(
              icon: const Icon(
                Icons.close_rounded,
                color: AppColors.textSecondary,
              ),
              tooltip: 'Close',
              onPressed: () => Navigator.pop(context),
            ),
          ],
        ),

        const SizedBox(height: AppSpacing.sm),

        // Doctor brief summary card
        Container(
          padding: const EdgeInsets.all(AppSpacing.md),
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.75),
            borderRadius: BorderRadius.circular(18),
            border: Border.all(
              color: Colors.white.withValues(alpha: 0.95),
              width: 1.2,
            ),
            boxShadow: [
              BoxShadow(
                color: AppColors.navy.withValues(alpha: 0.04),
                blurRadius: 10,
                offset: const Offset(0, 3),
              ),
            ],
          ),
          child: Row(
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: widget.doctor.avatarBgColor.withValues(alpha: 0.35),
                    width: 1.5,
                  ),
                ),
                child: ClipOval(
                  child: _buildDoctorAvatar(44),
                ),
              ),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      widget.doctor.name,
                      style: AppTypography.titleMedium.copyWith(
                        fontWeight: FontWeight.w700,
                        color: AppColors.navy,
                      ),
                    ),
                    Text(
                      widget.doctor.specialty,
                      style: AppTypography.bodySmall.copyWith(
                        color: AppColors.primary,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    'Fee',
                    style: AppTypography.labelSmall.copyWith(
                      fontSize: 10,
                      color: AppColors.textMuted,
                    ),
                  ),
                  Text(
                    '৳${widget.doctor.consultationFee}',
                    style: AppTypography.titleMedium.copyWith(
                      color: AppColors.navy,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),

        const SizedBox(height: AppSpacing.md),

        // 1. Date selection Header with Calendar picker trigger
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Row(
              children: [
                const Icon(
                  Icons.calendar_today_rounded,
                  size: 15,
                  color: AppColors.primary,
                ),
                const SizedBox(width: 6),
                Text(
                  'Select Date',
                  style: AppTypography.titleSmall.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
            InkWell(
              borderRadius: BorderRadius.circular(10),
              onTap: () => _pickCustomDate(context),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: AppColors.primaryContainer,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.edit_calendar_rounded,
                      size: 14,
                      color: AppColors.primary,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      'Calendar Picker',
                      style: AppTypography.labelSmall.copyWith(
                        color: AppColors.primary,
                        fontWeight: FontWeight.w700,
                        fontSize: 11,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.xs),

        // Interactive Calendar Date Cards Strip
        SizedBox(
          height: 76,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: _quickDates.length + 1,
            separatorBuilder: (context, index) => const SizedBox(width: 8),
            itemBuilder: (context, index) {
              // Last item is "+ Pick Date" card
              if (index == _quickDates.length) {
                return InkWell(
                  borderRadius: BorderRadius.circular(14),
                  onTap: () => _pickCustomDate(context),
                  child: Container(
                    width: 64,
                    padding: const EdgeInsets.symmetric(vertical: 6),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.72),
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(
                        color: Colors.white.withValues(alpha: 0.95),
                        width: 1.2,
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: AppColors.navy.withValues(alpha: 0.03),
                          blurRadius: 6,
                          offset: const Offset(0, 2),
                        ),
                      ],
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(
                          Icons.calendar_month_rounded,
                          size: 20,
                          color: AppColors.primary,
                        ),
                        const SizedBox(height: 2),
                        Text(
                          'More...',
                          style: AppTypography.labelSmall.copyWith(
                            color: AppColors.primary,
                            fontWeight: FontWeight.w700,
                            fontSize: 10,
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              }

              final date = _quickDates[index];
              final isSelected =
                  date.year == _selectedDateTime.year &&
                  date.month == _selectedDateTime.month &&
                  date.day == _selectedDateTime.day;

              return InkWell(
                borderRadius: BorderRadius.circular(14),
                onTap: () => setState(() {
                  _selectedDateTime = date;
                  final booked = _bookedSlotsForDate(date);
                  if (booked.contains(_selectedTime)) {
                    _selectedTime = _firstAvailableSlotForDate(date);
                  }
                }),
                child: Container(
                  width: 58,
                  padding: const EdgeInsets.symmetric(vertical: 4),
                  decoration: BoxDecoration(
                    color: isSelected
                        ? AppColors.primary
                        : Colors.white.withValues(alpha: 0.72),
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(
                      color: isSelected
                          ? AppColors.primary
                          : Colors.white.withValues(alpha: 0.95),
                      width: 1.2,
                    ),
                    boxShadow: isSelected
                        ? [
                            BoxShadow(
                              color: AppColors.primary.withValues(alpha: 0.28),
                              blurRadius: 8,
                              offset: const Offset(0, 3),
                            ),
                          ]
                        : [
                            BoxShadow(
                              color: AppColors.navy.withValues(alpha: 0.03),
                              blurRadius: 6,
                              offset: const Offset(0, 2),
                            ),
                          ],
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        _formatWeekday(date),
                        style: TextStyle(
                          fontSize: 10,
                          fontWeight: isSelected
                              ? FontWeight.w700
                              : FontWeight.w600,
                          color: isSelected
                              ? Colors.white.withValues(alpha: 0.9)
                              : AppColors.textMuted,
                        ),
                      ),
                      const SizedBox(height: 1),
                      Text(
                        '${date.day}',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w800,
                          color: isSelected ? Colors.white : AppColors.navy,
                        ),
                      ),
                      const SizedBox(height: 1),
                      Text(
                        _formatMonth(date),
                        style: TextStyle(
                          fontSize: 10,
                          fontWeight: isSelected
                              ? FontWeight.w600
                              : FontWeight.w500,
                          color: isSelected
                              ? Colors.white.withValues(alpha: 0.9)
                              : AppColors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),

        const SizedBox(height: AppSpacing.sm),

        // 2. Time slot selection
        Row(
          children: [
            const Icon(
              Icons.access_time_rounded,
              size: 15,
              color: AppColors.primary,
            ),
            const SizedBox(width: 6),
            Text(
              'Available Online Slots',
              style: AppTypography.titleSmall.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.xs + 2),

        // Balanced 3-column Grid for Time Slots (dynamically from doctor schedule)
        Builder(
          builder: (context) {
            final bookedSlots = _bookedSlotsForDate(_selectedDateTime);
            return GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: _availableTimes.length,
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 3,
                mainAxisSpacing: 10,
                crossAxisSpacing: 10,
                childAspectRatio: 2.1,
              ),
              itemBuilder: (context, index) {
                final time = _availableTimes[index];
                final startTime =
                    time.split(RegExp(r'\s*(?:–|—|-)\s*')).first.trim();
                final isBooked =
                    bookedSlots.contains(startTime) || bookedSlots.contains(time);
                final isSelected = !isBooked &&
                    (time == _selectedTime || startTime == _selectedTime);

                return InkWell(
                  borderRadius: BorderRadius.circular(12),
                  onTap: isBooked
                      ? null
                      : () => setState(() => _selectedTime = time),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: isBooked
                          ? AppColors.surfaceVariant.withValues(alpha: 0.7)
                          : (isSelected
                              ? AppColors.primary
                              : Colors.white.withValues(alpha: 0.75)),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: isBooked
                            ? AppColors.borderLight
                            : (isSelected
                                ? AppColors.primary
                                : Colors.white.withValues(alpha: 0.95)),
                        width: 1.2,
                      ),
                      boxShadow: isSelected
                          ? [
                              BoxShadow(
                                color: AppColors.primary.withValues(alpha: 0.28),
                                blurRadius: 8,
                                offset: const Offset(0, 3),
                              ),
                            ]
                          : [
                              BoxShadow(
                                color: AppColors.navy.withValues(alpha: 0.03),
                                blurRadius: 6,
                                offset: const Offset(0, 2),
                              ),
                            ],
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            if (isSelected) ...[
                              const Icon(
                                Icons.check_rounded,
                                size: 13,
                                color: Colors.white,
                              ),
                              const SizedBox(width: 3),
                            ],
                            Text(
                              isBooked ? 'Booked' : startTime,
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: isSelected
                                    ? FontWeight.w800
                                    : FontWeight.w700,
                                color: isBooked
                                    ? AppColors.textMuted
                                    : (isSelected ? Colors.white : AppColors.navy),
                              ),
                            ),
                          ],
                        ),
                        if (!isBooked) ...[
                          const SizedBox(height: 1),
                          Text(
                            'to ${DoctorProfileMapper.slotEndTime(startTime)}',
                            style: TextStyle(
                              fontSize: 10,
                              fontWeight: FontWeight.w600,
                              color: isSelected
                                  ? Colors.white.withValues(alpha: 0.9)
                                  : AppColors.textSecondary,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                );
              },
            );
          },
        ),

        const SizedBox(height: AppSpacing.md),

        // 3. Symptoms input field
        Row(
          children: [
            const Icon(
              Icons.edit_note_rounded,
              size: 18,
              color: AppColors.primary,
            ),
            const SizedBox(width: 6),
            Text(
              'Symptoms or Reason for Consultation',
              style: AppTypography.titleSmall.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.xs),
        TextField(
          controller: _symptomsController,
          maxLines: 2,
          style: AppTypography.bodyMedium,
          decoration: InputDecoration(
            hintText: 'Describe your symptoms or concerns (e.g., persistent fever, headache, routine follow-up)...',
            hintStyle: AppTypography.bodySmall.copyWith(
              color: AppColors.textMuted,
              fontSize: 12,
            ),
            filled: true,
            fillColor: AppColors.surfaceVariant.withValues(alpha: 0.5),
            contentPadding: const EdgeInsets.all(AppSpacing.md),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(14),
              borderSide: BorderSide(color: AppColors.borderLight, width: 1.2),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(14),
              borderSide: BorderSide(color: AppColors.borderLight, width: 1.2),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(14),
              borderSide: const BorderSide(
                color: AppColors.primary,
                width: 1.5,
              ),
            ),
          ),
        ),
        const SizedBox(height: AppSpacing.xs),

        // Quick symptom suggestion pills
        Wrap(
          spacing: 6,
          runSpacing: 4,
          children: _quickSymptoms.map((symptom) {
            return InkWell(
              borderRadius: BorderRadius.circular(10),
              onTap: () => _onQuickSymptomTap(symptom),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: AppColors.surfaceVariant,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(
                  '+ $symptom',
                  style: AppTypography.labelSmall.copyWith(
                    color: AppColors.textSecondary,
                    fontSize: 11,
                  ),
                ),
              ),
            );
          }).toList(),
        ),
        const SizedBox(height: AppSpacing.sm),
      ],
    );
  }

  /// Step 2: Payment UI with bKash, Nagad, Card and consultation review
  Widget _buildPaymentStep() {
    return Column(
      key: const ValueKey('step_payment'),
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: AppSpacing.xs),
        Row(
          children: [
            InkWell(
              borderRadius: BorderRadius.circular(20),
              onTap: () => setState(() => _currentStep = BookingStep.form),
              child: Container(
                padding: const EdgeInsets.all(6),
                decoration: BoxDecoration(
                  color: AppColors.surfaceVariant,
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.arrow_back_rounded,
                  size: 18,
                  color: AppColors.navy,
                ),
              ),
            ),
            const SizedBox(width: AppSpacing.sm),
            const Expanded(
              child: Text(
                'Payment & Confirmation',
                style: AppTypography.headlineSmall,
              ),
            ),
          ],
        ),

        const SizedBox(height: AppSpacing.sm),

        // Consultation Summary Card
        Container(
          padding: const EdgeInsets.all(AppSpacing.md),
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.85),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: Colors.white.withValues(alpha: 0.95),
              width: 1.4,
            ),
            boxShadow: [
              BoxShadow(
                color: AppColors.navy.withValues(alpha: 0.05),
                blurRadius: 16,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Consultation Summary',
                    style: AppTypography.titleSmall.copyWith(
                      fontWeight: FontWeight.w700,
                      color: AppColors.navy,
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 2,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.primaryContainer,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Text(
                      'Video Call',
                      style: AppTypography.labelSmall.copyWith(
                        color: AppColors.primary,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.xs),
              _buildSummaryRow(
                icon: Icons.person_outline_rounded,
                label: 'Doctor',
                value: widget.doctor.name,
              ),
              const SizedBox(height: 4),
              _buildSummaryRow(
                icon: Icons.calendar_today_rounded,
                label: 'Schedule',
                value:
                    '${_formatFullDate(_selectedDateTime)} at ${DoctorProfileMapper.slotRangeLabel(_selectedTime)}',
              ),
              const SizedBox(height: 4),
              _buildSummaryRow(
                icon: Icons.notes_rounded,
                label: 'Symptoms',
                value: _symptomsController.text.trim().isNotEmpty
                    ? _symptomsController.text.trim()
                    : 'Routine Online Consultation',
              ),
              const Divider(height: 14),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Total Fee Payable',
                    style: AppTypography.bodyMedium,
                  ),
                  Text(
                    '৳${widget.doctor.consultationFee}',
                    style: AppTypography.titleLarge.copyWith(
                      color: AppColors.primary,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),

        const SizedBox(height: AppSpacing.md),

        // Payment Method Options
        Text(
          'Select Payment Method',
          style: AppTypography.titleSmall.copyWith(fontWeight: FontWeight.w700),
        ),
        const SizedBox(height: AppSpacing.xs),

        // 1. bKash
        _buildPaymentOption(
          id: 'bKash',
          title: 'bKash',
          subtitle: 'Instant Mobile Wallet (Personal/Merchant)',
          brandColor: const Color(0xFFE2136E),
          icon: Icons.account_balance_wallet_rounded,
        ),
        const SizedBox(height: 6),

        // 2. Nagad
        _buildPaymentOption(
          id: 'Nagad',
          title: 'Nagad',
          subtitle: 'Postal Mobile Financial Service',
          brandColor: const Color(0xFFF7941D),
          icon: Icons.wallet_rounded,
        ),
        const SizedBox(height: 6),

        // 3. Debit / Credit Card
        _buildPaymentOption(
          id: 'Card',
          title: 'Debit / Credit Card',
          subtitle: 'Visa, Mastercard, DBBL Nexus',
          brandColor: AppColors.navy,
          icon: Icons.credit_card_rounded,
        ),

        const SizedBox(height: AppSpacing.sm),

        // Booking Confirmation Notice
        Container(
          padding: const EdgeInsets.all(AppSpacing.sm),
          decoration: BoxDecoration(
            color: AppColors.secondaryContainer.withValues(alpha: 0.5),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: AppColors.secondary.withValues(alpha: 0.25),
            ),
          ),
          child: Row(
            children: [
              const Icon(
                Icons.verified_user_outlined,
                size: 18,
                color: AppColors.secondaryDark,
              ),
              const SizedBox(width: AppSpacing.xs),
              Expanded(
                child: Text(
                  'Secure Booking: Review your schedule and confirm payment to reserve your consultation slot.',
                  style: AppTypography.bodySmall.copyWith(
                    color: AppColors.onSecondaryContainer,
                    fontSize: 11,
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.sm),
      ],
    );
  }

  /// Step 3: Success Confirmation State
  Widget _buildSuccessStep() {
    return Column(
      key: const ValueKey('step_success'),
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        const SizedBox(height: AppSpacing.lg),
        Container(
          width: 64,
          height: 64,
          decoration: BoxDecoration(
            color: AppColors.successContainer,
            shape: BoxShape.circle,
            border: Border.all(
              color: AppColors.success.withValues(alpha: 0.3),
              width: 2,
            ),
          ),
          child: const Center(
            child: Icon(
              Icons.check_circle_rounded,
              size: 38,
              color: AppColors.success,
            ),
          ),
        ),
        const SizedBox(height: AppSpacing.md),
        const Text(
          'Appointment Confirmed! 🎉',
          style: AppTypography.headlineSmall,
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 2),
        Text(
          'Booking Reference: #ARV-${DateTime.now().millisecondsSinceEpoch % 100000}',
          style: AppTypography.labelSmall.copyWith(color: AppColors.textMuted),
        ),
        const SizedBox(height: AppSpacing.md),

        Container(
          padding: const EdgeInsets.all(AppSpacing.md),
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.85),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: Colors.white.withValues(alpha: 0.95),
              width: 1.4,
            ),
            boxShadow: [
              BoxShadow(
                color: AppColors.navy.withValues(alpha: 0.05),
                blurRadius: 16,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Column(
            children: [
              _buildSummaryRow(
                icon: Icons.person_rounded,
                label: 'Doctor',
                value: widget.doctor.name,
              ),
              const SizedBox(height: 6),
              _buildSummaryRow(
                icon: Icons.videocam_rounded,
                label: 'Consultation',
                value: 'Encrypted HD Video Room',
              ),
              const SizedBox(height: 6),
              _buildSummaryRow(
                icon: Icons.access_time_rounded,
                label: 'Scheduled',
                value:
                    '${_formatFullDate(_selectedDateTime)} at ${DoctorProfileMapper.slotRangeLabel(_selectedTime)}',
              ),
              const SizedBox(height: 6),
              _buildSummaryRow(
                icon: Icons.payment_rounded,
                label: 'Paid via',
                value:
                    '$_selectedPaymentMethod (৳${widget.doctor.consultationFee})',
              ),
            ],
          ),
        ),

        const SizedBox(height: AppSpacing.sm),
        Text(
          'A video consultation link and SMS notification will be delivered 15 minutes before your scheduled call.',
          style: AppTypography.bodySmall.copyWith(
            color: AppColors.textSecondary,
            fontSize: 11.5,
            height: 1.4,
          ),
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: AppSpacing.md),
      ],
    );
  }

  /// Sticky action bar rendered below the scrollable content
  Widget _buildBottomActionBar() {
    switch (_currentStep) {
      case BookingStep.form:
        return Padding(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.xl,
            AppSpacing.xs,
            AppSpacing.xl,
            AppSpacing.md,
          ),
          child: SizedBox(
            width: double.infinity,
            height: 48,
            child: ElevatedButton(
              onPressed: () {
                setState(() => _currentStep = BookingStep.payment);
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
                elevation: 0,
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    'Book Appointment • ৳${widget.doctor.consultationFee}',
                    style: AppTypography.labelLarge.copyWith(
                      color: Colors.white,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(width: 8),
                  const Icon(Icons.arrow_forward_rounded, size: 18),
                ],
              ),
            ),
          ),
        );

      case BookingStep.payment:
        return Padding(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.xl,
            AppSpacing.xs,
            AppSpacing.xl,
            AppSpacing.md,
          ),
          child: SizedBox(
            width: double.infinity,
            height: 48,
            child: ElevatedButton(
              onPressed: _isProcessing ? null : _processPayment,
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
                elevation: 0,
              ),
              child: _isProcessing
                  ? const SizedBox(
                      width: 22,
                      height: 22,
                      child: CircularProgressIndicator(
                        strokeWidth: 2.2,
                        valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                      ),
                    )
                  : Text(
                      'Pay ৳${widget.doctor.consultationFee} with $_selectedPaymentMethod',
                      style: AppTypography.labelLarge.copyWith(
                        color: Colors.white,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
            ),
          ),
        );

      case BookingStep.success:
        return Padding(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.xl,
            AppSpacing.xs,
            AppSpacing.xl,
            AppSpacing.md,
          ),
          child: SizedBox(
            width: double.infinity,
            height: 48,
            child: ElevatedButton(
              onPressed: () {
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(
                      'Online appointment with ${widget.doctor.name} confirmed!',
                    ),
                    backgroundColor: AppColors.primary,
                    behavior: SnackBarBehavior.floating,
                  ),
                );
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.navy,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
              ),
              child: const Text(
                'Done',
                style: TextStyle(fontWeight: FontWeight.w700),
              ),
            ),
          ),
        );
    }
  }

  Widget _buildPaymentOption({
    required String id,
    required String title,
    required String subtitle,
    required Color brandColor,
    required IconData icon,
  }) {
    final isSelected = _selectedPaymentMethod == id;

    return InkWell(
      borderRadius: BorderRadius.circular(14),
      onTap: () => setState(() => _selectedPaymentMethod = id),
      child: Container(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.md,
          vertical: 10,
        ),
        decoration: BoxDecoration(
          color: isSelected
              ? brandColor.withValues(alpha: 0.08)
              : Colors.white.withValues(alpha: 0.78),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: isSelected
                ? brandColor
                : Colors.white.withValues(alpha: 0.95),
            width: isSelected ? 1.8 : 1.2,
          ),
          boxShadow: [
            BoxShadow(
              color: isSelected
                  ? brandColor.withValues(alpha: 0.16)
                  : const Color(0xFF1E293B).withValues(alpha: 0.03),
              blurRadius: isSelected ? 10 : 6,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(7),
              decoration: BoxDecoration(
                color: brandColor.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(icon, color: brandColor, size: 18),
            ),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: AppTypography.titleSmall.copyWith(
                      fontWeight: FontWeight.w700,
                      color: AppColors.navy,
                      fontSize: 13,
                    ),
                  ),
                  Text(
                    subtitle,
                    style: AppTypography.labelSmall.copyWith(
                      color: AppColors.textSecondary,
                      fontSize: 10,
                    ),
                  ),
                ],
              ),
            ),
            Icon(
              isSelected
                  ? Icons.radio_button_checked_rounded
                  : Icons.radio_button_off_rounded,
              color: isSelected ? brandColor : AppColors.border,
              size: 18,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSummaryRow({
    required IconData icon,
    required String label,
    required String value,
  }) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 14, color: AppColors.textMuted),
        const SizedBox(width: 8),
        Text(
          '$label: ',
          style: AppTypography.bodySmall.copyWith(
            color: AppColors.textSecondary,
            fontSize: 12,
          ),
        ),
        Expanded(
          child: Text(
            value,
            style: AppTypography.bodySmall.copyWith(
              fontWeight: FontWeight.w600,
              color: AppColors.navy,
              fontSize: 12,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ],
    );
  }

  Widget _buildDoctorAvatar(double size) {
    if (widget.doctor.avatarUrl != null &&
        widget.doctor.avatarUrl!.startsWith('http')) {
      return Image.network(
        widget.doctor.avatarUrl!,
        width: size,
        height: size,
        fit: BoxFit.cover,
        errorBuilder: (context, error, stackTrace) =>
            _buildInitialsAvatar(size),
      );
    }
    if (widget.doctor.imageAsset != null &&
        widget.doctor.imageAsset!.isNotEmpty) {
      return Image.asset(
        widget.doctor.imageAsset!,
        width: size,
        height: size,
        fit: BoxFit.cover,
        errorBuilder: (context, error, stackTrace) =>
            _buildInitialsAvatar(size),
      );
    }
    return _buildInitialsAvatar(size);
  }

  Widget _buildInitialsAvatar(double size) {
    return Container(
      color: widget.doctor.avatarBgColor.withValues(alpha: 0.12),
      alignment: Alignment.center,
      child: Text(
        widget.doctor.initials,
        style: TextStyle(
          color: widget.doctor.avatarBgColor,
          fontWeight: FontWeight.w700,
          fontSize: size * 0.35,
        ),
      ),
    );
  }
}
