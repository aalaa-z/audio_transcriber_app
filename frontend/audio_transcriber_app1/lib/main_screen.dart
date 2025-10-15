import 'package:flutter/material.dart';
import 'screens/records_page.dart';
import 'screens/home_page.dart';
import 'screens/summarization_service_page.dart';

class MainScreen extends StatefulWidget {
  const MainScreen({super.key});

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  int _selectedIndex = 1; // الصفحة الرئيسية هي الوسط (index 1)
  bool _isBlocking = false;

  List<Widget> get _pages => [
        const RecordsPage(),
        HomePage(
          onUploadingChanged: (uploading) {
            setState(() {
              _isBlocking = uploading;
            });
          },
        ),
        const SummarizationServicePage(),
      ];

  void _onItemTapped(int index) {
    if (_isBlocking) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('🔄 الرجاء الانتظار حتى انتهاء التفريغ')),
      );
      return;
    }

    setState(() {
      _selectedIndex = index;
    });
  }

//! i change here ....
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: _pages[_selectedIndex], // عرض الصفحة الحالية
      bottomNavigationBar: BottomNavigationBar(
        backgroundColor: const Color.fromARGB(197, 212, 212, 212),
        currentIndex: _selectedIndex,
        onTap: _onItemTapped,
        selectedFontSize: 12,
        unselectedFontSize: 12,
        items: [
          _buildAnimatedBarItem(icon: Icons.list, label: 'السجلات', index: 0),
          _buildAnimatedBarItem(icon: Icons.home, label: 'الرئيسية', index: 1),
          _buildAnimatedBarItem(
              icon: Icons.summarize, label: 'خدمة التلخيص', index: 2),
        ],
      ),
    );
  }

  //! i add this code to add animation to the bottom bar
  BottomNavigationBarItem _buildAnimatedBarItem({
    required IconData icon,
    required String label,
    required int index,
  }) {
    final isSelected = _selectedIndex == index;
    return BottomNavigationBarItem(
      label: label,
      icon: AnimatedContainer(
        duration: const Duration(milliseconds: 300),
        margin: EdgeInsets.only(top: isSelected ? 6 : 0),
        padding: EdgeInsets.all(isSelected ? 6 : 0),
        decoration: BoxDecoration(
          // color:
          //     isSelected ? Colors.blue.withOpacity(0.15) : Colors.transparent,
          shape: BoxShape.circle,
          boxShadow: isSelected
              ? [
                  BoxShadow(
                    color: const Color.fromARGB(221, 161, 159, 159),
                    blurRadius: 10,
                    offset: Offset(
                      0,
                      isSelected ? -12 : 0,
                    ),
                  ),
                ]
              : [],
        ),
        child: Transform.translate(
          offset: Offset(
            0,
            isSelected ? -12 : 0,
          ),
          child: AnimatedScale(
            scale: isSelected ? 1.4 : 1.0,
            duration: const Duration(milliseconds: 300),
            curve: Curves.easeOutBack,
            child: Icon(
              icon,
              color: isSelected
                  ? const Color.fromARGB(255, 87, 93, 104)
                  : Colors.grey,
              size: isSelected ? 30 : 24,
            ),
          ),
        ),
      ),
    );
  }
}
