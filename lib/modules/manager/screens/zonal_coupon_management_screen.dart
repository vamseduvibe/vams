import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../../../core/theme/colors.dart';
import '../../../core/widgets/premium_card.dart';
import '../../../core/widgets/gradient_button.dart';
import '../../../models/coupon_code_model.dart';
import '../../../core/services/coupon_service.dart';

class ZonalCouponManagementScreen extends StatefulWidget {
  const ZonalCouponManagementScreen({super.key});

  @override
  State<ZonalCouponManagementScreen> createState() => _ZonalCouponManagementScreenState();
}

class _ZonalCouponManagementScreenState extends State<ZonalCouponManagementScreen> {
  final CouponService _couponService = CouponService();

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;

    return Scaffold(
      appBar: AppBar(
        title: const Text('My Coupon Codes'),
        actions: [
          IconButton(
            icon: const Icon(Icons.add),
            onPressed: () => _showCreateLocalCouponDialog(context, user),
            tooltip: 'Create Local Coupon',
          ),
        ],
      ),
      body: StreamBuilder<List<CouponCodeModel>>(
        stream: _couponService.getCouponCodes(
          assignedTo: user?.uid ?? '',
          level: 'zonal',
        ),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (snapshot.hasError) {
            return Center(
              child: Text('Error: ${snapshot.error}'),
            );
          }

          final zonalCodes = snapshot.data ?? [];

          if (zonalCodes.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.local_offer_outlined,
                    size: 64,
                    color: AppColors.textSecondary,
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'No zonal coupon codes assigned yet',
                    style: GoogleFonts.poppins(
                      fontSize: 16,
                      color: AppColors.textSecondary,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Contact your Main Manager to get coupon codes assigned',
                    textAlign: TextAlign.center,
                    style: GoogleFonts.poppins(
                      fontSize: 14,
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
            );
          }

          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: zonalCodes.length,
            itemBuilder: (context, index) {
              final code = zonalCodes[index];
              return Padding(
                padding: const EdgeInsets.only(bottom: 16),
                child: _buildZonalCodeCard(context, code, user),
              );
            },
          );
        },
      ),
    );
  }

  Widget _buildZonalCodeCard(
    BuildContext context,
    CouponCodeModel code,
    User? user,
  ) {
    return PremiumCard(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  decoration: BoxDecoration(
                    gradient: AppColors.primaryGradient,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    code.code,
                    style: GoogleFonts.poppins(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: code.isActive
                      ? Colors.green.withOpacity(0.1)
                      : Colors.red.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  code.isActive ? 'Active' : 'Inactive',
                  style: GoogleFonts.poppins(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: code.isActive ? Colors.green : Colors.red,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: _buildInfoItem(
                  'Zone',
                  code.zone ?? 'N/A',
                  Icons.location_on,
                ),
              ),
              Expanded(
                child: _buildInfoItem(
                  'Discount',
                  '${code.discountPercent.toStringAsFixed(0)}%',
                  Icons.percent,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: _buildInfoItem(
                  'Uses',
                  '${code.currentUses} / ${code.maxUses}',
                  Icons.people,
                ),
              ),
              Expanded(
                child: _buildInfoItem(
                  'Status',
                  code.isFullyUsed ? 'Limit Reached' : 'Available',
                  Icons.info,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: LinearProgressIndicator(
              value: code.currentUses / code.maxUses,
              backgroundColor: AppColors.divider,
              valueColor: AlwaysStoppedAnimation<Color>(
                code.isFullyUsed ? Colors.orange : AppColors.primary,
              ),
              minHeight: 8,
            ),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: () {
                    // Show child codes
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => LocalCouponListScreen(parentCodeId: code.id),
                      ),
                    );
                  },
                  child: Text(
                    'View Local Codes',
                    style: GoogleFonts.poppins(),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: GradientButton(
                  text: 'Create Local Code',
                  onPressed: () => _showCreateLocalCouponForZonalDialog(
                    context,
                    user,
                    code,
                  ),
                  height: 40,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildInfoItem(String label, String value, IconData icon) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(icon, size: 16, color: AppColors.textSecondary),
            const SizedBox(width: 4),
            Text(
              label,
              style: GoogleFonts.poppins(
                fontSize: 12,
                color: AppColors.textSecondary,
              ),
            ),
          ],
        ),
        const SizedBox(height: 4),
        Text(
          value,
          style: GoogleFonts.poppins(
            fontSize: 16,
            fontWeight: FontWeight.w600,
            color: AppColors.textPrimary,
          ),
        ),
      ],
    );
  }

  void _showCreateLocalCouponDialog(BuildContext context, User? user) {
    // This would show a dialog to create a local coupon
    // For now, show a message that they need a zonal code first
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Please select a zonal code first'),
        backgroundColor: Colors.orange,
      ),
    );
  }

  void _showCreateLocalCouponForZonalDialog(
    BuildContext context,
    User? user,
    CouponCodeModel zonalCode,
  ) {
    final localManagerNameController = TextEditingController();
    final maxUsesController = TextEditingController(text: '50');

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(
          'Create Local Coupon',
          style: GoogleFonts.poppins(fontWeight: FontWeight.w600),
        ),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Zonal Code: ${zonalCode.code}',
                style: GoogleFonts.poppins(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: AppColors.primary,
                ),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: localManagerNameController,
                decoration: InputDecoration(
                  labelText: 'Local Manager/Ambassador Name *',
                  hintText: 'e.g., SONA, ANU',
                  prefixIcon: const Icon(Icons.person),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: maxUsesController,
                keyboardType: TextInputType.number,
                decoration: InputDecoration(
                  labelText: 'Max Uses *',
                  hintText: 'e.g., 50',
                  prefixIcon: const Icon(Icons.numbers),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: Text('Cancel', style: GoogleFonts.poppins()),
          ),
          GradientButton(
            text: 'Create Code',
            onPressed: () async {
              if (localManagerNameController.text.isEmpty ||
                  maxUsesController.text.isEmpty) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Please fill all fields'),
                    backgroundColor: Colors.red,
                  ),
                );
                return;
              }

              final result = await _couponService.createLocalCouponCode(
                parentCodeId: zonalCode.id,
                localManagerName: localManagerNameController.text,
                assignedTo: user?.uid ?? '',
                assignedToName: user?.displayName ?? 'Zonal Manager',
                assignedBy: zonalCode.assignedTo,
                assignedByName: zonalCode.assignedToName,
                discountPercent: zonalCode.discountPercent,
                maxUses: int.tryParse(maxUsesController.text) ?? 50,
              );

              if (mounted) {
                Navigator.of(context).pop();
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(result['message'] as String),
                    backgroundColor: result['success'] as bool
                        ? Colors.green
                        : Colors.red,
                  ),
                );
              }
            },
            height: 40,
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
          ),
        ],
      ),
    );
  }
}

