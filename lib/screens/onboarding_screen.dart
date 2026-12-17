
import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';
import 'login_screen.dart';

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  // Controls the onboarding pages.
  final PageController controller = PageController();

  int currentPage = 0;

  // Content for the three onboarding screens.
  final List<Map<String, String>> pages = [
    {
      'image': 'assets/images/onboarding/meal_planning.png',
      'title': 'Plan Your Meals',
      'description':
      'Create daily and weekly meal plans, organise your favourite recipes and make mealtime easier.',
    },
    {
      'image': 'assets/images/onboarding/kitchen_management.png',
      'title': 'Manage Your Kitchen',
      'description':
      'Keep track of your ingredients, monitor expiry dates and organise everything in your kitchen.',
    },
    {
      'image': 'assets/images/onboarding/reduce_food_waste.png',
      'title': 'Reduce Food Waste',
      'description':
      'Create shopping lists, manage your groceries and make smarter food shopping decisions.',
    },
  ];

  // Move to the next page.
  void nextPage() {
    if (currentPage < pages.length - 1) {
      controller.nextPage(
        duration: const Duration(milliseconds: 400),
        curve: Curves.easeInOut,
      );
    } else {
      openLogin();
    }
  }

  // Navigate to the login screen.
  void openLogin() {
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (context) => const LoginScreen(),
      ),
    );
  }

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.warmCream,
      body: Stack(
        children: [
          // Full-screen botanical background.
          Positioned.fill(
            child: Image.asset(
              'assets/images/onboarding/onboarding_background.png',
              fit: BoxFit.fill,
            ),
          ),

          // Main onboarding layout.
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Column(
                children: [
                  // Header: centred logo and independent Skip button.
                  SizedBox(
                    width: double.infinity,
                    height: 135,
                    child: Stack(
                      children: [
                        // NutriNest logo.
                        Align(
                          alignment: Alignment.topCenter,
                          child: Image.asset(
                            'assets/images/NutriNest Healthy Living Logo.png',
                            width: 245,
                            height: 120,
                            fit: BoxFit.contain,
                          ),
                        ),

                        // Skip button at the top-right.
                        Positioned(
                          top: 12,
                          right: 0,
                          child: TextButton(
                            onPressed: openLogin,
                            style: TextButton.styleFrom(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 8,
                              ),
                              minimumSize: Size.zero,
                              tapTargetSize:
                              MaterialTapTargetSize.shrinkWrap,
                            ),
                            child: const Text(
                              'Skip',
                              style: TextStyle(
                                color: AppTheme.deepForest,
                                fontSize: 16,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),

                  // Three onboarding pages.
                  Expanded(
                    child: PageView.builder(
                      controller: controller,
                      itemCount: pages.length,
                      onPageChanged: (index) {
                        setState(() {
                          currentPage = index;
                        });
                      },
                      itemBuilder: (context, index) {
                        return Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            // Page illustration.
                            Image.asset(
                              pages[index]['image']!,
                              width: 310,
                              height: 270,
                              fit: BoxFit.contain,
                            ),

                            const SizedBox(height: 15),

                            // Page heading.
                            Text(
                              pages[index]['title']!,
                              textAlign: TextAlign.center,
                              style: const TextStyle(
                                fontSize: 27,
                                fontWeight: FontWeight.bold,
                                color: AppTheme.deepForest,
                              ),
                            ),

                            const SizedBox(height: 14),

                            // Decorative beige divider.
                            Container(
                              width: 65,
                              height: 3,
                              decoration: BoxDecoration(
                                color: AppTheme.naturalBeige,
                                borderRadius: BorderRadius.circular(10),
                              ),
                            ),

                            const SizedBox(height: 18),

                            // Page description.
                            Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 5,
                              ),
                              child: Text(
                                pages[index]['description']!,
                                textAlign: TextAlign.center,
                                style: const TextStyle(
                                  fontSize: 17,
                                  height: 1.5,
                                  fontWeight: FontWeight.w500,
                                  color: AppTheme.deepForest,
                                ),
                              ),
                            ),
                          ],
                        );
                      },
                    ),
                  ),

                  // Page indicators.
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: List.generate(
                      pages.length,
                          (index) {
                        return AnimatedContainer(
                          duration: const Duration(milliseconds: 300),
                          margin: const EdgeInsets.symmetric(
                            horizontal: 5,
                          ),
                          width: currentPage == index ? 25 : 9,
                          height: 9,
                          decoration: BoxDecoration(
                            color: currentPage == index
                                ? AppTheme.deepForest
                                : AppTheme.paleSage,
                            borderRadius: BorderRadius.circular(10),
                          ),
                        );
                      },
                    ),
                  ),

                  const SizedBox(height: 25),

                  // Next and Get Started button.
                  SizedBox(
                    width: double.infinity,
                    height: 55,
                    child: ElevatedButton(
                      onPressed: nextPage,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppTheme.deepForest,
                        foregroundColor: Colors.white,
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(17),
                        ),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            currentPage == pages.length - 1
                                ? 'Get Started'
                                : 'Next',
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(width: 10),
                          const Icon(
                            Icons.arrow_forward_rounded,
                            size: 20,
                          ),
                        ],
                      ),
                    ),
                  ),

                  const SizedBox(height: 18),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
