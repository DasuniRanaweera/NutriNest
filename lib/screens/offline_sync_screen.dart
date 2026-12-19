
import 'package:material_ui/material_ui.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../theme/app_theme.dart';

class OfflineSyncScreen extends StatefulWidget {
  const OfflineSyncScreen({super.key});

  @override
  State<OfflineSyncScreen> createState() =>
      _OfflineSyncScreenState();
}

class _OfflineSyncScreenState extends State<OfflineSyncScreen> {

  // ------------------------------------------
  // VARIABLES
  // ------------------------------------------

  bool offlineMode = true;
  bool autoSync = true;
  bool isLoading = false;

  String lastSynced = 'Not synced yet';
  String syncStatus = 'Not synced yet';

  bool hasSynced = false;

  final FirebaseFirestore _db = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  // ------------------------------------------
  // INITIALIZE SCREEN
  // ------------------------------------------

  @override
  void initState() {
    super.initState();
    loadSettings();
  }

  // ------------------------------------------
  // LOAD SAVED SETTINGS
  // ------------------------------------------

  Future<void> loadSettings() async {
    final prefs = await SharedPreferences.getInstance();

    final savedOfflineMode =
        prefs.getBool('offlineMode') ?? true;

    final savedAutoSync =
        prefs.getBool('autoSync') ?? true;

    final savedLastSynced =
        prefs.getString('lastSynced') ?? 'Not synced yet';

    if (!mounted) return;

    setState(() {
      offlineMode = savedOfflineMode;
      autoSync = savedAutoSync;
      lastSynced = savedLastSynced;

      hasSynced = savedLastSynced != 'Not synced yet';

      syncStatus = hasSynced
          ? 'All Data Synced'
          : 'Not synced yet';
    });

    if (savedAutoSync) {
      await syncData(showMessage: false);
    }
  }

  // ------------------------------------------
  // SAVE OFFLINE MODE
  // ------------------------------------------

  Future<void> saveOfflineMode(bool value) async {
    final prefs = await SharedPreferences.getInstance();

    await prefs.setBool('offlineMode', value);

    if (!mounted) return;

    setState(() {
      offlineMode = value;
    });
  }

  // ------------------------------------------
  // SAVE AUTO SYNC
  // ------------------------------------------

  Future<void> saveAutoSync(bool value) async {
    final prefs = await SharedPreferences.getInstance();

    await prefs.setBool('autoSync', value);

    if (!mounted) return;

    setState(() {
      autoSync = value;
    });

    if (value) {
      await syncData(showMessage: false);
    }
  }

  // ------------------------------------------
  // FIREBASE SYNC CHECK
  // ------------------------------------------

