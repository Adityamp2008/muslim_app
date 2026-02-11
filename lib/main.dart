import 'dart:async';
import 'dart:convert';
import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:http/http.dart' as http;
import 'package:table_calendar/table_calendar.dart';

// --- MODEL DATA ---
class EventModel {
  String title;
  Color color;
  bool isUserCreated;
  EventModel({required this.title, required this.color, this.isUserCreated = true});
}

class NoteModel {
  String content;
  DateTime date;
  Color color;
  NoteModel({required this.content, required this.date, required this.color});
}

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await initializeDateFormatting('id_ID', null); // Inisialisasi format Indonesia
  runApp(const MuslimApp());
}

class MuslimApp extends StatelessWidget {
  const MuslimApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Muslim App',
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF004D40), // Emerald Dark
          primary: const Color(0xFF00695C),
          surface: const Color(0xFFF8F9FA), // Background Abu-abu sangat muda
          background: const Color(0xFFF8F9FA),
        ),
        textTheme: GoogleFonts.plusJakartaSansTextTheme(),
        appBarTheme: const AppBarTheme(
          backgroundColor: Colors.transparent,
          elevation: 0,
          centerTitle: true,
          titleTextStyle: TextStyle(color: Color(0xFF004D40), fontSize: 20, fontWeight: FontWeight.bold),
          iconTheme: IconThemeData(color: Color(0xFF004D40)),
        ),
      ),
      home: const MainNav(),
    );
  }
}

class MainNav extends StatefulWidget {
  const MainNav({super.key});

  @override
  State<MainNav> createState() => _MainNavState();
}

class _MainNavState extends State<MainNav> {
  int _index = 0;
  final List<Widget> _pages = [
    const HomePage(),
    const NotesPage(),
    const CalendarPage(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBody: false, // Mematikan extendBody agar nav bar bersih & tombol tidak melayang aneh
      body: _pages[_index],
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 20, offset: const Offset(0, -5))],
        ),
        child: NavigationBar(
          selectedIndex: _index,
          onDestinationSelected: (i) => setState(() => _index = i),
          backgroundColor: Colors.white,
          elevation: 0,
          height: 70,
          indicatorColor: const Color(0xFF00695C).withOpacity(0.1),
          destinations: const [
            NavigationDestination(icon: Icon(Icons.access_time_filled_rounded), label: 'Jadwal'),
            NavigationDestination(icon: Icon(Icons.note_alt_rounded), label: 'Catatan'),
            NavigationDestination(icon: Icon(Icons.calendar_month_rounded), label: 'Kalender'),
          ],
        ),
      ),
    );
  }
}

