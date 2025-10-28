import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:mytravaly/appDetails.dart';
import 'package:mytravaly/common/commonColor.dart';
import 'package:mytravaly/common/commonWidget.dart';
import 'package:mytravaly/homepage/view/homepage.dart';
import 'package:mytravaly/network/apiManager.dart';

class GoogleAuth extends StatefulWidget {
  const GoogleAuth({super.key});

  @override
  State<GoogleAuth> createState() => _GoogleAuthState();
}

class _GoogleAuthState extends State<GoogleAuth> {
  bool _isLoading = false;

  final ApiManager _apiManager = ApiManager();

  // Mock accounts
  final List<Map<String, String>> _mockAccounts = [
    {'name': 'Vinay Mirchandani', 'email': 'vinay@gmail.com', 'avatar': 'VM'},
    {
      'name': 'Smriti Mandhana',
      'email': 'smriti.mandhana@gmail.com',
      'avatar': 'SM',
    },
    {'name': 'Virat Kohli', 'email': 'virat.kohli@gmail.com', 'avatar': 'VK'},
  ];

  void _showAccountSelector() {
    showModalBottomSheet(
      context: context,
      backgroundColor: CommonColor.whiteColor,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder:
          (context) => Container(
            padding: const EdgeInsets.symmetric(vertical: 24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 24),
                  child: Row(
                    children: [
                      SvgPicture.asset(
                        'assets/images/svg/googleIcon.svg',
                        width: 32,
                        height: 32,
                      ),
                      const SizedBox(width: 12),
                      const Text(
                        'Choose an account',
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 8),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 24),
                  child: TextWidget(
                    text:
                    'to continue to MyTravaly',
                    fontSize: 14, color: Colors.grey[600],fontFamily: AppDetails.interRegular,
                  ),
                ),
                const SizedBox(height: 16),
                const Divider(height: 1),

                // Account list
                ListView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: _mockAccounts.length,
                  itemBuilder: (context, index) {
                    final account = _mockAccounts[index];
                    return InkWell(
                      onTap: () {
                        Navigator.pop(context);
                        _handleGoogleSignIn(account);
                      },
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 24,
                          vertical: 12,
                        ),
                        child: Row(
                          children: [
                            // Avatar
                            CircleAvatar(
                              radius: 20,
                              backgroundColor:
                                  Colors.primaries[index %
                                      Colors.primaries.length],
                              child: Text(
                                account['avatar']!,
                                style: const TextStyle(
                                  color: CommonColor.whiteColor,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ),
                            const SizedBox(width: 16),
                            // Account info
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    account['name']!,
                                    style: const TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    account['email']!,
                                    style: TextStyle(
                                      fontSize: 14,
                                      color: Colors.grey[600],
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ],
            ),
          ),
    );
  }

  Future<void> _handleGoogleSignIn(Map<String, String> account) async {
    setState(() => _isLoading = true);

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Signing in as ${account['email']}...'),
        duration: const Duration(seconds: 2),
        backgroundColor: CommonColor.primaryColor,
      ),
    );

    final registered = await _apiManager.registerDevice();

    if (!mounted) return;
    if (registered) {
      await Future.delayed(const Duration(seconds: 1));

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: TextWidget(text: 'Welcome, ${account['name']}!'),
          duration: const Duration(seconds: 2),
          backgroundColor: Colors.green,
        ),
      );

      await Future.delayed(const Duration(milliseconds: 300));

      if (!mounted) return;

      Navigator.of(context).pushReplacement(
        MaterialPageRoute(
          builder:
              (_) => HomePage(
                apiService: _apiManager,
                userName: account['name'] ?? "",
                userEmail: account['email'] ?? "",
              ),
        ),
      );
    } else {
      setState(() => _isLoading = false);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Failed to initialize. Please try again.'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          image: DecorationImage(
            image: AssetImage(
              "assets/images/79692c6c-7698-4aa3-8eda-1455a018e71f.png",
            ),
            fit: BoxFit.cover,
          ),
        ),
        child: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(24.0),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  // Google Sign-In Button
                  SizedBox(
                    width: double.infinity,
                    height: 56,
                    child: ElevatedButton(
                      onPressed: _isLoading ? null : _showAccountSelector,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: CommonColor.whiteColor,
                        foregroundColor: Colors.black87,
                        elevation: 2,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                          side: BorderSide(color: Colors.grey[300]!),
                        ),
                      ),
                      child:
                          _isLoading
                              ? const SizedBox(
                                width: 24,
                                height: 24,
                                child: CircularProgressIndicator(

                                  strokeWidth: 2,
                                  color: CommonColor.primaryColor,
                                ),
                              )
                              : Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  SvgPicture.asset(
                                    'assets/images/svg/googleIcon.svg',
                                    width: 24,
                                    height: 24,
                                  ),
                                  const SizedBox(width: 12),
                                  TextWidget(
                                    text: 'Continue with Google',
                                    fontSize: 16,
                                    fontWeight: FontWeight.w500,
                                    fontFamily: AppDetails.interSemiBold,
                                  ),
                                ],
                              ),
                    ),
                  ),
                  const SizedBox(height: 24),

                  // Privacy Text
                  TextWidget(
                    text:
                        'By continuing, you agree to our Terms of Service\nand Privacy Policy',
                    color: Colors.grey[800],
                    textAlign: TextAlign.center,
                    fontSize: 12,
                    fontFamily: AppDetails.interRegular,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
