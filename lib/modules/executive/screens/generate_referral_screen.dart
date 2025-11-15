import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../core/theme/colors.dart';
import '../../../core/widgets/premium_card.dart';
import '../../../core/widgets/gradient_button.dart';

class GenerateReferralScreen extends StatefulWidget {
  const GenerateReferralScreen({super.key});

  @override
  State<GenerateReferralScreen> createState() => _GenerateReferralScreenState();
}

class _GenerateReferralScreenState extends State<GenerateReferralScreen> {
  final TextEditingController _codeController = TextEditingController();
  final TextEditingController _studentEmailController = TextEditingController();
  List<Map<String, dynamic>> _myReferralCodes = [];

  @override
  void initState() {
    super.initState();
    _loadReferralCodes();
  }

  @override
  void dispose() {
    _codeController.dispose();
    _studentEmailController.dispose();
    super.dispose();
  }

  void _loadReferralCodes() {
    // TODO: Load from Firestore
    setState(() {
      _myReferralCodes = [
        {'code': 'REF12345', 'uses': 5, 'maxUses': 10, 'discount': 10},
        {'code': 'REF67890', 'uses': 2, 'maxUses': 5, 'discount': 15},
        {'code': 'REFABCDE', 'uses': 8, 'maxUses': 20, 'discount': 20},
      ];
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Referral Codes'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Apply Referral Code Section
            PremiumCard(
              padding: const EdgeInsets.all(24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Apply Referral/Sales Code',
                    style: GoogleFonts.poppins(
                      fontSize: 20,
                      fontWeight: FontWeight.w600,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 20),
                  TextField(
                    controller: _codeController,
                    decoration: InputDecoration(
                      labelText: 'Enter Referral Code',
                      hintText: 'e.g., REF12345',
                      prefixIcon: const Icon(Icons.local_offer),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      filled: true,
                      fillColor: AppColors.background,
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: _studentEmailController,
                    decoration: InputDecoration(
                      labelText: 'Student Email',
                      hintText: 'student@example.com',
                      prefixIcon: const Icon(Icons.email),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      filled: true,
                      fillColor: AppColors.background,
                    ),
                  ),
                  const SizedBox(height: 20),
                  GradientButton(
                    text: 'Apply Code',
                    onPressed: () {
                      if (_codeController.text.isNotEmpty &&
                          _studentEmailController.text.isNotEmpty) {
                        _applyReferralCode();
                      }
                    },
                  ),
                ],
              ),
            ),

            const SizedBox(height: 24),

            // My Referral Codes Section
            Text(
              'My Referral Codes',
              style: GoogleFonts.poppins(
                fontSize: 20,
                fontWeight: FontWeight.w600,
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: 12),

            if (_myReferralCodes.isEmpty)
              PremiumCard(
                padding: const EdgeInsets.all(24),
                child: Center(
                  child: Column(
                    children: [
                      Icon(
                        Icons.local_offer_outlined,
                        size: 64,
                        color: AppColors.textSecondary,
                      ),
                      const SizedBox(height: 16),
                      Text(
                        'No referral codes yet',
                        style: GoogleFonts.poppins(
                          fontSize: 16,
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
              )
            else
              ...List.generate(_myReferralCodes.length, (index) {
                final code = _myReferralCodes[index];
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
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 8,
                              ),
                              decoration: BoxDecoration(
                                gradient: AppColors.primaryGradient,
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Text(
                                code['code'] as String,
                                style: GoogleFonts.poppins(
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.white,
                                ),
                              ),
                            ),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 4,
                              ),
                              decoration: BoxDecoration(
                                color: AppColors.primaryLight,
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Text(
                                '${code['discount']}% OFF',
                                style: GoogleFonts.poppins(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                  color: AppColors.primary,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        Row(
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Uses',
                                    style: GoogleFonts.poppins(
                                      fontSize: 12,
                                      color: AppColors.textSecondary,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    '${code['uses']} / ${code['maxUses']}',
                                    style: GoogleFonts.poppins(
                                      fontSize: 16,
                                      fontWeight: FontWeight.w600,
                                      color: AppColors.textPrimary,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Status',
                                    style: GoogleFonts.poppins(
                                      fontSize: 12,
                                      color: AppColors.textSecondary,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 8,
                                      vertical: 4,
                                    ),
                                    decoration: BoxDecoration(
                                      color: (code['uses'] as int) <
                                              (code['maxUses'] as int)
                                          ? Colors.green.withOpacity(0.1)
                                          : Colors.orange.withOpacity(0.1),
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                    child: Text(
                                      (code['uses'] as int) <
                                              (code['maxUses'] as int)
                                          ? 'Active'
                                          : 'Limit Reached',
                                      style: GoogleFonts.poppins(
                                        fontSize: 12,
                                        fontWeight: FontWeight.w600,
                                        color: (code['uses'] as int) <
                                                (code['maxUses'] as int)
                                            ? Colors.green
                                            : Colors.orange,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        ClipRRect(
                          borderRadius: BorderRadius.circular(8),
                          child: LinearProgressIndicator(
                            value: (code['uses'] as int) /
                                (code['maxUses'] as int),
                            backgroundColor: AppColors.divider,
                            valueColor: AlwaysStoppedAnimation<Color>(
                              (code['uses'] as int) < (code['maxUses'] as int)
                                  ? AppColors.primary
                                  : Colors.orange,
                            ),
                            minHeight: 8,
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              }),

            const SizedBox(height: 24),

            // Generate New Code Button
            GradientButton(
              text: 'Generate New Referral Code',
              onPressed: () {
                _generateNewCode();
              },
              width: double.infinity,
            ),
          ],
        ),
      ),
    );
  }

  void _applyReferralCode() {
    // TODO: Apply referral code via API
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          'Referral code ${_codeController.text} applied to ${_studentEmailController.text}',
        ),
        backgroundColor: AppColors.success,
      ),
    );
    _codeController.clear();
    _studentEmailController.clear();
  }

  void _generateNewCode() {
    // Generate a random referral code
    final newCode =
        'REF${DateTime.now().millisecondsSinceEpoch.toString().substring(7)}';

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(
          'New Referral Code Generated',
          style: GoogleFonts.poppins(fontWeight: FontWeight.w600),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                gradient: AppColors.primaryGradient,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                newCode,
                style: GoogleFonts.poppins(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
            ),
            const SizedBox(height: 16),
            Text(
              'Share this code with your customers to track enrollments',
              textAlign: TextAlign.center,
              style: GoogleFonts.poppins(
                fontSize: 14,
                color: AppColors.textSecondary,
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: Text('Close', style: GoogleFonts.poppins()),
          ),
          GradientButton(
            text: 'Copy Code',
            onPressed: () {
              // TODO: Copy to clipboard
              Navigator.of(context).pop();
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Code copied to clipboard'),
                  backgroundColor: AppColors.success,
                ),
              );
            },
            height: 40,
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
          ),
        ],
      ),
    );
  }
}
