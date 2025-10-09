import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:confetti/confetti.dart';
import 'package:hugeicons_pro/hugeicons.dart';
import 'package:luckify/components/appsnackbar.dart';
import 'package:luckify/theme/theme.dart';
import '../models/student_model.dart';
import '../utils/hive_boxes.dart';

class LuckyDrawScreen extends StatefulWidget {
  const LuckyDrawScreen({super.key});

  @override
  State<LuckyDrawScreen> createState() => _LuckyDrawScreenState();
}

class _LuckyDrawScreenState extends State<LuckyDrawScreen>
    with TickerProviderStateMixin {
  String? selectedCategory;
  List<StudentModel> allWinners = [];
  List<StudentModel> revealedWinners = [];
  StudentModel? currentWinner;

  final confettiController =
      ConfettiController(duration: const Duration(seconds: 3));

  bool _isRevealing = false;
  bool _isLoading = false;
  late AnimationController _podiumAnimationController;
  late Animation<double> _podiumScaleAnimation;

  @override
  void initState() {
    super.initState();
    _podiumAnimationController = AnimationController(
      duration: const Duration(milliseconds: 1200),
      vsync: this,
    );
    _podiumScaleAnimation = CurvedAnimation(
      parent: _podiumAnimationController,
      curve: Curves.elasticOut,
    );
  }

  /// 🎯 Start Lucky Draw
  void startLuckyDraw() async {
    if (selectedCategory == null) {
      AppSnackBar.show(context,
          message: 'Please select a category first',
          type: AppSnackBarType.error);
      return;
    }

    final studentsBox = HiveBoxes.getStudents();
    final categoriesBox = HiveBoxes.getCategories();

    final category = categoriesBox.values.firstWhere(
      (c) => c.name == selectedCategory,
      orElse: () => throw Exception('Category not found'),
    );

    final students = studentsBox.values
        .where((e) => e.category == selectedCategory)
        .toList();

    if (students.isEmpty) {
      AppSnackBar.show(context,
          message: 'No students found for this category',
          type: AppSnackBarType.error);
      return;
    }

    final random = Random();
    final count = category.winnerType == 'single'
        ? 1
        : (category.numberOfWinners ?? 1);

    if (count > students.length) {
      AppSnackBar.show(context,
          message: 'Not enough students to select $count winners',
          type: AppSnackBarType.error);
      return;
    }

    final selected = (students..shuffle(random)).take(count).toList();

    for (final s in selected) {
      s.isWinner = true;
      await s.save();
    }

    setState(() {
      allWinners = selected.reversed.toList();
      revealedWinners = [];
      _isRevealing = true;
      _isLoading = true;
    });

    _revealWinnersSwiperAnimation();

    AppSnackBar.show(context,
        message: '🎉 ${selected.length} Winner(s) Selected!',
        type: AppSnackBarType.success);
  }

  /// 🌀 Reveal winners with animation
  Future<void> _revealWinnersSwiperAnimation() async {
    for (int i = 0; i < allWinners.length; i++) {
      if (!mounted) return;
      final winner = allWinners[i];

      setState(() => currentWinner = winner);
      await Future.delayed(const Duration(seconds: 1));

      setState(() {
        revealedWinners.insert(0, winner);
        currentWinner = null;
      });

      if (i < 3) confettiController.play();
      await Future.delayed(const Duration(milliseconds: 800));
    }

    setState(() {
      _isRevealing = false;
      _isLoading = false;
    });

    // Start podium animation
    _podiumAnimationController.forward();

    Future.delayed(const Duration(seconds: 2), confettiController.stop);
  }

  /// 📋 Show all students list
  void showStudentsList() {
    if (selectedCategory == null) {
      AppSnackBar.show(context,
          message: 'Select a category first', type: AppSnackBarType.error);
      return;
    }

    final students = HiveBoxes.getStudents().values
        .where((e) => e.category == selectedCategory)
        .toList();

    if (students.isEmpty) {
      AppSnackBar.show(context,
          message: 'No students found in this category',
          type: AppSnackBarType.error);
      return;
    }

    showModalBottomSheet(
      showDragHandle: true,
      isScrollControlled: true,
      context: context,
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(30))),
      builder: (_) => DraggableScrollableSheet(
        expand: false,
        builder: (_, controller) => Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              Text(
                'Students (${students.length})',
                style:
                    const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              const Divider(),
              Expanded(
                child: ListView.builder(
                  controller: controller,
                  itemCount: students.length,
                  itemBuilder: (_, i) {
                    final s = students[i];
                    return ListTile(
                      leading: CircleAvatar(child: Text('${i + 1}')),
                      title: Text(s.name),
                      subtitle: Text('${s.center} - ${s.course}'),
                      trailing: s.isWinner
                          ? const Icon(Icons.emoji_events, color: Colors.amber)
                          : null,
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  void dispose() {
    confettiController.dispose();
    _podiumAnimationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final categories = HiveBoxes.getCategories().values.toList();
    final screenHeight = MediaQuery.of(context).size.height;

    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
        title: Text(
          "Lucky Draw",
          style: AppTheme.textTitle(context)
              .copyWith(fontSize: 20, fontFamily: AppFontFamily.poppinsLight),
        ),
        leading: IconButton(
          icon: const Icon(HugeIconsStroke.arrowLeft01, size: 20),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: Stack(
        children: [
          // Background Gradient
          Container(
            width: double.infinity,
            height: double.infinity,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  Colors.deepPurple.shade900.withOpacity(0.8),
                  Colors.purple.shade800.withOpacity(0.6),
                  Colors.indigo.shade900.withOpacity(0.8),
                ],
              ),
            ),
          ),

          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                // 🎯 Category Dropdown
                Container(
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: Colors.white.withOpacity(0.2)),
                  ),
                  child: InputDecorator(
                    decoration: InputDecoration(
                      labelText: 'Select Category',
                      labelStyle: const TextStyle(color: Colors.white70),
                      prefixIcon: Padding(
                        padding: const EdgeInsets.only(left: 16.0, right: 8.0),
                        child: Icon(HugeIconsSolid.catalogue, color: Colors.white70),
                      ),
                      border: InputBorder.none,
                    ),
                    child: DropdownButtonHideUnderline(
                      child: DropdownButton<String>(
                        hint: const Text('Select Category', style: TextStyle(color: Colors.white70)),
                        icon: const Icon(HugeIconsSolid.arrowDown01, size: 16, color: Colors.white70),
                        style: const TextStyle(color: Colors.white, fontSize: 16),
                        isExpanded: true,
                        dropdownColor: Colors.deepPurple.shade800,
                        value: selectedCategory,
                        items: categories
                            .map((cat) => DropdownMenuItem(
                                  value: cat.name,
                                  child: Text(cat.name, style: const TextStyle(color: Colors.white)),
                                ))
                            .toList(),
                        onChanged: (v) => setState(() => selectedCategory = v),
                      ),
                    ),
                  ),
                ),

                const SizedBox(height: 20),

                // 🎰 Buttons
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    ElevatedButton.icon(
                      icon: const Icon(Icons.emoji_events),
                      label: const Text('Start Lucky Draw'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.amber.shade700,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      onPressed: _isRevealing ? null : startLuckyDraw,
                    ),
                    ElevatedButton.icon(
                      icon: const Icon(Icons.list),
                      label: const Text('View Students'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.deepPurple.shade600,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      onPressed: showStudentsList,
                    ),
                  ],
                ),

                const SizedBox(height: 30),

                // 🌀 Reveal Animation
                if (_isRevealing && currentWinner != null)
                  Expanded(
                    child: Center(
                      child: AnimatedSwitcher(
                        duration: const Duration(milliseconds: 800),
                        transitionBuilder: (child, animation) {
                          final offsetAnim = Tween<Offset>(
                            begin: const Offset(1.5, 0),
                            end: Offset.zero,
                          ).animate(CurvedAnimation(parent: animation, curve: Curves.easeOutBack));
                          
                          final scaleAnim = Tween<double>(begin: 0.5, end: 1.0).animate(
                            CurvedAnimation(parent: animation, curve: Curves.easeOutBack)
                          );
                          
                          return ScaleTransition(
                            scale: scaleAnim,
                            child: SlideTransition(
                              position: offsetAnim,
                              child: FadeTransition(
                                opacity: animation,
                                child: child,
                              ),
                            ),
                          );
                        },
                        child: WinnerCard(
                          key: ValueKey(currentWinner!.name),
                          student: currentWinner!,
                        ),
                      ),
                    ),
                  ),

                // 🏆 Final Winner Podium with Details List
                if (!_isRevealing && revealedWinners.isNotEmpty) ...[
                  const SizedBox(height: 12),
                  AnimatedOpacity(
                    duration: const Duration(milliseconds: 500),
                    opacity: _podiumAnimationController.value,
                    child: ScaleTransition(
                      scale: _podiumScaleAnimation,
                      child: const Text(
                        '🏆 FINAL WINNERS 🏆',
                        style: TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                          letterSpacing: 1.5,
                          shadows: [
                            Shadow(
                              color: Colors.black54,
                              blurRadius: 10,
                              offset: Offset(0, 2),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),
                  
                  // Podium Section with expanded single row
                  SizedBox(
                    height: screenHeight * 0.45, // Increased height for better visibility
                    child: WinnerPodiumSection(
                      winners: revealedWinners,
                      animationController: _podiumAnimationController,
                    ),
                  ),
                  
                  const SizedBox(height: 20),
                  
                  // Winners Details List
                  Expanded(
                    child: WinnersDetailsList(winners: revealedWinners),
                  ),
                ],

                // 📋 Empty State
                if (!_isRevealing && revealedWinners.isEmpty)
                  Expanded(
                    child: Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.emoji_events_outlined,
                            size: 80,
                            color: Colors.white.withOpacity(0.3),
                          ),
                          const SizedBox(height: 20),
                          Text(
                            'No Winners Yet',
                            style: TextStyle(
                              fontSize: 22,
                              color: Colors.white.withOpacity(0.5),
                              fontWeight: FontWeight.w300,
                            ),
                          ),
                          const SizedBox(height: 10),
                          Text(
                            'Select a category and start the lucky draw!',
                            style: TextStyle(
                              fontSize: 14,
                              color: Colors.white.withOpacity(0.4),
                            ),
                            textAlign: TextAlign.center,
                          ),
                        ],
                      ),
                    ),
                  ),
              ],
            ),
          ),

          // 🎉 Confetti
          Align(
            alignment: Alignment.center,
            child: ConfettiWidget(
              confettiController: confettiController,
              blastDirectionality: BlastDirectionality.explosive,
              shouldLoop: false,
              numberOfParticles: 100,
              gravity: 0.3,
              emissionFrequency: 0.05,
            ),
          ),
        ],
      ),
    );
  }
}

