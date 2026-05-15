import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:trade_activity/utils/routes/app_routes.dart';
import 'package:trade_activity/viewModel/theme_viewModel.dart';
import 'package:trade_activity/viewModel/login_viewModel.dart';
import 'package:trade_activity/viewModel/profile_view_model.dart';

import '../../utils/app_utils.dart';
import '../../viewModel/nav_viewModel.dart';

class ProfilePage extends StatefulWidget {
  const ProfilePage({super.key});

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<ProfileViewModel>().getUserData();
    });
  }

  @override
  void didChangeDependencies() {
    // TODO: implement didChangeDependencies
    super.didChangeDependencies();
    final location = GoRouterState.of(context).uri.toString();
    final viewModel = context.read<NavViewModel>();
    if (location.contains(AppRoutes.profileRoute)) {
      viewModel.changeIndex(AppUtils.profileIndex, needRefresh: false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final primary = Theme.of(context).colorScheme.primary;

    return Scaffold(
      appBar: AppBar(title: const Text("Profile"), centerTitle: true),
      body: Consumer<ProfileViewModel>(
        builder: (context, profileVM, _) {
          final userData = profileVM.userData;
          return SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                /// Profile Card
                Container(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(3),
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          border: Border.all(color: primary, width: 2),
                        ),
                        child: const CircleAvatar(
                          radius: 45,
                          backgroundImage: NetworkImage(
                            "https://i.pravatar.cc/150?img=3",
                          ),
                        ),
                      ),

                      const SizedBox(height: 10),

                      Text(
                        userData?.userName ?? "Profile Name",
                        style: Theme.of(context).textTheme.titleLarge?.copyWith(
                          color: primary,
                          fontWeight: FontWeight.w800,
                        ),
                      ),

                      Text(
                        userData?.userRole ?? "User Role",
                        style: Theme.of(
                          context,
                        ).textTheme.bodySmall?.copyWith(color: primary),
                      ),

                      const SizedBox(height: 10),
                    ],
                  ),
                ),

                const SizedBox(height: 20),

                /// Info Card
                _infoTile(
                  context,
                  Icons.phone,
                  "Phone",
                  userData?.mobileNo ?? "Not Available",
                ),
                _infoTile(
                  context,
                  Icons.email,
                  "Email",
                  userData?.emailID ?? "Not Available",
                ),
                _infoTile(
                  context,
                  Icons.location_on,
                  "Location",
                  userData?.address ?? "Not Available",
                ),

                const SizedBox(height: 20),
                Card(
                  child: ListTile(
                    leading: const Icon(Icons.dark_mode),
                    title: const Text("Dark Mode"),
                    trailing: Consumer<ThemeViewModel>(
                      builder: (context, controller, _) {
                        return Switch(
                          value: controller.isDark,
                          activeThumbColor: Theme.of(
                            context,
                          ).colorScheme.inverseSurface,
                          onChanged: (value) {
                            controller.toggleTheme(value);
                          },
                        );
                      },
                    ),
                  ),
                ),
                const SizedBox(height: 20),

                /// Settings Card
                _settingsTile(context, Icons.settings, "Settings"),
                _settingsTile(context, Icons.notifications, "Notifications"),
                _settingsTile(
                  context,
                  Icons.logout,
                  "Logout",
                  onTap: () async {
                    final confirm = await showDialog<bool>(
                      context: context,
                      builder: (context) {
                        return AlertDialog(
                          title: const Text("Logout"),
                          content: const Text(
                            "Are you sure you want to logout?",
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16),
                          ),
                          actions: [
                            TextButton(
                              onPressed: () => Navigator.pop(context, false),
                              child: Text(
                                "Cancel",
                                style: TextStyle(
                                  color: Theme.of(
                                    context,
                                  ).colorScheme.onSurface,
                                ),
                              ),
                            ),
                            FilledButton(
                              onPressed: () => Navigator.pop(context, true),
                              style: FilledButton.styleFrom(
                                backgroundColor: Theme.of(
                                  context,
                                ).colorScheme.error,
                                foregroundColor: Theme.of(
                                  context,
                                ).colorScheme.onError,
                              ),
                              child: const Text("Logout"),
                            ),
                          ],
                        );
                      },
                    );

                    if (confirm == true && context.mounted) {
                      await context
                          .read<LoginViewModel>()
                          .logout()
                          .whenComplete(() {
                            if (context.mounted) {
                              context.go(AppRoutes.sendOtpRoute);
                            }
                          });
                    }
                  },
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _infoTile(
    BuildContext context,
    IconData icon,
    String title,
    String value,
  ) {
    final primary = Theme.of(context).colorScheme.inverseSurface;

    return Card(
      child: ListTile(
        leading: Icon(icon, color: primary),
        title: Text(title),
        subtitle: Text(value),
      ),
    );
  }

  Widget _settingsTile(
    BuildContext context,
    IconData icon,
    String title, {
    VoidCallback? onTap,
  }) {
    final primary = Theme.of(context).colorScheme.inverseSurface;

    return Card(
      child: ListTile(
        leading: Icon(icon, color: primary),
        title: Text(title),
        trailing: const Icon(Icons.arrow_forward_ios, size: 16),
        onTap: onTap ?? () {},
      ),
    );
  }
}
