import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../shared/widgets/app_empty_state.dart';

/// Screen displaying upcoming and past appointments with dignified empty states.
class AppointmentsPlaceholderScreen extends StatelessWidget {
  final VoidCallback? onFindDoctor;

  const AppointmentsPlaceholderScreen({super.key, this.onFindDoctor});

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('My Appointments'),
          bottom: const TabBar(
            labelColor: AppColors.primary,
            unselectedLabelColor: AppColors.textMuted,
            indicatorColor: AppColors.primary,
            indicatorWeight: 3,
            labelStyle: AppTypography.titleSmall,
            tabs: [
              Tab(text: 'Upcoming'),
              Tab(text: 'Past & Records'),
            ],
          ),
        ),
        body: TabBarView(
          children: [
            // Upcoming Tab Empty State
            AppEmptyState(
              icon: Icons.calendar_today_rounded,
              title: 'No Upcoming Appointments',
              description: 'You don\'t have any active appointments scheduled. Search verified doctors in Chattogram to request your next consultation.',
              actionLabel: 'Find a Doctor',
              onAction: onFindDoctor,
            ),

            // Past Tab Empty State
            const AppEmptyState(
              icon: Icons.assignment_outlined,
              title: 'No Past Appointments',
              description: 'Completed consultations and verified doctor prescriptions will appear here once you attend your visits.',
            ),
          ],
        ),
      ),
    );
  }
}
