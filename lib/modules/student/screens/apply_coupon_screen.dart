import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../../../core/theme/colors.dart';
import '../../../core/widgets/premium_card.dart';
import '../../../core/widgets/gradient_button.dart';
import '../../../core/services/coupon_service.dart';

class ApplyCouponScreen extends StatefulWidget {
  final double? purchaseAmount;
  final String? courseId;

  const ApplyCouponScreen({
    super.key,
    this.purchaseAmount,
    this.courseId,
  });

  @override
  State<ApplyCouponScreen> createState() => _ApplyCouponScreenState();
}

class _ApplyCouponScreenState extends State<ApplyCouponScreen> {
  final CouponService _couponService = CouponService();
  final TextEditingController _couponController = TextEditingController();
  bool _isLoading = false;
  Map<String, dynamic>? _couponResult;

  @override
  void dispose() {
    _couponController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Apply Coupon Code'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            PremiumCard(
              padding: const EdgeInsets.all(24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Enter Coupon Code',
                    style: GoogleFonts.poppins(
                      fontSize: 20,
                      fontWeight: FontWeight.w600,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 20),
                  TextField(
                    controller: _couponController,
                    decoration: InputDecoration(
                      labelText: 'Coupon Code',
                      hintText: 'e.g., BKB-THR-SONA20',
                      prefixIcon: const Icon(Icons.local_offer),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      filled: true,
                      fillColor: AppColors.background,
                    ),
                    textCapitalization: TextCapitalization.characters,
                  ),
                  const SizedBox(height: 20),
                  GradientButton(
                    text: _isLoading ? 'Validating...' : 'Apply Coupon',
                    onPressed: _isLoading ? null : _applyCoupon,
                    width: double.infinity,
                  ),
                ],
              ),
            ),
            if (_couponResult != null) ...[
              const SizedBox(height: 24),
              _buildCouponResult(),
            ],
            const SizedBox(height: 24),
            _buildInfoSection(),
          ],
        ),
      ),
    );
  }

  Widget _buildCouponResult() {
    final success = _couponResult!['success'] as bool;
    final message = _couponResult!['message'] as String;

    return PremiumCard(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                success ? Icons.check_circle : Icons.error,
                color: success ? Colors.green : Colors.red,
                size: 32,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  message,
                  style: GoogleFonts.poppins(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: success ? Colors.green : Colors.red,
                  ),
                ),
              ),
            ],
          ),
          if (success) ...[
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppColors.primaryLight,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Column(
                children: [
                  Text(
                    'Discount Applied!',
                    style: GoogleFonts.poppins(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: AppColors.primary,
                    ),
                  ),
                  const SizedBox(height: 8),
                  if (widget.purchaseAmount != null)
                    Text(
                      'Original Price: ₹${widget.purchaseAmount!.toStringAsFixed(2)}',
                      style: GoogleFonts.poppins(
                        fontSize: 14,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  if (widget.purchaseAmount != null &&
                      _couponResult!['discountAmount'] != null)
                    Text(
                      'Discount: -₹${(_couponResult!['discountAmount'] as double).toStringAsFixed(2)}',
                      style: GoogleFonts.poppins(
                        fontSize: 14,
                        color: Colors.green,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  if (widget.purchaseAmount != null &&
                      _couponResult!['discountAmount'] != null)
                    Text(
                      'Final Price: ₹${(widget.purchaseAmount! - (_couponResult!['discountAmount'] as double)).toStringAsFixed(2)}',
                      style: GoogleFonts.poppins(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: AppColors.textPrimary,
                      ),
                    ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            GradientButton(
              text: 'Continue',
              onPressed: () {
                Navigator.of(context).pop(_couponResult);
              },
              width: double.infinity,
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildInfoSection() {
    return PremiumCard(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.info_outline, color: AppColors.primary),
              const SizedBox(width: 8),
              Text(
                'How to use coupon codes',
                style: GoogleFonts.poppins(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textPrimary,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          _buildInfoItem('1. Enter your coupon code in the field above'),
          _buildInfoItem('2. Click "Apply Coupon" to validate'),
          _buildInfoItem('3. If valid, discount will be applied automatically'),
          _buildInfoItem('4. Complete your purchase with the discounted price'),
        ],
      ),
    );
  }

  Widget _buildInfoItem(String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            margin: const EdgeInsets.only(top: 6, right: 12),
            width: 6,
            height: 6,
            decoration: BoxDecoration(
              color: AppColors.primary,
              shape: BoxShape.circle,
            ),
          ),
          Expanded(
            child: Text(
              text,
              style: GoogleFonts.poppins(
                fontSize: 14,
                color: AppColors.textSecondary,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _applyCoupon() async {
    if (_couponController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please enter a coupon code'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    setState(() {
      _isLoading = true;
      _couponResult = null;
    });

    final user = FirebaseAuth.instance.currentUser;
    if (user == null) {
      setState(() {
        _isLoading = false;
        _couponResult = {
          'success': false,
          'message': 'Please login to apply coupon',
        };
      });
      return;
    }

    final result = await _couponService.validateAndApplyCoupon(
      code: _couponController.text,
      userId: user.uid,
      userEmail: user.email ?? '',
      userName: user.displayName ?? 'User',
      purchaseAmount: widget.purchaseAmount,
      courseId: widget.courseId,
    );

    setState(() {
      _isLoading = false;
      _couponResult = result;
    });
  }
}








