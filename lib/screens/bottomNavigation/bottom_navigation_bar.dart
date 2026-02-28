import 'package:delivery_person_app/screens/home/homeoldscreen.dart';
import 'package:flutter/material.dart';
import '../home/homenewscreen.dart';
import '../performance/performance.dart';
import '../profile/profile.dart';
import '../reports/reports.dart';

class Bottombar extends StatefulWidget {
  String loadId="";
   Bottombar({super.key, required this.loadId});

  @override
  State<Bottombar> createState() => _BottombarState();
}

class _BottombarState extends State<Bottombar> {
  int _selectedIndex = 0;
  late List<Widget> _pages;

  @override
  void initState() {
    super.initState();
    // initialize here so widget.loadId is available
    _pages = [
      HomeScreen(),
      Reports(),
      Performance(),
      Profile(),
    ];
  }
  void _onItemTapped(int index) {
    setState(() {
      _selectedIndex = index;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: _pages[_selectedIndex],
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _selectedIndex,
        onTap: _onItemTapped,
        backgroundColor: const Color(0xFF1C1F2A), // Dark indigo blue
        selectedItemColor: const Color(0xFFFF6B4E),
        unselectedItemColor: Colors.white,
        type: BottomNavigationBarType.fixed,
        selectedLabelStyle: const TextStyle(
          fontSize: 12,
          fontFamily: 'Poppins',
          fontWeight: FontWeight.w500,
        ),
        unselectedLabelStyle: const TextStyle(
          fontSize: 12,
          fontFamily: 'Poppins',
          fontWeight: FontWeight.w400,
        ),
        items: [
          BottomNavigationBarItem(
            icon: Image.asset("assets/images/home.png", height: 24),
            activeIcon: Image.asset("assets/images/home.png", height: 24, color: Color(0xFFDC664A)),
            label: 'Home',
          ),
          BottomNavigationBarItem(
            icon: Image.asset("assets/images/reports.png", height: 24),
            activeIcon: Image.asset("assets/images/reports.png", height: 24, color: Color(0xFFDC664A)),
            label: 'Reports',
          ),
          BottomNavigationBarItem(
            icon: Image.asset("assets/images/reports.png", height: 24),
            activeIcon: Image.asset("assets/images/reports.png", height: 24, color: Color(0xFFDC664A)),
            label: 'Activity',
          ),
          BottomNavigationBarItem(
            icon: Image.asset("assets/images/profile.png", height: 24),
            activeIcon: Image.asset("assets/images/profile.png", height: 24, color: Color(0xFFDC664A)),
            label: 'Profile',
          ),
        ],
      ),
    );
  }
}




// import 'dart:developer';
//
// import 'package:animated_notch_bottom_bar/animated_notch_bottom_bar/animated_notch_bottom_bar.dart';
// import 'package:delivery_person_app/screens/home/homeoldscreen.dart';
// import 'package:flutter/material.dart';
//
// import '../performance/performance.dart';
// import '../profile/profile.dart';
// import '../reports/reports.dart';
//
// class Bottombar extends StatefulWidget {
//   const Bottombar({super.key});
//
//   @override
//   State<Bottombar> createState() => _BottombarState();
// }
//
// class _BottombarState extends State<Bottombar> {
//
//   /// Controller to handle PageView and also handles initial page
//   final _pageController = PageController(initialPage: 0);
//
//   /// Controller to handle bottom nav bar and also handles initial page
//   final NotchBottomBarController _controller = NotchBottomBarController(index: 0);
//
//   int maxCount = 4;
//
//   @override
//   void dispose() {
//     _pageController.dispose();
//
//     super.dispose();
//   }
//
//   final List<Widget> bottomBarPages = [
//     HomeScreen(),
//     Reports(),
//     Performance(),
//     Profile(),
//   ];
//
//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       body: PageView(
//         controller: _pageController,
//         physics: const NeverScrollableScrollPhysics(),
//         children: List.generate(bottomBarPages.length, (index) => bottomBarPages[index]),
//       ),
//       extendBody: true,
//       bottomNavigationBar: (bottomBarPages.length <= maxCount)
//           ? AnimatedNotchBottomBar(
//         /// Provide NotchBottomBarController
//         notchBottomBarController: _controller,
//         color: Color(0xFF083663),
//         showLabel: true,
//         textOverflow: TextOverflow.visible,
//         maxLine: 1,
//         shadowElevation: 5,
//         kBottomRadius: 12.0,
//         // notchShader: const SweepGradient(
//         //   startAngle: 0,
//         //   endAngle: pi / 2,
//         //   colors: [Colors.red, Colors.green, Colors.orange],
//         //   tileMode: TileMode.mirror,
//         // ).createShader(Rect.fromCircle(center: Offset.zero, radius: 8.0)),
//         notchColor: Color(0xFF083663),
//         /// restart app if you change removeMargins
//         removeMargins: false,
//         bottomBarWidth: 500,
//         showShadow: false,
//         durationInMilliSeconds: 300,
//         itemLabelStyle: const TextStyle(fontSize: 10),
//         elevation: 1,
//         bottomBarItems:  [
//           BottomBarItem(
//             inActiveItem: Image.asset("assets/images/home.png"),
//             activeItem: Image.asset("assets/images/home.png",color: Color(0xFFDC664A),),
//             itemLabelWidget: Text(
//               "Home",
//               style: TextStyle(
//                 fontSize: 12,
//                 fontWeight: FontWeight.w400,
//                 fontFamily: "Poppins",
//                 color: Colors.white,
//               ),),
//           ),
//           BottomBarItem(
//             inActiveItem: Image.asset("assets/images/reports.png"),
//             activeItem: Image.asset("assets/images/reports.png",color: Color(0xFFDC664A),),
//             itemLabelWidget: Text(
//               "Reports",
//               style: TextStyle(
//                 fontSize: 12,
//                 fontWeight: FontWeight.w400,
//                 fontFamily: "Poppins",
//                 color: Colors.white,
//               ),),
//           ),
//           BottomBarItem(
//             inActiveItem: Image.asset("assets/images/reports.png"),
//             activeItem: Image.asset("assets/images/reports.png",color: Color(0xFFDC664A),),
//             itemLabelWidget: Text(
//               "Activity",
//               style: TextStyle(
//                 fontSize: 12,
//                 fontWeight: FontWeight.w400,
//                 fontFamily: "Poppins",
//                 color: Colors.white,
//               ),),
//           ),
//           BottomBarItem(
//             inActiveItem: Image.asset("assets/images/profile.png"),
//             activeItem:  Image.asset("assets/images/profile.png",color: Color(0xFFDC664A),),
//             itemLabelWidget: Text(
//               "Profile",
//               style: TextStyle(
//                 fontSize: 12,
//                 fontWeight: FontWeight.w400,
//                 fontFamily: "Poppins",
//                 color: Colors.white,
//               ),),
//           ),
//         ],
//         onTap: (index) {
//           log('current selected index $index');
//           _pageController.jumpToPage(index);
//         },
//         kIconSize: 24.0,
//       )
//           : null,
//     );
//   }
// }
//
// /// add controller to check weather index through change or not. in page 1
// //
//
