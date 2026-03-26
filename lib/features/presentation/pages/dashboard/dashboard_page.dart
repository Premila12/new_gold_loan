import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../providers/app_providers.dart';

class DashboardPage extends ConsumerStatefulWidget {
  final String sessionToken;

  const DashboardPage({super.key, required this.sessionToken});

  @override
  ConsumerState<DashboardPage> createState() => _DashboardPageState();
}

class _DashboardPageState extends ConsumerState<DashboardPage> {
  @override
  void initState() {
    super.initState();
    // Fetch details as soon as dashboard loads
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(dashboardControllerProvider.notifier).loadUserDetails(widget.sessionToken);
    });
  }

  @override
  Widget build(BuildContext context) {
    final dashboardState = ref.watch(dashboardControllerProvider);

    return Scaffold(
      backgroundColor: const Color(0xFFF4F5F7),
      appBar: AppBar(
        backgroundColor: const Color(0xFF0F1E4A),
        elevation: 0,
        title: Row(
          children: [
            Image.asset('assets/images/hdfc_logo.png', height: 24, errorBuilder: (_, __, ___) => const Text("HDFC BANK", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold))),
            const SizedBox(width: 16),
            const Text("Apply for Gold Loan", style: TextStyle(fontSize: 16, color: Colors.white)),
          ],
        ),
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [
            // Top Banner and Stepper dummy UI
            Container(
              color: Colors.white,
              padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 24),
              child: Column(
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 16),
                    decoration: BoxDecoration(
                      color: const Color(0xFFE8F5E9),
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: Colors.green.shade200),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: const [
                        Icon(Icons.check_circle, color: Colors.green, size: 18),
                        SizedBox(width: 8),
                        Text("Mobile number verified successfully!", style: TextStyle(color: Colors.green, fontWeight: FontWeight.w600)),
                      ],
                    ),
                  ),
                  const SizedBox(height: 24),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      _buildStep("Basic Details", true),
                      Container(width: 40, height: 1, color: Colors.grey.shade300),
                      _buildStep("Loan Details", false),
                      Container(width: 40, height: 1, color: Colors.grey.shade300),
                      _buildStep("Appointment Details", false),
                    ],
                  ),
                ],
              ),
            ),
            
            const SizedBox(height: 24),

            // Main Content Area
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 40.0),
              child: dashboardState.isLoading 
                ? const Center(child: CircularProgressIndicator())
                : dashboardState.errorMessage != null && dashboardState.userDetails == null
                  ? Center(child: Text(dashboardState.errorMessage!, style: const TextStyle(color: Colors.red)))
                  : _buildDetailsContent(dashboardState.userDetails!),
            ),
          ],
        ),
      ),
      bottomNavigationBar: Container(
        padding: const EdgeInsets.all(16),
        color: const Color(0xFF0F1E4A),
        child: const Text("© Copyright HDFC Bank Ltd.", textAlign: TextAlign.center, style: TextStyle(color: Colors.white54, fontSize: 12)),
      ),
    );
  }

  Widget _buildDetailsContent(dynamic userDetails) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text("Hey ${userDetails.name?.split(' ').first ?? 'Customer'},", style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
        const SizedBox(height: 8),
        const Text("We've fetched some of your details.", style: TextStyle(color: Colors.grey, fontSize: 16)),
        const SizedBox(height: 24),
        
        // Details Card
        Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: Colors.grey.shade200),
          ),
          child: Column(
            children: [
              Container(
                padding: const EdgeInsets.all(16),
                decoration: const BoxDecoration(
                  color: Color(0xFFF4F6F9), // Light blueish header
                  borderRadius: BorderRadius.only(topLeft: Radius.circular(12), topRight: Radius.circular(12)),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: const [
                    Text("Your Details", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                    Icon(Icons.keyboard_arrow_up, color: Color(0xFF1C3FCA)),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(24.0),
                child: Column(
                  children: [
                    Row(
                      children: [
                        _buildDetailField("Title", "Mr"), // Mocked title since API doesn't return one
                        _buildDetailField("First Name", userDetails.name?.split(' ').first ?? "-"),
                        _buildDetailField("Last Name", userDetails.name?.split(' ').last ?? "-"),
                      ],
                    ),
                    const SizedBox(height: 24),
                    Row(
                      children: [
                        _buildDetailField("Gender", "Male"), // Mocked gender
                        _buildDetailField("Date of Birth", userDetails.dob ?? "-"),
                        Expanded(child: Container()), // Empty spacer for 3rd column
                      ],
                    ),
                    const SizedBox(height: 24),
                    Row(
                      children: [
                        _buildDetailField("PAN", _formatPan(userDetails.pan)),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildStep(String title, bool isActive) {
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: isActive ? const Color(0xFF1C3FCA).withOpacity(0.1) : Colors.transparent,
            border: Border.all(color: isActive ? const Color(0xFF1C3FCA) : Colors.grey.shade400, width: 1.5),
          ),
          child: Icon(isActive ? Icons.person : Icons.article_outlined, color: isActive ? const Color(0xFF1C3FCA) : Colors.grey.shade400, size: 16),
        ),
        const SizedBox(width: 8),
        Text(title, style: TextStyle(color: isActive ? const Color(0xFF1C3FCA) : Colors.grey.shade500, fontWeight: isActive ? FontWeight.bold : FontWeight.normal)),
      ],
    );
  }

  Widget _buildDetailField(String label, String value) {
    return Expanded(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: const TextStyle(color: Colors.grey, fontSize: 12)),
          const SizedBox(height: 4),
          Text(value, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14)),
        ],
      ),
    );
  }

  String _formatPan(String? pan) {
    if (pan == null || pan.isEmpty) return "-";
    return pan.split('').join(' '); // Formats PAN to "A B C D E 1 2 3 4 F"
  }
}