// ================= 1. HOME PAGE (JADWAL SHOLAT GLOSSY) =================
class HomePage extends StatefulWidget {
  const HomePage({super.key});
  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  String _time = "00:00";
  Map? _jadwal;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _updateTime();
    Timer.periodic(const Duration(seconds: 1), (t) => _updateTime());
    _getJadwal();
  }

  void _updateTime() {
    if (mounted) setState(() => _time = DateFormat('HH:mm').format(DateTime.now()));
  }

  Future<void> _getJadwal() async {
    try {
      final res = await http.get(Uri.parse('https://api.aladhan.com/v1/timingsByCity?city=Jakarta&country=Indonesia&method=4'));
      if (res.statusCode == 200) {
        setState(() {
          _jadwal = json.decode(res.body)['data']['timings'];
          _loading = false;
        });
      }
    } catch (e) {
      debugPrint("Error: $e");
    }
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        // Background Gradient
        Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter, end: Alignment.bottomCenter,
              colors: [Color(0xFF004D40), Color(0xFF00251A)],
            ),
          ),
        ),
        // Art Bubbles
        _bubble(top: -80, right: -80, size: 300),
        _bubble(top: 150, left: -50, size: 150),
        
        SafeArea(
          child: Column(
            children: [
              const SizedBox(height: 20),
              // Glassmorphism Clock
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(30),
                  child: BackdropFilter(
                    filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
                    child: Container(
                      padding: const EdgeInsets.symmetric(vertical: 30),
                      width: double.infinity,
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(30),
                        border: Border.all(color: Colors.white.withOpacity(0.2)),
                      ),
                      child: Column(
                        children: [
                          Text(_time, style: const TextStyle(fontSize: 65, fontWeight: FontWeight.bold, color: Colors.white, letterSpacing: 2)),
                          Text(DateFormat('EEEE, dd MMMM yyyy', 'id_ID').format(DateTime.now()), style: const TextStyle(color: Colors.white70, fontSize: 16)),
                          const SizedBox(height: 10),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                            decoration: BoxDecoration(color: Colors.white24, borderRadius: BorderRadius.circular(20)),
                            child: const Row(
                              mainAxisSize: MainAxisSize.min, 
                              children: [Icon(Icons.location_on, color: Colors.white, size: 14), SizedBox(width: 5), Text("Jakarta, Indonesia", style: TextStyle(color: Colors.white, fontSize: 12))]
                            ),
                          )
                        ],
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 30),
              Expanded(
                child: Container(
                  padding: const EdgeInsets.fromLTRB(25, 35, 25, 0),
                  decoration: const BoxDecoration(
                    color: Color(0xFFF8F9FA),
                    borderRadius: BorderRadius.vertical(top: Radius.circular(40)),
                  ),
                  child: _loading 
                    ? const Center(child: CircularProgressIndicator()) 
                    : ListView(
                        physics: const BouncingScrollPhysics(),
                        children: [
                          const Text("Jadwal Sholat Hari Ini", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Color(0xFF004D40))),
                          const SizedBox(height: 15),
                          _item("Subuh", _jadwal?['Fajr'], Icons.wb_twilight_rounded),
                          _item("Dzuhur", _jadwal?['Dhuhr'], Icons.wb_sunny_rounded),
                          _item("Ashar", _jadwal?['Asr'], Icons.cloud_outlined),
                          _item("Maghrib", _jadwal?['Maghrib'], Icons.nights_stay_rounded),
                          _item("Isya", _jadwal?['Isha'], Icons.nightlight_round),
                          const SizedBox(height: 50),
                        ],
                      ),
                ),
              )
            ],
          ),
        )
      ],
    );
  }

  Widget _bubble({double? top, double? left, double? right, required double size}) {
    return Positioned(top: top, left: left, right: right, child: Container(width: size, height: size, decoration: BoxDecoration(shape: BoxShape.circle, color: Colors.white.withOpacity(0.04))));
  }

  Widget _item(String n, String? t, IconData i) {
    return Container(
      margin: const EdgeInsets.only(bottom: 15),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white, 
        borderRadius: BorderRadius.circular(20),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.03), blurRadius: 10, offset: const Offset(0, 4))],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(children: [
            Container(padding: const EdgeInsets.all(10), decoration: BoxDecoration(color: const Color(0xFF00695C).withOpacity(0.1), shape: BoxShape.circle), child: Icon(i, color: const Color(0xFF00695C), size: 20)), 
            const SizedBox(width: 15), 
            Text(n, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16))
          ]),
          Text(t ?? "--:--", style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 20, color: Color(0xFF004D40))),
        ],
      ),
    );
  }
}

// ================= 2. NOTES PAGE (FIXED OVERFLOW & PADDING) =================
class NotesPage extends StatefulWidget {
  const NotesPage({super.key});
  @override
  State<NotesPage> createState() => _NotesPageState();
}

class _NotesPageState extends State<NotesPage> {
  final List<NoteModel> _notes = [];
  final TextEditingController _searchCtrl = TextEditingController();
  final TextEditingController _contentCtrl = TextEditingController();
  String _keyword = "";
  Color _selectedColor = Colors.green;

  List<NoteModel> get _filteredNotes {
    if (_keyword.isEmpty) return _notes;
    return _notes.where((note) => note.content.toLowerCase().contains(_keyword.toLowerCase())).toList();
  }

