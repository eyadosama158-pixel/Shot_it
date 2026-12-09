import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/app_palette.dart';
import '../../../core/constants/app_dimensions.dart';
import '../../../core/constants/app_typography.dart';
import '../../../data/models/delivery_address_model.dart';
import '../../../logic/cubits/auth/auth_cubit.dart';
import '../../../logic/cubits/auth/auth_state.dart';
import '../../../logic/cubits/customer/customer_cubit.dart';
import '../../../logic/cubits/customer/customer_state.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  User? _user;

  @override
  void initState() {
    super.initState();
    _user = FirebaseAuth.instance.currentUser;
  }

  String _displayName(CustomerProfileView? profile) {
    final fromProfile = profile?.fullName.trim();
    if (fromProfile != null && fromProfile.isNotEmpty) return fromProfile;
    final name = _user?.displayName?.trim();
    if (name != null && name.isNotEmpty) return name;
    return 'User';
  }

  String _email(CustomerProfileView? profile) {
    final fromProfile = profile?.email.trim();
    if (fromProfile != null && fromProfile.isNotEmpty) return fromProfile;
    final email = _user?.email?.trim();
    if (email != null && email.isNotEmpty) return email;
    return 'No email available';
  }

  Future<void> _showEditNameDialog() async {
    final currentUser = FirebaseAuth.instance.currentUser;
    if (currentUser == null) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('No authenticated user found.')),
      );
      return;
    }

    final controller = TextEditingController(
      text: currentUser.displayName ?? '',
    );
    bool isSaving = false;

    await showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              title: const Text('Edit Profile Name'),
              content: TextField(
                controller: controller,
                autofocus: true,
                textCapitalization: TextCapitalization.words,
                decoration: const InputDecoration(
                  labelText: 'Full Name',
                  hintText: 'Enter your name',
                  border: OutlineInputBorder(),
                ),
              ),
              actions: [
                TextButton(
                  onPressed: isSaving
                      ? null
                      : () => Navigator.of(dialogContext).pop(),
                  child: const Text('Cancel'),
                ),
                ElevatedButton(
                  onPressed: isSaving
                      ? null
                      : () async {
                          final newName = controller.text.trim();
                          if (newName.isEmpty) {
                            ScaffoldMessenger.of(this.context).showSnackBar(
                              const SnackBar(
                                content: Text('Name cannot be empty.'),
                              ),
                            );
                            return;
                          }
                          setDialogState(() => isSaving = true);
                          try {
                            final customerCubit = this.context
                                .read<CustomerCubit>();
                            await currentUser.updateDisplayName(newName);
                            await currentUser.reload();
                            if (!mounted) return;
                            setState(
                              () => _user = FirebaseAuth.instance.currentUser,
                            );
                            // keep Firestore profile in sync too
                            await customerCubit.syncIdentity(
                              fullName: newName,
                              email: currentUser.email,
                            );
                            if (!mounted) return;
                            if (dialogContext.mounted)
                              Navigator.of(dialogContext).pop();
                            ScaffoldMessenger.of(this.context).showSnackBar(
                              const SnackBar(
                                content: Text('Profile name updated.'),
                              ),
                            );
                          } catch (e) {
                            setDialogState(() => isSaving = false);
                            if (!mounted) return;
                            ScaffoldMessenger.of(this.context).showSnackBar(
                              const SnackBar(
                                content: Text('Failed to update name.'),
                              ),
                            );
                          }
                        },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: context.colors.primary,
                    foregroundColor: context.colors.onPrimary,
                  ),
                  child: isSaving
                      ? SizedBox(
                          width: 16,
                          height: 16,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            valueColor: AlwaysStoppedAnimation<Color>(
                              context.colors.onPrimary,
                            ),
                          ),
                        )
                      : const Text('Save'),
                ),
              ],
            );
          },
        );
      },
    );
    controller.dispose();
  }

  Future<void> _editPhone(String? current) async {
    final controller = TextEditingController(text: current ?? '');
    final value = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Edit Phone Number'),
        content: TextField(
          controller: controller,
          keyboardType: TextInputType.phone,
          decoration: const InputDecoration(
            labelText: 'Phone Number',
            border: OutlineInputBorder(),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(ctx, controller.text.trim()),
            child: const Text('Save'),
          ),
        ],
      ),
    );
    controller.dispose();
    if (value == null || !mounted) return;
    final ok = await context.read<CustomerCubit>().savePhoneNumber(value);
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          ok ? 'Phone number saved.' : 'Failed to save phone number.',
        ),
      ),
    );
  }

  Future<void> _editLocation(DeliveryAddressModel? current) async {
    final result = await context.push<DeliveryAddressModel>(
      '/location-picker',
      extra: current,
    );
    if (!mounted || result == null) return;
    final ok = await context.read<CustomerCubit>().saveDeliveryAddress(result);
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          ok ? 'Delivery address saved.' : 'Failed to save delivery address.',
        ),
      ),
    );
  }

  Widget _buildDefaultAvatarIcon() {
    return Center(
      child: Icon(
        Icons.person_rounded,
        size: 48,
        color: context.colors.primary,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final photoUrl = _user?.photoURL?.trim();

    return BlocListener<AuthCubit, AuthState>(
      listener: (context, state) {
        if (state is AuthUnauthenticated) {
          context.go('/login');
        } else if (state is AuthError) {
          ScaffoldMessenger.of(context)
              .showSnackBar(SnackBar(content: Text(state.message)));
        }
      },
      child: Scaffold(
        backgroundColor: context.colors.surface,
        appBar: AppBar(
          backgroundColor: context.colors.surface,
          elevation: 0,
          title: Text('Customer Profile', style: AppTypography.headlineSm),
          centerTitle: true,
          actions: [
            IconButton(
              icon: Icon(
                Icons.settings_outlined,
                color: context.colors.onSurface,
              ),
              onPressed: () {},
            ),
          ],
        ),
        body: SafeArea(
          child: BlocBuilder<CustomerCubit, CustomerState>(
            builder: (context, customerState) {
              final profile = customerState.profile == null
                  ? null
                  : CustomerProfileView(
                      fullName: customerState.profile!.fullName,
                      email: customerState.profile!.email,
                      phoneNumber: customerState.profile!.phoneNumber,
                      deliveryAddress: customerState.profile!.deliveryAddress,
                    );
              final address = profile?.deliveryAddress;
              final phone = profile?.phoneNumber?.trim();

              return SingleChildScrollView(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppDimensions.pageMargin,
                  vertical: AppDimensions.gutterMd,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Center(
                      child: Column(
                        children: [
                          Stack(
                            children: [
                              Container(
                                width: 88,
                                height: 88,
                                decoration: BoxDecoration(
                                  color: context.colors.surfaceContainerLow,
                                  shape: BoxShape.circle,
                                  border: Border.all(
                                    color: context.colors.primary,
                                    width: 2,
                                  ),
                                ),
                                child: (photoUrl != null && photoUrl.isNotEmpty)
                                    ? ClipOval(
                                        child: Image.network(
                                          photoUrl,
                                          width: 88,
                                          height: 88,
                                          fit: BoxFit.cover,
                                          errorBuilder: (_, _, _) =>
                                              _buildDefaultAvatarIcon(),
                                        ),
                                      )
                                    : _buildDefaultAvatarIcon(),
                              ),
                              Positioned(
                                bottom: 0,
                                right: 0,
                                child: GestureDetector(
                                  onTap: _showEditNameDialog,
                                  child: Container(
                                    width: 28,
                                    height: 28,
                                    decoration: BoxDecoration(
                                      color: context.colors.primary,
                                      shape: BoxShape.circle,
                                    ),
                                    child: Icon(
                                      Icons.edit_rounded,
                                      size: 16,
                                      color: context.colors.onPrimary,
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: AppDimensions.gutterMd),
                          Text(
                            _displayName(profile),
                            style: AppTypography.headlineSm,
                          ),
                          const SizedBox(height: 2),
                          Text(
                            _email(profile),
                            style: AppTypography.bodySm.copyWith(
                              color: context.colors.onSurfaceVariant,
                            ),
                          ),
                          if (customerState.status == CustomerStatus.loading)
                            Padding(
                              padding: const EdgeInsets.only(top: 8),
                              child: Text(
                                'Loading profile...',
                                style: AppTypography.bodySm.copyWith(
                                  color: context.colors.onSurfaceVariant,
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),
                    const SizedBox(height: AppDimensions.section),

                    Text('Personal Information', style: AppTypography.titleLg),
                    const SizedBox(height: AppDimensions.gutterSm),
                    _infoCard([
                      _infoRow('Full Name', _displayName(profile)),
                      _infoRow('Email', _email(profile)),
                      _infoRow(
                        'Phone Number',
                        (phone == null || phone.isEmpty) ? 'Not set' : phone,
                        trailing: TextButton(
                          onPressed: () => _editPhone(phone),
                          child: const Text('Edit'),
                        ),
                      ),
                    ]),

                    const SizedBox(height: AppDimensions.gutterLg),
                    Text('Delivery Information', style: AppTypography.titleLg),
                    const SizedBox(height: AppDimensions.gutterSm),
                    _infoCard([
                      _infoRow(
                        'Full Address',
                        address?.fullAddress.isNotEmpty == true
                            ? address!.fullAddress
                            : 'Not set',
                      ),
                      _infoRow(
                        'City',
                        (address?.city?.trim().isNotEmpty == true)
                            ? address!.city!
                            : 'Not set',
                      ),
                      _infoRow(
                        'Area',
                        (address?.area?.trim().isNotEmpty == true)
                            ? address!.area!
                            : 'Not set',
                      ),
                      _infoRow('Building / Apt', _buildingApt(address)),
                    ]),
                    const SizedBox(height: AppDimensions.gutterSm),
                    Align(
                      alignment: Alignment.centerRight,
                      child: OutlinedButton.icon(
                        onPressed: () => _editLocation(address),
                        icon: const Icon(
                          Icons.edit_location_alt_outlined,
                          size: 18,
                        ),
                        label: Text(
                          address == null ? 'Add location' : 'Edit location',
                        ),
                      ),
                    ),

                    if (customerState.message != null) ...[
                      const SizedBox(height: AppDimensions.gutterSm),
                      Text(
                        customerState.message ?? '',
                        style: AppTypography.bodySm.copyWith(
                          color: context.colors.error,
                        ),
                      ),
                    ],

                    const SizedBox(height: AppDimensions.section),
                    _buildMenuItem(
                      context,
                      icon: Icons.receipt_long_rounded,
                      title: 'Order History',
                      subtitle: 'Track past orders and delivery status',
                      onTap: () => context.push('/order-history'),
                    ),
                    const SizedBox(height: AppDimensions.gutterSm),
                    _buildMenuItem(
                      context,
                      icon: Icons.logout_rounded,
                      title: 'Sign Out',
                      subtitle: 'Log out from this device',
                      iconColor: context.colors.error,
                      onTap: () => context.read<AuthCubit>().logout(),
                    ),
                  ],
                ),
              );
            },
          ),
        ),
      ),
    );
  }

  String _buildingApt(DeliveryAddressModel? a) {
    if (a == null) return 'Not set';
    final parts = <String>[];
    if ((a.building ?? '').trim().isNotEmpty) parts.add('Bldg ${a.building}');
    if ((a.apartment ?? '').trim().isNotEmpty) parts.add('Apt ${a.apartment}');
    if ((a.floor ?? '').trim().isNotEmpty) parts.add('Floor ${a.floor}');
    return parts.isEmpty ? 'Not set' : parts.join(', ');
  }

  Widget _infoCard(List<Widget> children) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(AppDimensions.gutterMd),
      decoration: BoxDecoration(
        color: context.colors.surfaceContainerLow,
        borderRadius: BorderRadius.circular(AppDimensions.radiusMd),
        border: Border.all(
          color: context.colors.outlineVariant.withValues(alpha: 0.5),
        ),
      ),
      child: Column(children: children),
    );
  }

  Widget _infoRow(String label, String value, {Widget? trailing}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 110,
            child: Text(
              label,
              style: AppTypography.labelMd.copyWith(
                color: context.colors.onSurfaceVariant,
              ),
            ),
          ),
          Expanded(child: Text(value, style: AppTypography.bodyMd)),
          ?trailing,
        ],
      ),
    );
  }

  Widget _buildMenuItem(
    BuildContext context, {
    required IconData icon,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
    Color? iconColor,
  }) {
    final resolvedIconColor = iconColor ?? context.colors.primary;
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(AppDimensions.gutterMd),
        decoration: BoxDecoration(
          color: context.colors.surfaceContainerLow,
          borderRadius: BorderRadius.circular(AppDimensions.radiusMd),
          border: Border.all(
            color: context.colors.outlineVariant.withValues(alpha: 0.5),
          ),
        ),
        child: Row(
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: resolvedIconColor.withValues(alpha: 0.1),
                shape: BoxShape.circle,
              ),
              child: Icon(icon, color: resolvedIconColor, size: 20),
            ),
            const SizedBox(width: AppDimensions.gutterMd),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: AppTypography.titleMd),
                  Text(
                    subtitle,
                    style: AppTypography.bodySm.copyWith(
                      color: context.colors.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
            Icon(
              Icons.arrow_forward_ios_rounded,
              size: 16,
              color: context.colors.outline,
            ),
          ],
        ),
      ),
    );
  }
}

class CustomerProfileView {
  final String fullName;
  final String email;
  final String? phoneNumber;
  final DeliveryAddressModel? deliveryAddress;
  const CustomerProfileView({
    required this.fullName,
    required this.email,
    this.phoneNumber,
    this.deliveryAddress,
  });
}
