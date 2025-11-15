import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../../../core/theme/colors.dart';
import '../../../core/widgets/premium_card.dart';
import '../../../core/widgets/gradient_button.dart';
import '../../../models/coupon_batch_model.dart';
import '../../../core/services/coupon_service.dart';
import 'package:intl/intl.dart';

class CouponBatchManagementScreen extends StatefulWidget {
  const CouponBatchManagementScreen({super.key});

  @override
  State<CouponBatchManagementScreen> createState() => _CouponBatchManagementScreenState();
}

class _CouponBatchManagementScreenState extends State<CouponBatchManagementScreen> {
  final CouponService _couponService = CouponService();
  final List<String> _availableZones = [
    'Thrissur',
    'Kochi',
    'Calicut',
    'Trivandrum',
    'Kollam',
    'Alappuzha',
    'Kottayam',
    'Palakkad',
    'Malappuram',
    'Kannur',
  ];

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;
    
    return Scaffold(
      appBar: AppBar(
        title: const Text('Coupon Batch Management'),
        actions: [
          IconButton(
            icon: const Icon(Icons.add),
            onPressed: () => _showCreateBatchDialog(context, user),
          ),
        ],
      ),
      body: StreamBuilder<List<CouponBatchModel>>(
        stream: _couponService.getCouponBatches(createdBy: user?.uid),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (snapshot.hasError) {
            return Center(
              child: Text('Error: ${snapshot.error}'),
            );
          }

          final batches = snapshot.data ?? [];

          if (batches.isEmpty) {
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
                    'No coupon batches yet',
                    style: GoogleFonts.poppins(
                      fontSize: 16,
                      color: AppColors.textSecondary,
                    ),
                  ),
                  const SizedBox(height: 24),
                  GradientButton(
                    text: 'Create First Batch',
                    onPressed: () => _showCreateBatchDialog(context, user),
                  ),
                ],
              ),
            );
          }

          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: batches.length,
            itemBuilder: (context, index) {
              final batch = batches[index];
              return Padding(
                padding: const EdgeInsets.only(bottom: 16),
                child: _buildBatchCard(context, batch),
              );
            },
          );
        },
      ),
    );
  }

  Widget _buildBatchCard(BuildContext context, CouponBatchModel batch) {
    return PremiumCard(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                decoration: BoxDecoration(
                  gradient: AppColors.primaryGradient,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  batch.baseCode,
                  style: GoogleFonts.poppins(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: batch.isActive && !batch.isExpired
                      ? Colors.green.withOpacity(0.1)
                      : Colors.red.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  batch.isActive && !batch.isExpired ? 'Active' : 'Inactive',
                  style: GoogleFonts.poppins(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: batch.isActive && !batch.isExpired
                        ? Colors.green
                        : Colors.red,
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
                  'Discount',
                  '${batch.discountPercent.toStringAsFixed(0)}%',
                  Icons.percent,
                ),
              ),
              Expanded(
                child: _buildInfoItem(
                  'Expiry',
                  DateFormat('MMM dd, yyyy').format(batch.expiryDate),
                  Icons.calendar_today,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            'Assigned Zones:',
            style: GoogleFonts.poppins(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: batch.assignedZones.map((zone) {
              return Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: AppColors.primaryLight,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  zone,
                  style: GoogleFonts.poppins(
                    fontSize: 12,
                    color: AppColors.primary,
                  ),
                ),
              );
            }).toList(),
          ),
          if (batch.description != null) ...[
            const SizedBox(height: 12),
            Text(
              batch.description!,
              style: GoogleFonts.poppins(
                fontSize: 12,
                color: AppColors.textSecondary,
              ),
            ),
          ],
          const SizedBox(height: 16),
          GradientButton(
            text: 'Assign to Zonal Managers',
            onPressed: () {
              // Navigate to zonal assignment screen
              // TODO: Implement navigation
            },
            width: double.infinity,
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

  void _showCreateBatchDialog(BuildContext context, User? user) {
    final baseCodeController = TextEditingController();
    final discountController = TextEditingController();
    final descriptionController = TextEditingController();
    DateTime? selectedExpiryDate;
    final Set<String> selectedZones = {};
    int? maxUses;

    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: Text(
            'Create Coupon Batch',
            style: GoogleFonts.poppins(fontWeight: FontWeight.w600),
          ),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                TextField(
                  controller: baseCodeController,
                  decoration: InputDecoration(
                    labelText: 'Base Code *',
                    hintText: 'e.g., BKB, ALX',
                    prefixIcon: const Icon(Icons.code),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                TextField(
                  controller: discountController,
                  keyboardType: TextInputType.number,
                  decoration: InputDecoration(
                    labelText: 'Discount % *',
                    hintText: 'e.g., 20',
                    prefixIcon: const Icon(Icons.percent),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                InkWell(
                  onTap: () async {
                    final date = await showDatePicker(
                      context: context,
                      initialDate: DateTime.now().add(const Duration(days: 30)),
                      firstDate: DateTime.now(),
                      lastDate: DateTime.now().add(const Duration(days: 365)),
                    );
                    if (date != null) {
                      setDialogState(() {
                        selectedExpiryDate = date;
                      });
                    }
                  },
                  child: Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      border: Border.all(color: AppColors.divider),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Row(
                      children: [
                        const Icon(Icons.calendar_today),
                        const SizedBox(width: 12),
                        Text(
                          selectedExpiryDate == null
                              ? 'Select Expiry Date *'
                              : DateFormat('MMM dd, yyyy').format(selectedExpiryDate!),
                          style: GoogleFonts.poppins(
                            color: selectedExpiryDate == null
                                ? AppColors.textSecondary
                                : AppColors.textPrimary,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  'Select Zones *',
                  style: GoogleFonts.poppins(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: _availableZones.map((zone) {
                    final isSelected = selectedZones.contains(zone);
                    return FilterChip(
                      label: Text(zone),
                      selected: isSelected,
                      onSelected: (selected) {
                        setDialogState(() {
                          if (selected) {
                            selectedZones.add(zone);
                          } else {
                            selectedZones.remove(zone);
                          }
                        });
                      },
                    );
                  }).toList(),
                ),
                const SizedBox(height: 16),
                TextField(
                  controller: descriptionController,
                  decoration: InputDecoration(
                    labelText: 'Description (Optional)',
                    prefixIcon: const Icon(Icons.description),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  maxLines: 2,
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
              text: 'Create Batch',
              onPressed: () async {
                if (baseCodeController.text.isEmpty ||
                    discountController.text.isEmpty ||
                    selectedExpiryDate == null ||
                    selectedZones.isEmpty) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Please fill all required fields'),
                      backgroundColor: Colors.red,
                    ),
                  );
                  return;
                }

                final result = await _couponService.createCouponBatch(
                  baseCode: baseCodeController.text,
                  discountPercent: double.tryParse(discountController.text) ?? 0,
                  expiryDate: selectedExpiryDate!,
                  assignedZones: selectedZones.toList(),
                  createdBy: user?.uid ?? '',
                  createdByName: user?.displayName ?? 'Admin',
                  maxUses: maxUses,
                  description: descriptionController.text.isEmpty
                      ? null
                      : descriptionController.text,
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
      ),
    );
  }
}