  void _addNote() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true, // WAJIB: Agar modal bisa penuh dan naik saat keyboard muncul
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(25))),
      builder: (context) => StatefulBuilder(
        builder: (context, setModalState) {
          return Padding(
            // Padding bawah otomatis menyesuaikan keyboard (viewInsets)
            padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom + 20, left: 25, right: 25, top: 25),
            child: SingleChildScrollView( // WAJIB: Agar konten bisa discroll
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text("Tulis Catatan Ibadah", style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 20),
                  TextField(
                    controller: _contentCtrl,
                    maxLines: 4,
                    decoration: InputDecoration(
                      hintText: "Contoh: Puasa Senin Kamis...",
                      filled: true, fillColor: const Color(0xFFF8F9FA),
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(15), borderSide: BorderSide.none),
                    ),
                  ),
                  const SizedBox(height: 20),
                  const Text("Pilih Label Warna:", style: TextStyle(fontWeight: FontWeight.bold)),
                  const SizedBox(height: 15),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [Colors.green, Colors.amber, Colors.redAccent, Colors.blueAccent].map((color) {
                      return GestureDetector(
                        onTap: () => setModalState(() => _selectedColor = color),
                        child: Container(
                          width: 50, height: 50,
                          decoration: BoxDecoration(color: color, shape: BoxShape.circle, border: _selectedColor == color ? Border.all(width: 4, color: Colors.grey.shade300) : null),
                          child: _selectedColor == color ? const Icon(Icons.check, color: Colors.white) : null,
                        ),
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 30),
                  SizedBox(
                    width: double.infinity,
                    height: 55,
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF004D40), foregroundColor: Colors.white, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15))),
                      onPressed: () {
                        if (_contentCtrl.text.isNotEmpty) {
                          setState(() {
                            _notes.add(NoteModel(content: _contentCtrl.text, date: DateTime.now(), color: _selectedColor));
                          });
                          _contentCtrl.clear();
                          Navigator.pop(context);
                        }
                      },
                      child: const Text("Simpan Catatan", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FA),
      appBar: AppBar(title: const Text("Catatan Ibadah")),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
            child: TextField(
              controller: _searchCtrl,
              onChanged: (val) => setState(() => _keyword = val),
              decoration: InputDecoration(
                hintText: "Cari catatan...",
                prefixIcon: const Icon(Icons.search, color: Colors.grey),
                fillColor: Colors.white, filled: true,
                contentPadding: const EdgeInsets.symmetric(vertical: 15),
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(30), borderSide: BorderSide.none),
                enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(30), borderSide: BorderSide.none),
              ),
            ),
          ),
          Expanded(
            child: _filteredNotes.isEmpty
                ? Center(child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [Icon(Icons.note_alt_outlined, size: 80, color: Colors.grey[300]), const SizedBox(height: 10), Text("Belum ada catatan", style: TextStyle(color: Colors.grey[500]))]))
                : ListView.builder(
                    padding: const EdgeInsets.fromLTRB(20, 10, 20, 100),
                    itemCount: _filteredNotes.length,
                    itemBuilder: (context, i) {
                      final note = _filteredNotes[i];
                      return Dismissible(
                        key: UniqueKey(),
                        direction: DismissDirection.endToStart,
                        onDismissed: (_) => setState(() => _notes.remove(note)),
                        background: Container(
                          margin: const EdgeInsets.only(bottom: 15),
                          decoration: BoxDecoration(color: Colors.redAccent, borderRadius: BorderRadius.circular(15)),
                          alignment: Alignment.centerRight,
                          padding: const EdgeInsets.only(right: 20),
                          child: const Icon(Icons.delete, color: Colors.white),
                        ),
                        child: Container(
                          margin: const EdgeInsets.only(bottom: 15),
                          decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(15), boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.03), blurRadius: 10)]),
                          child: IntrinsicHeight(
                            child: Row(
                              children: [
                                Container(width: 8, decoration: BoxDecoration(color: note.color, borderRadius: const BorderRadius.only(topLeft: Radius.circular(15), bottomLeft: Radius.circular(15)))),
                                Expanded(
                                  child: Padding(
                                    padding: const EdgeInsets.all(15),
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Text(DateFormat('dd MMMM yyyy, HH:mm', 'id_ID').format(note.date), style: TextStyle(fontSize: 12, color: Colors.grey[500], fontWeight: FontWeight.bold)),
                                        const SizedBox(height: 8),
                                        Text(note.content, style: const TextStyle(fontSize: 16, height: 1.5, color: Colors.black87)),
                                      ],
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _addNote,
        backgroundColor: const Color(0xFF004D40),
        child: const Icon(Icons.add, color: Colors.white),
      ),
    );
  }
}

