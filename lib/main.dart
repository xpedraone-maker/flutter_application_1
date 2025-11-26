import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // 1. CONNECT TO THE BRAIN
  // Replace these with your actual Keys from your Notes!
  await Supabase.initialize(  url: 'https://dsdzntihsiqezobycpka.supabase.co',
    anonKey: 'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6ImRzZHpudGloc2lxZXpvYnljcGthIiwicm9sZSI6ImFub24iLCJpYXQiOjE3NjQxMjQ2MDcsImV4cCI6MjA3OTcwMDYwN30.a1YZB0xHaoZNu_1HOqYDMixQ-oD-MGCzcaKemz9Xc9M',
  );

  runApp(const XpedraApp());
}

class XpedraApp extends StatelessWidget {
  const XpedraApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'XPEDRA',
      theme: ThemeData(
        colorScheme: ColorScheme.dark(),
        useMaterial3: true,
      ),
      home: const CustomerHomeScreen(),
    );
  }
}

class CustomerHomeScreen extends StatefulWidget {
  const CustomerHomeScreen({super.key});

  @override
  State<CustomerHomeScreen> createState() => _CustomerHomeScreenState();
}

class _CustomerHomeScreenState extends State<CustomerHomeScreen> {
  // 1. The variable that holds the data
  late Future<List<dynamic>> _orderFuture;

  @override
  void initState() {
    super.initState();
    // 2. Load data when app starts
    _orderFuture = _fetchOrders();
  }

  // 3. The Fetch Function
  Future<List<dynamic>> _fetchOrders() {
    return Supabase.instance.client
        .from('orders')
        .select()
        .order('created_at');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("XPEDRA - Lunch Batch", style: TextStyle(color: Colors.white)),
        backgroundColor: Colors.black,
      ),
      body: FutureBuilder(
        future: _orderFuture, // 4. Watch this variable
        builder: (context, snapshot) {
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }
          
          final orders = snapshot.data as List<dynamic>;
          
          if (orders.isEmpty) {
            return const Center(child: Text("No Orders Yet."));
          }

          return ListView.builder(
            itemCount: orders.length,
            itemBuilder: (context, index) {
              final order = orders[index];
              return Card(
                margin: const EdgeInsets.all(10),
                child: ListTile(
                  leading: const Icon(Icons.fastfood),
                  title: Text(order['restaurant_name'] ?? 'Restaurant'),
                  subtitle: Text("Zone: ${order['zone']} | Status: ${order['status']}"),
                  trailing: Text("₹${order['total_price']}"),
                ),
              );
            },
          );
        },
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () async {
          // 1. Create Data
          final newOrder = {
            'restaurant_name': 'Biryani Point',
            'items': ['Chicken Dum', 'Thums Up'],
            'total_price': 250,
            'status': 'pending',
            'zone': 'Ongole Central',
          };

          // 2. Send to Cloud
          await Supabase.instance.client.from('orders').insert(newOrder);

          // 3. REFRESH LOGIC
          setState(() {
            _orderFuture = _fetchOrders();
          }); 
        },
        label: const Text("Join Batch"),
        icon: const Icon(Icons.add),
        backgroundColor: Colors.black,
        foregroundColor: Colors.white,
      ),
    );
  }
}