import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:claudsoft_app/core/constants/app_strings.dart';
import 'package:claudsoft_app/core/theme/app_colors.dart';
import 'package:claudsoft_app/core/theme/app_text_styles.dart';
import 'package:claudsoft_app/features/billing/presentation/cubit/billing_cubit.dart';
import 'package:claudsoft_app/features/billing/presentation/cubit/billing_state.dart';
import 'package:claudsoft_app/features/billing/presentation/screens/invoices_screen.dart';
import 'package:claudsoft_app/features/billing/presentation/screens/payments_screen.dart';
import 'package:claudsoft_app/features/courses/presentation/screens/course_details_screen.dart';
import 'package:claudsoft_app/features/my_courses/presentation/cubit/my_courses_cubit.dart';
import 'package:claudsoft_app/features/my_courses/presentation/cubit/my_courses_state.dart';
import 'package:claudsoft_app/shared/widgets/common_scaffold.dart';
import 'package:claudsoft_app/shared/widgets/enrolled_course_card.dart';
import 'package:claudsoft_app/shared/widgets/state_widgets.dart';
import 'package:claudsoft_app/core/theme/glass_theme.dart';

/// My Courses screen showing enrolled and completed courses
class MyCoursesScreen extends StatelessWidget {
  const MyCoursesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final glass = GlassTheme.of(context);
    return MultiBlocProvider(
      providers: [
        BlocProvider(
          create: (_) => MyCoursesCubit(context.read())..loadMyCourses(),
        ),
        BlocProvider(
          create: (_) => BillingCubit(
            invoicesRepository: context.read(),
            paymentsRepository: context.read(),
          )..loadBillingData(),
        ),
      ],
      child: CommonScaffold(
        title: AppStrings.myCourses,
        body: BlocBuilder<MyCoursesCubit, MyCoursesState>(
          builder: (context, state) {
            if (state is MyCoursesLoading) {
              return const LoadingIndicator(message: AppStrings.loading);
            }

            if (state is MyCoursesError) {
              return ErrorState(
                message: state.message,
                onRetry: () => context.read<MyCoursesCubit>().loadMyCourses(),
              );
            }

            if (state is MyCoursesLoaded) {
              return DefaultTabController(
                length: 3,
                child: Column(
                  children: [
                    // Billing Summary Card
                    BlocBuilder<BillingCubit, BillingState>(
                      builder: (context, billingState) {
                        if (billingState is BillingLoaded) {
                          return _BillingSummaryCard(
                            totalPaid: billingState.totalPaid,
                            paidInvoicesCount: billingState.paidInvoicesCount,
                            pendingInvoicesCount:
                                billingState.pendingInvoicesCount,
                          );
                        }
                        return const SizedBox.shrink();
                      },
                    ),

                    TabBar(
                      labelColor: glass.primaryBlue,
                      unselectedLabelColor: glass.textSecondary,
                      indicatorColor: glass.primaryBlue,
                      indicatorWeight: 3,
                      dividerColor: Colors.transparent,
                      tabs: [
                        Tab(
                          text:
                              'التي التحقت بها (${state.enrolledCourses.length})',
                        ),
                        Tab(
                          text: 'المكتملة (${state.completedCourses.length})',
                        ),
                        const Tab(text: 'الفواتير'),
                      ],
                    ),
                    Expanded(
                      child: TabBarView(
                        children: [
                          _buildCoursesList(
                            context,
                            state.enrolledCourses,
                            emptyMessage: 'لم تنضم إلى أي دورة بعد',
                          ),
                          _buildCoursesList(
                            context,
                            state.completedCourses,
                            emptyMessage: 'لم تكمل أي دورة بعد',
                          ),
                          const _BillingTabContent(),
                        ],
                      ),
                    ),
                  ],
                ),
              );
            }

            return const SizedBox.shrink();
          },
        ),
      ),
    );
  }

  Widget _buildCoursesList(
    BuildContext context,
    List courses, {
    required String emptyMessage,
  }) {
    if (courses.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.school_outlined,
              size: 64,
              color: AppColors.textHint.withValues(alpha: 0.5),
            ),
            const SizedBox(height: 16),
            Text(
              emptyMessage,
              style: AppTextStyles.bodyMedium.copyWith(
                color: AppColors.textHint,
              ),
            ),
          ],
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: courses.length,
      itemBuilder: (context, index) {
        final course = courses[index];
        return Padding(
          padding: const EdgeInsets.only(bottom: 16),
          child: EnrolledCourseCard(
            course: course,
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => CourseDetailsScreen(
                    courseId: course.id,
                    enrolledCourse: course,
                  ),
                ),
              );
            },
          ),
        );
      },
    );
  }
}