// ================= 3. CALENDAR PAGE (FIXED OVERFLOW & SCROLLABLE DIALOG) =================
class CalendarPage extends StatefulWidget {
  const CalendarPage({super.key});
  @override
  State<CalendarPage> createState() => _CalendarPageState();
}

class _CalendarPageState extends State<CalendarPage> {
  DateTime _focusedDay = DateTime.now();
  DateTime? _selectedDay;
  final TextEditingController _eventCtrl = TextEditingController();
  Color _eventColor = Colors.green;
  
  Map<DateTime, List<EventModel>> _events = {};

  final Map<DateTime, String> _holidays = {
    DateTime(2026, 1, 1): "Tahun Baru Masehi",
    DateTime(2026, 2, 17): "Tahun Baru Imlek",
    DateTime(2026, 3, 31): "Hari Raya Idul Fitri",
    DateTime(2026, 4, 1): "Hari Raya Idul Fitri (Hari Kedua)",
    DateTime(2026, 8, 17): "HUT RI ke-81",
  };

  @override
  void initState() {
    super.initState();
    _selectedDay = _focusedDay;
    _holidays.forEach((date, name) {
      DateTime k = DateTime(date.year, date.month, date.day);
      if (_events[k] == null) _events[k] = [];
      _events[k]!.add(EventModel(title: name, color: Colors.red, isUserCreated: false));
    });
  }

  List<EventModel> _getEventsForDay(DateTime day) {
    return _events[DateTime(day.year, day.month, day.day)] ?? [];
  }

  void _onDaySelected(DateTime selectedDay, DateTime focusedDay) {
    setState(() {
      _selectedDay = selectedDay;
      _focusedDay = focusedDay;
    });
  }

  // Hapus Event
  void _deleteEvent(DateTime date, EventModel event) {
    setState(() {
      DateTime k = DateTime(date.year, date.month, date.day);
      _events[k]?.remove(event);
      if (_events[k]?.isEmpty ?? false) {
        _events.remove(k);
      }
    });
    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Acara dihapus"), duration: Duration(seconds: 1)));
  }

