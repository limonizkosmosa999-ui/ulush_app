import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_sizes.dart';
import '../../../core/constants/app_text_styles.dart';
import '../../../core/services/auth_service.dart';
import '../../../core/services/fundraiser_service.dart';
import '../../../logic/notifications/notifications_cubit.dart';
import '../../../logic/notifications/notifications_state.dart';
import '../../../shared/widgets/app_logo.dart';
import '../../auth/auth_screen.dart';
import '../../notifications/notifications_screen.dart';
import 'profile_menu.dart';

/// Шапка главного экрана HomeScreen.
///
/// Включает фирменный логотип и переходы в поиск, уведомления и профиль.
/// Точка показывает непрочитанные объявления и демо-уведомления.
class HomeHeader extends StatefulWidget {
  final ValueChanged<String> onSearchChanged;
  final bool isAuthenticated;
  final bool isFoundationAccount;
  final AppSession? session;

  const HomeHeader({
    super.key,
    required this.onSearchChanged,
    this.isAuthenticated = false,
    this.isFoundationAccount = false,
    this.session,
  });

  @override
  State<HomeHeader> createState() => _HomeHeaderState();
}

class _HomeHeaderState extends State<HomeHeader> {
  final _searchController = TextEditingController();
  bool _isSearchExpanded = false;
  Stream<List<FundAnnouncement>>? _announcements;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _updateAnnouncements();
  }

  @override
  void didUpdateWidget(HomeHeader oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.session?.uid != widget.session?.uid) {
      _announcements = null;
      _updateAnnouncements();
    }
  }

  void _updateAnnouncements() {
    if (widget.session != null) {
      final service = context.read<FundraiserService>();
      final userId = widget.session!.uid;
      _announcements ??= Stream.multi((controller) {
        final subscription = service.watchAnnouncements(userId).listen(
              controller.add,
              onError: controller.addError,
              onDone: controller.close,
            );
        controller.onCancel = subscription.cancel;
      }, isBroadcast: true);
    }
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  /// Открытие экрана уведомлений снизу вверх.
  void _openNotifications(BuildContext context) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => NotificationsScreen(session: widget.session),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSizes.p16,
        vertical: AppSizes.p12,
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(
            child: AnimatedSwitcher(
              duration: const Duration(milliseconds: 180),
              child: _isSearchExpanded
                  ? SizedBox(
                      key: const ValueKey('expanded-home-search'),
                      width: double.infinity,
                      height: 42,
                      child: TextField(
                        controller: _searchController,
                        autofocus: true,
                        onChanged: widget.onSearchChanged,
                        decoration: InputDecoration(
                          hintText: 'Найти сбор',
                          prefixIcon: const Icon(
                            Icons.search_rounded,
                            size: 20,
                          ),
                          suffixIcon: IconButton(
                            tooltip: 'Закрыть поиск',
                            onPressed: _closeSearch,
                            icon: const Icon(Icons.close_rounded, size: 20),
                          ),
                          filled: true,
                          fillColor: AppColors.card,
                          contentPadding: EdgeInsets.zero,
                          border: OutlineInputBorder(
                            borderRadius:
                                BorderRadius.circular(AppSizes.cardRadius),
                            borderSide: const BorderSide(
                              color: AppColors.green,
                              width: 1.5,
                            ),
                          ),
                          enabledBorder: OutlineInputBorder(
                            borderRadius:
                                BorderRadius.circular(AppSizes.cardRadius),
                            borderSide: const BorderSide(
                              color: AppColors.green,
                              width: 1.5,
                            ),
                          ),
                        ),
                      ),
                    )
                  : Row(
                      key: const ValueKey('home-brand'),
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const AppLogo(size: 40.0),
                        const SizedBox(width: AppSizes.p8),
                        Text(
                          'Ulush',
                          style: AppTextStyles.logo.copyWith(fontSize: 22.0),
                        ),
                      ],
                    ),
            ),
          ),

          // Правая группа: поиск, уведомления и профиль
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (!_isSearchExpanded) ...[
                IconButton(
                  tooltip: 'Поиск',
                  onPressed: () => setState(() => _isSearchExpanded = true),
                  style: IconButton.styleFrom(
                    backgroundColor: AppColors.card,
                    foregroundColor: AppColors.ink,
                    fixedSize: const Size(44.0, 44.0),
                    padding: EdgeInsets.zero,
                  ),
                  icon: const Icon(Icons.search_rounded),
                ),
                const SizedBox(width: AppSizes.p8),
              ],
              IconButton(
                tooltip: 'Notifications',
                onPressed: () => _openNotifications(context),
                style: IconButton.styleFrom(
                  backgroundColor: AppColors.card,
                  foregroundColor: AppColors.ink,
                  fixedSize: const Size(44.0, 44.0),
                  padding: EdgeInsets.zero,
                ),
                icon: SizedBox(
                  width: 24.0,
                  height: 24.0,
                  child: Stack(
                    clipBehavior: Clip.none,
                    children: [
                      const Center(
                        child: Icon(
                          Icons.notifications_none_rounded,
                          size: AppSizes.iconLarge,
                        ),
                      ),
                      Positioned(
                        top: 0,
                        right: 0,
                        child:
                            BlocBuilder<NotificationsCubit, NotificationsState>(
                          builder: (context, demo) =>
                              StreamBuilder<List<FundAnnouncement>>(
                            stream: _announcements,
                            builder: (context, snapshot) {
                              if (!demo.hasUnread &&
                                  !(snapshot.data
                                          ?.any((item) => !item.isRead) ??
                                      false)) {
                                return const SizedBox.shrink();
                              }
                              return Container(
                                key: const ValueKey('home-unread-indicator'),
                                width: 9.0,
                                height: 9.0,
                                decoration: BoxDecoration(
                                  color: AppColors.green,
                                  shape: BoxShape.circle,
                                  border: Border.all(
                                    color: AppColors.card,
                                    width: 1.5,
                                  ),
                                ),
                              );
                            },
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(width: AppSizes.p8),
              IconButton(
                tooltip: 'Profile',
                onPressed: () {
                  if (widget.isAuthenticated) {
                    ProfileMenu.show(
                      context,
                      isFoundationAccount: widget.isFoundationAccount,
                      session: widget.session,
                    );
                  } else {
                    Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) => const AuthScreen(),
                      ),
                    );
                  }
                },
                style: IconButton.styleFrom(
                  backgroundColor: AppColors.card,
                  foregroundColor: AppColors.ink,
                  fixedSize: const Size(44.0, 44.0),
                  padding: EdgeInsets.zero,
                ),
                icon: const Icon(
                  Icons.person_outline_rounded,
                  size: AppSizes.iconLarge,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  void _closeSearch() {
    _searchController.clear();
    widget.onSearchChanged('');
    FocusScope.of(context).unfocus();
    setState(() => _isSearchExpanded = false);
  }
}