// Screen to show local coupons for a zonal code
class LocalCouponListScreen extends StatelessWidget {
  final String parentCodeId;

  const LocalCouponListScreen({super.key, required this.parentCodeId});

  @override
  Widget build(BuildContext context) {
    final CouponService couponService = CouponService();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Local Coupon Codes'),
      ),
      body: StreamBuilder<List<CouponCodeModel>>(
        stream: couponService.getChildCouponCodes(parentCodeId),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (snapshot.hasError) {
            return Center(child: Text('Error: ${snapshot.error}'));
          }

          final localCodes = snapshot.data ?? [];

          if (localCodes.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.local_offer_outlined,
                    size: 64,
                    color: AppColors.textSecondary,
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'No local coupon codes yet',
                    style: GoogleFonts.poppins(
                      fontSize: 16,
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
            );
          }

          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: localCodes.length,
            itemBuilder: (context, index) {
              final code = localCodes[index];
              return Padding(
                padding: const EdgeInsets.only(bottom: 16),
                child: PremiumCard(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Expanded(
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 16,
                                vertical: 8,
                              ),
                              decoration: BoxDecoration(
                                gradient: AppColors.primaryGradient,
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Text(
                                code.code,
                                style: GoogleFonts.poppins(
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.white,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Text(
                        'Manager: ${code.localManagerName ?? 'N/A'}',
                        style: GoogleFonts.poppins(
                          fontSize: 14,
                          color: AppColors.textSecondary,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              'Uses: ${code.currentUses} / ${code.maxUses}',
                              style: GoogleFonts.poppins(
                                fontSize: 14,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: code.isActive
                                  ? Colors.green.withOpacity(0.1)
                                  : Colors.red.withOpacity(0.1),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Text(
                              code.isActive ? 'Active' : 'Inactive',
                              style: GoogleFonts.poppins(
                                fontSize: 12,
                                color: code.isActive ? Colors.green : Colors.red,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}