  Future<void> syncData({bool showMessage = true}) async {

    if (isLoading) return;

    final user = _auth.currentUser;

    if (user == null) {
      showSyncError('Please log in to sync your data.');
      return;
    }

    setState(() {
      isLoading = true;
      syncStatus = 'Checking Firebase...';
    });

    try {

      final collections = [
        'mealPlans',
        'recipes',
        'ingredients',
        'shoppingItems',
      ];

      // Check all four Firebase collections.
      for (final collectionName in collections) {
        await _db
            .collection('users')
            .doc(user.uid)
            .collection(collectionName)
            .get(
          const GetOptions(source: Source.server),
        );
      }

      // Get current date and time.
      final now = DateTime.now();

      final formattedDate =
          '${now.day} ${_monthName(now.month)} ${now.year}, '
          '${_formatTime(now)}';

      // Save the latest successful check.
      final prefs = await SharedPreferences.getInstance();

      await prefs.setString('lastSynced', formattedDate);

      if (!mounted) return;

      setState(() {
        lastSynced = formattedDate;
        syncStatus = 'All Data Synced';
        hasSynced = true;
        isLoading = false;
      });

      if (showMessage) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: const Text(
              'Firebase connection checked successfully.',
            ),
            backgroundColor: AppTheme.botanicalGreen,
            behavior: SnackBarBehavior.floating,
          ),
        );
      }

    } catch (error) {

      if (!mounted) return;

      setState(() {
        syncStatus = 'Sync unavailable';
        isLoading = false;
      });

      if (showMessage) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'Could not contact Firebase. Check your internet connection.',
            ),
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    }
  }

  // ------------------------------------------
  // ERROR MESSAGE
  // ------------------------------------------

  void showSyncError(String message) {

    if (!mounted) return;

    setState(() {
      syncStatus = 'Sync unavailable';
      isLoading = false;
    });

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  // ------------------------------------------
  // DATE AND TIME
  // ------------------------------------------

  String _monthName(int month) {
    const months = [
      'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
      'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
    ];

    return months[month - 1];
  }

  String _formatTime(DateTime date) {
    final hour = date.hour % 12 == 0 ? 12 : date.hour % 12;

    final minute =
    date.minute.toString().padLeft(2, '0');

    final period = date.hour >= 12 ? 'PM' : 'AM';

    return '$hour:$minute $period';
  }

  // ------------------------------------------
  // MAIN SCREEN
  // ------------------------------------------

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.warmCream,

      // ----------------------------------
      // APP BAR
      // ----------------------------------

      appBar: AppBar(
        backgroundColor: AppTheme.deepForest,
        foregroundColor: Colors.white,
        elevation: 0,
        centerTitle: true,

        leading: IconButton(
          onPressed: () {
            Navigator.pop(context);
          },
          icon: const Icon(
            Icons.arrow_back_rounded,
            size: 26,
          ),
        ),

        title: const Text(
          'Offline & Sync',
          style: TextStyle(
            fontSize: 21,
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
      ),

      // ----------------------------------
      // FULL PAGE BACKGROUND AND CONTENT
      // ----------------------------------

      body: Stack(
        fit: StackFit.expand,
        children: [

          // Background covers the complete body.
          Positioned.fill(
            child: Image.asset(
              'assets/images/nutrinest_offline_background.png',
              fit: BoxFit.cover,
              alignment: Alignment.center,

              errorBuilder: (context, error, stackTrace) {
                return Container(
                  color: AppTheme.warmCream,
                );
              },
            ),
          ),

          // Main scrollable content.
          SafeArea(
            top: false,

            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(
                18, 18, 18, 25,
              ),

              child: Column(
                children: [

                  // ----------------------------------
                  // INTRODUCTION
                  // ----------------------------------

                  const SizedBox(height: 5),

                  const Text(
                    'Use NutriNest anytime,\neven without internet.',
                    textAlign: TextAlign.center,

                    style: TextStyle(
                      fontSize: 18,
                      height: 1.4,
                      fontWeight: FontWeight.w500,
                      color: AppTheme.deepForest,
                    ),
                  ),

                  const SizedBox(height: 17),

                  // Decorative leaf divider.
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [

                      Container(
                        width: 55,
                        height: 2,
                        color: AppTheme.botanicalGreen,
                      ),

                      const SizedBox(width: 12),

                      const Icon(
                        Icons.eco_rounded,
                        size: 27,
                        color: AppTheme.botanicalGreen,
                      ),

                      const SizedBox(width: 12),

                      Container(
                        width: 55,
                        height: 2,
                        color: AppTheme.botanicalGreen,
                      ),
                    ],
                  ),

                  const SizedBox(height: 13),

                  // ----------------------------------
                  // OFFLINE ILLUSTRATION
                  // ----------------------------------

                  SizedBox(
                    width: double.infinity,
                    height: 190,

                    child: Image.asset(
                      'assets/images/nutrinest_offline_illustration.png',
                      fit: BoxFit.contain,

                      errorBuilder: (context, error, stackTrace) {
                        return const Icon(
                          Icons.sync_rounded,
                          size: 100,
                          color: AppTheme.botanicalGreen,
                        );
                      },
                    ),
                  ),

                  const SizedBox(height: 7),

                  // ----------------------------------
                  // SYNC STATUS CARD
                  // ----------------------------------

                  buildSyncStatusCard(),

                  const SizedBox(height: 22),

                  // ----------------------------------
                  // OFFLINE MODE
                  // ----------------------------------

                  settingRow(
                    icon: Icons.download_for_offline_outlined,
                    title: 'Offline Mode',
                    description:
                    'Access your meals, recipes\nand inventory offline.',
                    value: offlineMode,
                    onChanged: saveOfflineMode,
                  ),

                  const SizedBox(height: 15),

                  Container(
                    height: 1,
                    color: AppTheme.naturalBeige.withValues(
                      alpha: 0.35,
                    ),
                  ),

                  const SizedBox(height: 15),

                  // ----------------------------------
                  // AUTO SYNC
                  // ----------------------------------

                  settingRow(
                    icon: Icons.sync_rounded,
                    title: 'Auto Sync',
                    description:
                    'Automatically check your\ndata when this screen opens.',
                    value: autoSync,
                    onChanged: saveAutoSync,
                  ),

                  const SizedBox(height: 26),

                  // ----------------------------------
                  // SYNC NOW BUTTON
                  // ----------------------------------

                  SizedBox(
                    width: double.infinity,
                    height: 56,

                    child: ElevatedButton.icon(

                      onPressed: isLoading
                          ? null
                          : () => syncData(),

                      icon: isLoading
                          ? const SizedBox(
                        width: 22,
                        height: 22,
                        child: CircularProgressIndicator(
                          color: Colors.white,
                          strokeWidth: 2,
                        ),
                      )
                          : const Icon(
                        Icons.sync_rounded,
                        size: 27,
                      ),

                      label: Text(
                        isLoading ? 'Checking...' : 'Sync Now',
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),

                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppTheme.deepForest,
                        foregroundColor: Colors.white,
                        elevation: 5,

                        shadowColor:
                        AppTheme.deepForest.withValues(
                          alpha: 0.25,
                        ),

                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(35),
                        ),
                      ),
                    ),
                  ),

                  const SizedBox(height: 25),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ------------------------------------------
  // SYNC STATUS CARD
  // ------------------------------------------

  Widget buildSyncStatusCard() {

    final statusColor = hasSynced
        ? AppTheme.botanicalGreen
        : Colors.orange.shade700;

    return Container(
      width: double.infinity,

      padding: const EdgeInsets.symmetric(
        horizontal: 15,
        vertical: 13,
      ),

      decoration: BoxDecoration(
        color: AppTheme.softSage.withValues(
          alpha: 0.95,
        ),

        borderRadius: BorderRadius.circular(21),

        border: Border.all(
          color: Colors.white,
          width: 1.5,
        ),

        boxShadow: [
          BoxShadow(
            color: AppTheme.deepForest.withValues(
              alpha: 0.10,
            ),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),

      child: Row(
        children: [

          Container(
            width: 45,
            height: 45,

            decoration: BoxDecoration(
              color: statusColor,
              shape: BoxShape.circle,
            ),

            child: Icon(
              hasSynced
                  ? Icons.check_rounded
                  : Icons.sync_problem_rounded,
              color: Colors.white,
              size: 30,
            ),
          ),

          const SizedBox(width: 13),

          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [

                Text(
                  syncStatus,
                  style: const TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.bold,
                    color: AppTheme.deepForest,
                  ),
                ),

                const SizedBox(height: 5),

                Text(
                  'Last synced: $lastSynced',
                  style: const TextStyle(
                    fontSize: 11,
                    color: AppTheme.deepForest,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ------------------------------------------
  // SETTINGS ROW
  // ------------------------------------------

  Widget settingRow({
    required IconData icon,
    required String title,
    required String description,
    required bool value,
    required ValueChanged<bool> onChanged,
  }) {

    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [

        // Icon background.
        Container(
          width: 49,
          height: 49,

          decoration: BoxDecoration(
            color: AppTheme.softSage,
            borderRadius: BorderRadius.circular(16),

            border: Border.all(
              color: AppTheme.naturalBeige.withValues(
                alpha: 0.45,
              ),
            ),

            boxShadow: [
              BoxShadow(
                color: AppTheme.deepForest.withValues(
                  alpha: 0.08,
                ),
                blurRadius: 7,
                offset: const Offset(0, 3),
              ),
            ],
          ),

          child: Icon(
            icon,
            size: 29,
            color: AppTheme.deepForest,
          ),
        ),

        const SizedBox(width: 13),

        // Setting information.
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [

              Text(
                title,
                style: const TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.bold,
                  color: AppTheme.deepForest,
                ),
              ),

              const SizedBox(height: 4),

              Text(
                description,
                style: const TextStyle(
                  fontSize: 12,
                  height: 1.35,
                  color: Colors.black87,
                ),
              ),
            ],
          ),
        ),

        const SizedBox(width: 3),

        // ON/OFF switch.
        Transform.scale(
          scale: 1.08,

          child: Switch(
            value: value,
            onChanged: onChanged,

            activeThumbColor: Colors.white,
            activeTrackColor: AppTheme.botanicalGreen,

            inactiveThumbColor: Colors.white,
            inactiveTrackColor: Colors.black26,
          ),
        ),
      ],
    );
  }
}