/// Billing summary card showing total paid and invoice counts
class _BillingSummaryCard extends StatelessWidget {
  final double totalPaid;
  final int paidInvoicesCount;
  final int pendingInvoicesCount;
  const _BillingSummaryCard({
    required this.totalPaid,
    required this.paidInvoicesCount,
    required this.pendingInvoicesCount,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final glass = GlassTheme.of(context);
    final cardColor = glass.isDark 
        ? glass.cardColorStrong 
        : glass.primaryBlue.withValues(alpha: 0.85);

    return Container(
      margin: const EdgeInsets.all(16),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(25),
        border: Border.all(color: glass.borderColor, width: 1.5),
        boxShadow: [
          BoxShadow(
            color: glass.shadowColor,
            blurRadius: 15,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                Icons.account_balance_wallet,
                color: glass.isDark ? glass.primaryBlue : Colors.white,
                size: 24,
              ),
              const SizedBox(width: 8),
              Text(
                'ملخص الفواتير',
                style: theme.textTheme.titleMedium?.copyWith(
                  color: glass.isDark ? glass.textPrimary : Colors.white,
                  fontWeight: FontWeight.w900,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _buildStatColumn(
                context,
                '${totalPaid.toStringAsFixed(2)} ر.س',
                'إجمالي المدفوعات',
              ),
              Container(
                width: 1,
                height: 35,
                color: glass.borderColor,
              ),
              _buildStatColumn(context, paidInvoicesCount.toString(), 'فاتورة مدفوعة'),
              Container(
                width: 1,
                height: 35,
                color: glass.borderColor,
              ),
              _buildStatColumn(context, pendingInvoicesCount.toString(), 'فاتورة معلقة'),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildStatColumn(BuildContext context, String value, String label) {
    final glass = GlassTheme.of(context);
    final color = glass.isDark ? glass.textPrimary : Colors.white;
    return Column(
      children: [
        Text(
          value,
          style: AppTextStyles.heading3.copyWith(
            color: color,
            fontWeight: FontWeight.w900,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          label,
          style: AppTextStyles.bodySmall.copyWith(
            color: color.withValues(alpha: 0.8),
            fontWeight: FontWeight.bold,
          ),
        ),
      ],
    );
  }
}

/// Billing tab content showing invoices and payments
class _BillingTabContent extends StatelessWidget {
  const _BillingTabContent();

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<BillingCubit, BillingState>(
      builder: (context, state) {
        if (state is BillingLoading) {
          return const LoadingIndicator(message: 'جاري تحميل الفواتير...');
        }

        if (state is BillingError) {
          return ErrorState(
            message: state.message,
            onRetry: () => context.read<BillingCubit>().loadBillingData(),
          );
        }

        if (state is BillingLoaded) {
          return SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Quick actions
                Row(
                  children: [
                    Expanded(
                      child: _QuickActionCard(
                        icon: Icons.receipt_long,
                        title: 'الفواتير',
                        count: state.invoices.length,
                        color: Colors.blue,
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => const InvoicesScreen(),
                            ),
                          );
                        },
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _QuickActionCard(
                        icon: Icons.payment,
                        title: 'المدفوعات',
                        count: state.payments.length,
                        color: Colors.green,
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => const PaymentsScreen(),
                            ),
                          );
                        },
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 24),

                // Recent invoices
                if (state.invoices.isNotEmpty) ...[
                  Text('آخر الفواتير', style: AppTextStyles.heading3.copyWith(color: GlassTheme.of(context).textPrimary)),
                  const SizedBox(height: 12),
                  ...state.invoices
                      .take(3)
                      .map((invoice) => _InvoiceMiniCard(invoice: invoice)),
                ],

                if (state.invoices.isEmpty && state.payments.isEmpty)
                  Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const SizedBox(height: 48),
                        Icon(
                          Icons.receipt_long_outlined,
                          size: 64,
                          color: AppColors.textHint.withValues(alpha: 0.5),
                        ),
                        const SizedBox(height: 16),
                        Text(
                          'لا توجد فواتير أو مدفوعات',
                          style: AppTextStyles.bodyMedium.copyWith(
                            color: AppColors.textHint,
                          ),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
          );
        }

        return const SizedBox.shrink();
      },
    );
  }
}

class _QuickActionCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final int count;
  final Color color;
  final VoidCallback onTap;

  const _QuickActionCard({
    required this.icon,
    required this.title,
    required this.count,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final glass = GlassTheme.of(context);
    return Container(
      decoration: BoxDecoration(
        color: glass.cardColor,
        borderRadius: BorderRadius.circular(15),
        border: Border.all(color: glass.borderColor),
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(15),
        child: Container(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              Icon(icon, color: color, size: 32),
              const SizedBox(height: 8),
              Text(
                title,
                style: AppTextStyles.bodyMedium.copyWith(
                  fontWeight: FontWeight.w700,
                  color: glass.textPrimary,
                ),
              ),
              const SizedBox(height: 4),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(
                  '$count',
                  style: AppTextStyles.caption.copyWith(
                    color: color,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _InvoiceMiniCard extends StatelessWidget {
  final dynamic invoice;

  const _InvoiceMiniCard({required this.invoice});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isPaid = invoice.isPaid;

    final glass = GlassTheme.of(context);

    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      decoration: BoxDecoration(
        color: glass.cardColor,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: glass.borderColor),
      ),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Row(
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: (isPaid ? Colors.green : Colors.orange).withValues(
                  alpha: 0.1,
                ),
                borderRadius: BorderRadius.circular(5),
              ),
              child: Icon(
                isPaid ? Icons.check_circle : Icons.pending_actions,
                color: isPaid ? Colors.green : Colors.orange,
                size: 20,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    invoice.courseTitle ?? invoice.description ?? 'فاتورة',
                    style: theme.textTheme.bodyMedium?.copyWith(
                      fontWeight: FontWeight.w900,
                      color: glass.textPrimary,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  Text(
                    invoice.invoiceNumber,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: glass.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  '${invoice.amount.toStringAsFixed(2)} ${invoice.currency}',
                  style: theme.textTheme.bodyMedium?.copyWith(
                    fontWeight: FontWeight.w900,
                    color: glass.primaryBlue,
                  ),
                ),
                Text(
                  isPaid ? 'مدفوعة' : 'غير مدفوعة',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: isPaid ? Colors.green : Colors.orange,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
