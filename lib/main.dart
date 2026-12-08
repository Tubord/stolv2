
import 'package:material_ui/material_ui.dart';
import 'screens/map_screen.dart';

void main() {
  runApp(const StolApp());
}

class StolApp extends StatelessWidget {
  const StolApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Покушай и покорми',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFFC4492A),
        ),
        scaffoldBackgroundColor: const Color(0xFFF3EADF),
      ),
      home: const MainScreen(),
    );
  }
}

class MainScreen extends StatefulWidget {
  const MainScreen({super.key});

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  int _selectedIndex = 0;

  static const List<Widget> _screens = [
    MapScreen(),
    Center(child: Text('Коллекция блюд')),
    Center(child: Text('Игровая кухня')),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Покушай и покорми',
          style: TextStyle(
            fontWeight: FontWeight.bold,
          ),
        ),
        backgroundColor: const Color(0xFFF3EADF),
      ),
      body: SafeArea(
        child: _screens[_selectedIndex],
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _selectedIndex,
        backgroundColor: const Color(0xFFFFFAF3),
        indicatorColor: const Color(0xFFE7DCCB),
        onDestinationSelected: (index) {
          setState(() {
            _selectedIndex = index;
          });
        },
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.map_outlined),
            selectedIcon: Icon(Icons.map),
            label: 'Карта',
          ),
          NavigationDestination(
            icon: Icon(Icons.restaurant_menu),
            label: 'Блюда',
          ),
          NavigationDestination(
            icon: Icon(Icons.soup_kitchen_outlined),
            selectedIcon: Icon(Icons.soup_kitchen),
            label: 'Кухня',
          ),
        ],
      ),
    );
  }
}
