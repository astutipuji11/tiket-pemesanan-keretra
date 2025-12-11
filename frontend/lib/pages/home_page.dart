import 'package:flutter/material.dart';
import '../models/passenger.dart';
import '../services/api_service.dart';
import 'add_passenger_page.dart';
import 'detail_page.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  List<Passenger> passengers = [];
  bool isLoading = true;
  String errorMessage = '';

  @override
  void initState() {
    super.initState();
    _loadPassengers();
  }

  Future<void> _loadPassengers() async {
    setState(() => isLoading = true);

    final result = await ApiService.getPassengers();

    if (result['success'] == true) {
      final List<dynamic> data = result['passengers'] ?? [];
      setState(() {
        passengers = data.map((json) => Passenger.fromJson(json)).toList();
        errorMessage = '';
      });
    } else {
      setState(() => errorMessage = result['error'] ?? 'Gagal memuat data');
    }

    setState(() => isLoading = false);
  }

  Future<void> _deletePassenger(int id) async {
    final result = await ApiService.deletePassenger(id);

    if (result['success'] == true) {
      _loadPassengers(); // Refresh list
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Penumpang berhasil dihapus')),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(result['error'] ?? 'Gagal menghapus')),
      );
    }
  }

  void _showDeleteDialog(Passenger passenger) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("Hapus Penumpang"),
        content: Text("Hapus ${passenger.name}?"),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("Batal"),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              _deletePassenger(passenger.id);
            },
            child: const Text("Hapus", style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Daftar Penumpang"),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _loadPassengers,
          ),
        ],
      ),
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : errorMessage.isNotEmpty
          ? Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(errorMessage),
                  const SizedBox(height: 20),
                  ElevatedButton(
                    onPressed: _loadPassengers,
                    child: const Text("Coba Lagi"),
                  ),
                ],
              ),
            )
          : passengers.isEmpty
          ? const Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.airline_seat_recline_normal,
                    size: 80,
                    color: Colors.grey,
                  ),
                  SizedBox(height: 20),
                  Text(
                    "Belum ada data penumpang",
                    style: TextStyle(fontSize: 16),
                  ),
                ],
              ),
            )
          : RefreshIndicator(
              onRefresh: _loadPassengers,
              child: ListView.builder(
                itemCount: passengers.length,
                itemBuilder: (context, index) {
                  final passenger = passengers[index];
                  return Card(
                    margin: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 4,
                    ),
                    child: ListTile(
                      leading: CircleAvatar(
                        backgroundColor: Colors.blue[100],
                        child: Text(
                          passenger.name[0].toUpperCase(),
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                      ),
                      title: Text(
                        passenger.name,
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                      subtitle: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text("Tujuan: ${passenger.destination}"),
                          Text("Kursi: ${passenger.seat}"),
                        ],
                      ),
                      trailing: IconButton(
                        icon: const Icon(Icons.delete, color: Colors.red),
                        onPressed: () => _showDeleteDialog(passenger),
                      ),
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => DetailPage(passenger: passenger),
                          ),
                        ).then((_) => _loadPassengers());
                      },
                    ),
                  );
                },
              ),
            ),
      floatingActionButton: FloatingActionButton(
        onPressed: () async {
          final result = await Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const AddPassengerPage()),
          );

          if (result == true) {
            _loadPassengers(); // Refresh after adding
          }
        },
        child: const Icon(Icons.add),
      ),
    );
  }
}