  void _addNewEvent() {
    DateTime targetDate = _selectedDay ?? DateTime.now();
    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) {
          return AlertDialog(
            scrollable: true, 
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
            title: const Text("Tambah Acara", style: TextStyle(fontWeight: FontWeight.bold)),
            content: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  InkWell(
                    onTap: () async {
                      DateTime? picked = await showDatePicker(context: context, initialDate: targetDate, firstDate: DateTime(2020), lastDate: DateTime(2030));
                      if (picked != null) setDialogState(() => targetDate = picked);
                    },
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 12),
                      decoration: BoxDecoration(border: Border.all(color: Colors.grey.shade300), borderRadius: BorderRadius.circular(12), color: Colors.grey.shade50),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(DateFormat('dd MMMM yyyy', 'id_ID').format(targetDate)),
                          const Icon(Icons.calendar_month, color: Color(0xFF004D40)),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 15),
                  TextField(
                    controller: _eventCtrl,
                    decoration: InputDecoration(labelText: "Nama Acara", border: OutlineInputBorder(borderRadius: BorderRadius.circular(12))),
                  ),
                  const SizedBox(height: 20),
                  const Align(alignment: Alignment.centerLeft, child: Text("Warna Label:", style: TextStyle(fontSize: 12, color: Colors.grey, fontWeight: FontWeight.bold))),
                  const SizedBox(height: 10),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [Colors.green, Colors.amber, Colors.red, Colors.blue].map((c) {
                      return GestureDetector(
                        onTap: () => setDialogState(() => _eventColor = c),
                        child: Container(
                          width: 40, height: 40,
                          decoration: BoxDecoration(color: c, shape: BoxShape.circle, border: _eventColor == c ? Border.all(width: 3, color: Colors.black45) : null),
                          child: _eventColor == c ? const Icon(Icons.check, color: Colors.white, size: 20) : null,
                        ),
                      );
                    }).toList(),
                  )
                ],
              ),
            ),
            actions: [
              TextButton(onPressed: () => Navigator.pop(context), child: const Text("Batal", style: TextStyle(color: Colors.grey))),
              ElevatedButton(
                style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF004D40), foregroundColor: Colors.white, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10))),
                onPressed: () {
                  if (_eventCtrl.text.isNotEmpty) {
                    setState(() {
                      DateTime k = DateTime(targetDate.year, targetDate.month, targetDate.day);
                      if (_events[k] == null) _events[k] = [];
                      _events[k]!.add(EventModel(title: _eventCtrl.text, color: _eventColor));
                    });
                    _eventCtrl.clear();
                    Navigator.pop(context);
                  }
                },
                child: const Text("Simpan"),
              )
            ],
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    List<EventModel> currentEvents = _getEventsForDay(_selectedDay ?? DateTime.now());

    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FA),
      appBar: AppBar(title: const Text("Kalender")),
      body: Column(
        children: [
          Container(
            margin: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(25),
              boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 15, offset: const Offset(0, 5))],
            ),
            child: TableCalendar(
              locale: 'id_ID',
              firstDay: DateTime.utc(2020, 1, 1),
              lastDay: DateTime.utc(2030, 12, 31),
              focusedDay: _focusedDay,
              selectedDayPredicate: (day) => isSameDay(_selectedDay, day),
              onDaySelected: _onDaySelected,
              eventLoader: _getEventsForDay,
              calendarStyle: const CalendarStyle(
                todayDecoration: BoxDecoration(color: Color(0xFF00695C), shape: BoxShape.circle),
                selectedDecoration: BoxDecoration(color: Color(0xFF004D40), shape: BoxShape.circle),
                markerDecoration: BoxDecoration(color: Colors.orange, shape: BoxShape.circle),
                weekendTextStyle: TextStyle(color: Colors.red),
              ),
              headerStyle: const HeaderStyle(formatButtonVisible: false, titleCentered: true),
            ),
          ),
          
          Expanded(
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.all(25),
              decoration: const BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.only(topLeft: Radius.circular(40), topRight: Radius.circular(40)),
                boxShadow: [BoxShadow(color: Colors.black12, blurRadius: 10, offset: Offset(0, -5))],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(DateFormat('EEEE, dd MMMM yyyy', 'id_ID').format(_selectedDay ?? DateTime.now()), style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Color(0xFF004D40))),
                      Text("${currentEvents.length} Acara", style: const TextStyle(color: Colors.grey)),
                    ],
                  ),
                  const SizedBox(height: 20),
                  if (currentEvents.isEmpty)
                    Center(
                      child: Column(
                        children: [
                          const SizedBox(height: 30),
                          Icon(Icons.event_available, size: 60, color: Colors.grey[200]),
                          const SizedBox(height: 10),
                          const Text("Tidak ada acara", style: TextStyle(color: Colors.grey)),
                        ],
                      ),
                    )
                  else
                    Expanded(
                      child: ListView.builder(
                        itemCount: currentEvents.length,
                        itemBuilder: (context, i) {
                          final event = currentEvents[i];
                          return Container(
                            margin: const EdgeInsets.only(bottom: 12),
                            padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 12),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(15),
                              border: Border.all(color: Colors.grey.shade100),
                              boxShadow: [BoxShadow(color: Colors.grey.withOpacity(0.1), blurRadius: 5)],
                            ),
                            child: Row(
                              children: [
                                Container(width: 12, height: 12, decoration: BoxDecoration(color: event.color, shape: BoxShape.circle)),
                                const SizedBox(width: 15),
                                Expanded(child: Text(event.title, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 15))),
                                if (event.isUserCreated)
                                  IconButton(
                                    icon: const Icon(Icons.delete_outline, color: Colors.red, size: 20),
                                    onPressed: () => _deleteEvent(_selectedDay!, event),
                                  )
                              ],
                            ),
                          );
                        },
                      ),
                    )
                ],
              ),
            ),
          )
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _addNewEvent,
        backgroundColor: const Color(0xFF004D40),
        child: const Icon(Icons.add, color: Colors.white),
      ),
    );
  }
}