import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../../core/theme/colors.dart';
import '../../../core/widgets/premium_card.dart';
import '../../../core/services/coupon_service.dart';
import 'package:intl/intl.dart';

class CouponReportsScreen extends StatefulWidget {
  const CouponReportsScreen({super.key});

  @override
  State<CouponReportsScreen> createState() => _CouponReportsScreenState();
}

class _CouponReportsScreenState extends State<CouponReportsScreen> {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  String _selectedFilter = 'all'; // all, zonal, local

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Coupon Reports'),
        actions: [
          PopupMenuButton<String>(
            onSelected: (value) {
              setState(() {
                _selectedFilter = value;
              });
            },
            itemBuilder: (context) => [
              const PopupMenuItem(value: 'all', child: Text('All Levels')),
              const PopupMenuItem(value: 'zonal', child: Text('Zonal Only')),
              const PopupMenuItem(value: 'local', child: Text('Local Only')),
            ],
            child: const Icon(Icons.filter_list),
          ),
        ],
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream: _firestore
            .collection(CouponService.couponUsagesCollection)
            .orderBy('usedAt', descending: true)
            .snapshots(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (snapshot.hasError) {
            return Center(child: Text('Error: ${snapshot.error}'));
          }

          final usages = snapshot.data?.docs ?? [];

          // Filter by level if needed
          final filteredUsages = _selectedFilter == 'all'
              ? usages
              : usages.where((doc) {
                  // We need to check the coupon code level
                  // For now, we'll show all
                  return true;
                }).toList();

          if (filteredUsages.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.analytics_outlined,
                    size: 64,
                    color: AppColors.textSecondary,
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'No coupon usage data yet',
                    style: GoogleFonts.poppins(
                      fontSize: 16,
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
            );
          }

          // Calculate summary statistics
          final totalUses = filteredUsages.length;
          final totalSales = filteredUsages.fold<double>(
            0.0,
            (sum, doc) {
              final data = doc.data() as Map<String, dynamic>;
              return sum + ((data['purchaseAmount'] ?? 0.0) as num).toDouble();
            },
          );
          final totalDiscount = filteredUsages.fold<double>(
            0.0,
            (sum, doc) {
              final data = doc.data() as Map<String, dynamic>;
              return sum + ((data['discountAmount'] ?? 0.0) as num).toDouble();
            },
          );

          // Group by manager
          final Map<String, Map<String, dynamic>> managerStats = {};
          for (final doc in filteredUsages) {
            final data = doc.data() as Map<String, dynamic>;
            final managerId = data['managerId'] as String? ?? 'Unknown';
            final managerName = data['managerName'] as String? ?? 'Unknown';
            final zone = data['zone'] as String? ?? 'Unknown';

            if (!managerStats.containsKey(managerId)) {
              managerStats[managerId] = {
                'name': managerName,
                'zone': zone,
                'uses': 0,
                'sales': 0.0,
              };
            }

            managerStats[managerId]!['uses'] =
                (managerStats[managerId]!['uses'] as int) + 1;
            managerStats[managerId]!['sales'] =
                (managerStats[managerId]!['sales'] as double) +
                    ((data['purchaseAmount'] ?? 0.0) as num).toDouble();
          }

          return SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Summary Cards
                Row(
                  children: [
                    Expanded(
                      child: _buildStatCard(
                        'Total Uses',
                        totalUses.toString(),
                        Icons.local_offer,
                        AppColors.primary,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _buildStatCard(
                        'Total Sales',
                        '₹${totalSales.toStringAsFixed(0)}',
                        Icons.attach_money,
                        Colors.green,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: _buildStatCard(
                        'Total Discount',
                        '₹${totalDiscount.toStringAsFixed(0)}',
                        Icons.percent,
                        Colors.orange,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _buildStatCard(
                        'Managers',
                        managerStats.length.toString(),
                        Icons.people,
                        Colors.blue,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 24),
                // Manager Performance Table
                Text(
                  'Manager Performance',
                  style: GoogleFonts.poppins(
                    fontSize: 20,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 12),
                ...managerStats.entries.map((entry) {
                  final stats = entry.value;
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: PremiumCard(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      stats['name'] as String,
                                      style: GoogleFonts.poppins(
                                        fontSize: 16,
                                        fontWeight: FontWeight.w600,
                                        color: AppColors.textPrimary,
                                      ),
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      'Zone: ${stats['zone'] as String}',
                                      style: GoogleFonts.poppins(
                                        fontSize: 12,
                                        color: AppColors.textSecondary,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 12),
                          Row(
                            children: [
                              Expanded(
                                child: _buildStatItem(
                                  'Uses',
                                  stats['uses'].toString(),
                                ),
                              ),
                              Expanded(
                                child: _buildStatItem(
                                  'Sales',
                                  '₹${(stats['sales'] as double).toStringAsFixed(0)}',
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  );
                }).toList(),
                const SizedBox(height: 24),
                // Recent Usage List
                Text(
                  'Recent Usage',
                  style: GoogleFonts.poppins(
                    fontSize: 20,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 12),
                ...filteredUsages.take(10).map((doc) {
                  final data = doc.data() as Map<String, dynamic>;
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: PremiumCard(
                      padding: const EdgeInsets.all(16),
                      child: Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  data['couponCode'] as String? ?? 'N/A',
                                  style: GoogleFonts.poppins(
                                    fontSize: 14,
                                    fontWeight: FontWeight.w600,
                                    color: AppColors.textPrimary,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  data['userName'] as String? ?? 'Unknown',
                                  style: GoogleFonts.poppins(
                                    fontSize: 12,
                                    color: AppColors.textSecondary,
                                  ),
                                ),
                                if (data['usedAt'] != null)
                                  Text(
                                    DateFormat('MMM dd, yyyy HH:mm').format(
                                      (data['usedAt'] as Timestamp).toDate(),
                                    ),
                                    style: GoogleFonts.poppins(
                                      fontSize: 11,
                                      color: AppColors.textSecondary,
                                    ),
                                  ),
                              ],
                            ),
                          ),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: [
                              if (data['purchaseAmount'] != null)
                                Text(
                                  '₹${((data['purchaseAmount'] as num).toDouble()).toStringAsFixed(0)}',
                                  style: GoogleFonts.poppins(
                                    fontSize: 14,
                                    fontWeight: FontWeight.w600,
                                    color: Colors.green,
                                  ),
                                ),
                              if (data['discountAmount'] != null)
                                Text(
                                  '-₹${((data['discountAmount'] as num).toDouble()).toStringAsFixed(0)}',
                                  style: GoogleFonts.poppins(
                                    fontSize: 12,
                                    color: Colors.orange,
                                  ),
                                ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  );
                }).toList(),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildStatCard(String title, String value, IconData icon, Color color) {
    return PremiumCard(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Icon(icon, color: color, size: 24),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            value,
            style: GoogleFonts.poppins(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            title,
            style: GoogleFonts.poppins(
              fontSize: 12,
              color: AppColors.textSecondary,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatItem(String label, String value) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: GoogleFonts.poppins(
            fontSize: 12,
            color: AppColors.textSecondary,
          ),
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
}




