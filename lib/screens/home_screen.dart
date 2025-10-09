import 'package:flutter/material.dart';
import '/screens/lucky_draw_screen.dart';
import '/screens/import_student_screen.dart';
import '/screens/category_screen.dart';
import '/theme/theme.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        titleSpacing: 0,
        title: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Row(
              children: [
                const SizedBox(width: 16),
                Image.asset(AppTheme.appLogo(context), height: 120, width: 60),
                const SizedBox(width: 10),
                Text(
                  "My",
                  style: AppTheme.textTitle(context).copyWith(
                    fontSize: 20,
                    fontFamily: AppFontFamily.poppinsBold,
                  ),
                ),
                Text(
                  "Luckify",
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTheme.textTitle(context).copyWith(
                    fontSize: 20,
                    fontFamily: AppFontFamily.poppinsLight,
                  ),
                ),
                Text(
                  ".",
                  style: AppTheme.textTitle(context).copyWith(fontSize: 30),
                ),
              ],
            ),
          ],
        ),
        actions: [
          Row(
            spacing: 10,
            children: [
            Image.asset("assets/images/aptech_logo.png", height: 120, width: 80),
            Image.asset("assets/images/vission_logo.png", height: 120, width: 80),
          ],)
        ],
      ),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            ElevatedButton.icon(
              icon: Icon(Icons.label),
              label: Text('Category'),
              onPressed: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => CategoryScreen()),
              ),
            ),
            SizedBox(height: 12),
            ElevatedButton.icon(
              icon: Icon(Icons.upload_file),
              label: Text('Import Students (CSV)'),
              onPressed: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => ImportCSVScreen()),
              ),
            ),
            SizedBox(height: 12),
            ElevatedButton.icon(
              icon: Icon(Icons.casino),
              label: Text('Lucky Draw'),
              onPressed: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => LuckyDrawScreen()),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
