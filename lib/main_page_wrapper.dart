import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

class MainPageWrapper extends StatefulWidget {
  final Widget child;
  final bool hideBottomNavBar;
  const MainPageWrapper({super.key, required this.child, this.hideBottomNavBar = false});

  @override
  State<MainPageWrapper> createState() => _MainPageWrapperState();
}

class _MainPageWrapperState extends State<MainPageWrapper> {
  int selectedIndex = 0;
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: widget.child,
      bottomNavigationBar: widget.hideBottomNavBar == true ? null : BottomNavigationBar(
        elevation: 8.0,
        showUnselectedLabels: false,
        type: BottomNavigationBarType.shifting,
        items: [
          BottomNavigationBarItem(icon: Icon(Icons.home), label: 'Home'),
          BottomNavigationBarItem(icon: Icon(Icons.monetization_on), label: 'Transaction'),
          BottomNavigationBarItem(icon: Icon(Icons.currency_exchange), label: 'Currency'),
          BottomNavigationBarItem(icon: Icon(Icons.settings), label: 'Setting'),
        ],
        fixedColor: Colors.blueGrey,
        unselectedItemColor: Colors.blueGrey,
        currentIndex: selectedIndex,
        onTap: (value) => onItemTapped(value, context),
      ),
    );
  }

  void onItemTapped(int index, BuildContext context){
    switch(index){
      case 0:
        GoRouter.of(context).go('/');
      case 1:
        GoRouter.of(context).go('transaction');
      case 2:
        GoRouter.of(context).go('currency');
      case 3:
        GoRouter.of(context).go('setting');
    }
    setState(() {
      selectedIndex = index;
    });
  }
}