/// 💫 Winner Card (Animated Swiper)
class WinnerCard extends StatelessWidget {
  final StudentModel student;

  const WinnerCard({super.key, required this.student});

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 12,
      shadowColor: Colors.amber.withOpacity(0.6),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      child: Container(
        height: 220,
        width: 300,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(24),
          gradient: LinearGradient(
            colors: [
              Colors.amber.shade700,
              Colors.orange.shade600,
              Colors.deepOrange.shade400,
            ],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.amber.withOpacity(0.4),
              blurRadius: 20,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.emoji_events, color: Colors.white, size: 48),
            const SizedBox(height: 16),
            Text(
              student.name,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: Colors.white,
                shadows: [
                  Shadow(
                    color: Colors.black26,
                    blurRadius: 4,
                    offset: Offset(0, 2),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 8),
            Text(
              student.course ?? '',
              style: TextStyle(
                fontSize: 16,
                color: Colors.white.withOpacity(0.9),
                fontWeight: FontWeight.w500,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              student.center ?? '',
              style: TextStyle(
                fontSize: 14,
                color: Colors.white.withOpacity(0.8),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// 🏆 Modern Animated Winner Podium Section - Single Row Layout
class WinnerPodiumSection extends StatelessWidget {
  final List<StudentModel> winners;
  final AnimationController animationController;

  const WinnerPodiumSection({
    super.key,
    required this.winners,
    required this.animationController,
  });

  @override
  Widget build(BuildContext context) {
    final top3 = winners.length >= 3 ? winners.take(3).toList() : winners;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        /// 🥇 Single Row Podium Section
        Expanded(
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                // 2nd Place - Left
                if (top3.length > 1)
                  Expanded(
                    child: _buildPodiumCard(
                      student: top3[1],
                      position: "2nd",
                      height: 180,
                      delay: 400,
                      index: 1,
                      color: Colors.blueGrey.shade500,
                      medalColor: Colors.grey.shade400,
                    ),
                  ),

                const SizedBox(width: 8),

                // 1st Place - Center (Tallest)
                Expanded(
                  flex: 2,
                  child: _buildPodiumCard(
                    student: top3[0],
                    position: "1st",
                    height: 240,
                    delay: 200,
                    index: 0,
                    color: Colors.amber.shade700,
                    medalColor: Colors.yellow.shade300,
                    isTop: true,
                  ),
                ),

                const SizedBox(width: 8),

                // 3rd Place - Right
                if (top3.length > 2)
                  Expanded(
                    child: _buildPodiumCard(
                      student: top3[2],
                      position: "3rd",
                      height: 160,
                      delay: 600,
                      index: 2,
                      color: Colors.orange.shade600,
                      medalColor: Colors.orange.shade300,
                    ),
                  ),
              ],
            ),
          ),
        ),

        const SizedBox(height: 20),

        /// 🎯 Modern Divider
        AnimatedBuilder(
          animation: animationController,
          builder: (context, child) {
            return Transform.scale(
              scale: animationController.value,
              child: Container(
                width: 220,
                height: 4,
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [Colors.amberAccent, Colors.orangeAccent, Colors.deepOrangeAccent],
                  ),
                  borderRadius: BorderRadius.circular(50),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.amber.withOpacity(0.8),
                      blurRadius: 12,
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      ],
    );
  }

  /// 🎖 Build Modern Animated Podium Card
  Widget _buildPodiumCard({
    required StudentModel student,
    required String position,
    required double height,
    required int delay,
    required int index,
    required Color color,
    required Color medalColor,
    bool isTop = false,
  }) {
    return AnimatedBuilder(
      animation: animationController,
      builder: (context, child) {
        final double animationValue = Curves.easeOutBack.transform(
          animationController.value,
        );
        
        return Transform.translate(
          offset: Offset(0, (1 - animationValue) * 100),
          child: Opacity(
            opacity: animationValue,
            child: Transform.scale(
              scale: animationValue,
              child: Container(
                height: height,
                margin: const EdgeInsets.only(bottom: 20),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(16),
                  gradient: LinearGradient(
                    colors: [
                      color.withOpacity(0.95),
                      color.withOpacity(0.7),
                      color.withOpacity(0.5),
                    ],
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: color.withOpacity(0.7),
                      offset: const Offset(0, 8),
                      blurRadius: 20,
                      spreadRadius: 2,
                    ),
                  ],
                  border: Border.all(
                    color: Colors.white.withOpacity(0.3),
                    width: 2,
                  ),
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.start,
                  children: [
                    // Position Badge
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.2),
                        borderRadius: const BorderRadius.only(
                          topLeft: Radius.circular(14),
                          topRight: Radius.circular(14),
                        ),
                      ),
                      child: Text(
                        position,
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                          fontSize: 18,
                          letterSpacing: 1.5,
                        ),
                      ),
                    ),

                    const SizedBox(height: 16),

                    // Medal Icon
                    Container(
                      width: 60,
                      height: 60,
                      decoration: BoxDecoration(
                        color: medalColor,
                        shape: BoxShape.circle,
                        boxShadow: [
                          BoxShadow(
                            color: medalColor.withOpacity(0.6),
                            blurRadius: 15,
                            offset: const Offset(0, 6),
                          ),
                        ],
                      ),
                      child: Icon(
                        Icons.emoji_events,
                        color: isTop ? Colors.white : Colors.black87,
                        size: 36,
                      ),
                    ),

                    const SizedBox(height: 16),

                    // Name
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 8),
                      child: Text(
                        student.name.toUpperCase(),
                        textAlign: TextAlign.center,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.w800,
                          fontSize: 16,
                          height: 1.3,
                          letterSpacing: 0.8,
                        ),
                      ),
                    ),

                    const SizedBox(height: 8),

                    // Course
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 6),
                      child: Text(
                        student.course ?? 'No Course',
                        textAlign: TextAlign.center,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: Colors.white.withOpacity(0.9),
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),

                    const SizedBox(height: 6),

                    // Center
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 6),
                      child: Text(
                        student.center ?? 'No Center',
                        textAlign: TextAlign.center,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: Colors.white.withOpacity(0.8),
                          fontSize: 12,
                          fontWeight: FontWeight.w500,
                          fontStyle: FontStyle.italic,
                        ),
                      ),
                    ),

                    const Spacer(),

                    // Decorative bottom element
                    Container(
                      height: 6,
                      margin: const EdgeInsets.only(bottom: 12),
                      width: 80,
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.3),
                        borderRadius: BorderRadius.circular(3),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

/// 📋 Winners Details List Component
class WinnersDetailsList extends StatelessWidget {
  final List<StudentModel> winners;

  const WinnersDetailsList({super.key, required this.winners});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        // Section Header
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.list_alt, color: Colors.amber, size: 22),
              const SizedBox(width: 8),
              Text(
                'WINNERS LIST (${winners.length})',
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                  letterSpacing: 1.0,
                ),
              ),
            ],
          ),
        ),
        
        // Winners List
        Expanded(
          child: Container(
            margin: const EdgeInsets.symmetric(horizontal: 16),
            decoration: BoxDecoration(
              color: Colors.deepPurple.shade700.withOpacity(0.7),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: Colors.white.withOpacity(0.2)),
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(16),
              child: ListView.builder(
                padding: const EdgeInsets.all(12),
                itemCount: winners.length,
                itemBuilder: (context, index) {
                  final student = winners[index];
                  final isTopThree = index < 3;
                  
                  return Container(
                    margin: const EdgeInsets.symmetric(vertical: 4),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: isTopThree ? Colors.amber.withOpacity(0.3) : Colors.white.withOpacity(0.1),
                        width: isTopThree ? 1.5 : 1,
                      ),
                    ),
                    child: ListTile(
                      contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                      leading: Container(
                        width: 36,
                        height: 36,
                        decoration: BoxDecoration(
                          color: isTopThree ? Colors.amber.shade600 : Colors.deepPurple.shade500,
                          shape: BoxShape.circle,
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withOpacity(0.3),
                              blurRadius: 3,
                              offset: const Offset(0, 2),
                            ),
                          ],
                        ),
                        child: Center(
                          child: Text(
                            '${index + 1}',
                            style: const TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                              fontSize: 14,
                            ),
                          ),
                        ),
                      ),
                      title: Text(
                        student.name,
                        style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.w600,
                          fontSize: 15,
                        ),
                      ),
                      subtitle: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            student.course ?? 'No Course',
                            style: const TextStyle(
                              color: Colors.white70,
                              fontSize: 13,
                            ),
                          ),
                          Text(
                            student.center ?? 'No Center',
                            style: const TextStyle(
                              color: Colors.white60,
                              fontSize: 11,
                            ),
                          ),
                        ],
                      ),
                      trailing: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(
                          color: isTopThree ? Colors.amber.shade600 : Colors.green.shade600,
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: Text(
                          isTopThree ? 'Top ${index + 1}' : 'Winner',
                          style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                            fontSize: 10,
                          ),
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
          ),
        ),
      ],
    );
  }
}