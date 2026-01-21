import 'package:flutter/material.dart';

class AddNotePage extends StatefulWidget {
  @override
  State<AddNotePage> createState() => _AddNotePageState();
}

class _AddNotePageState extends State<AddNotePage> {
  TextEditingController titleC = TextEditingController();
  TextEditingController contentC = TextEditingController();
  DateTime? selectedDate;
  String? selectedMood;
  
  final List<Map<String, dynamic>> moods = [
    {"name": "Senang", "icon": "😊", "color": Colors.green},
    {"name": "Sedih", "icon": "😢", "color": Colors.blue},
    {"name": "Marah", "icon": "😠", "color": Colors.red},
    {"name": "Kecewa", "icon": "😞", "color": Colors.orange},
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Tambah Catatan")),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            TextField(
              controller: titleC,
              decoration: const InputDecoration(labelText: "Judul"),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: contentC,
              maxLines: 5,
              decoration: const InputDecoration(labelText: "Isi Catatan"),
            ),
            const SizedBox(height: 12),
            const Text(
              "Pilih Mood:",
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 10,
              children: moods.map((mood) {
                final isSelected = selectedMood == mood["name"];
                return GestureDetector(
                  onTap: () {
                    setState(() {
                      selectedMood = mood["name"];
                    });
                  },
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                    decoration: BoxDecoration(
                      color: isSelected ? mood["color"].withOpacity(0.2) : Colors.grey[200],
                      border: Border.all(
                        color: isSelected ? mood["color"] : Colors.grey,
                        width: isSelected ? 2 : 1,
                      ),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          mood["icon"],
                          style: const TextStyle(fontSize: 20),
                        ),
                        const SizedBox(width: 8),
                        Text(
                          mood["name"],
                          style: TextStyle(
                            color: isSelected ? mood["color"] : Colors.black87,
                            fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              }).toList(),
            ),
            const SizedBox(height: 12),
            ElevatedButton(
              child: Text(
                selectedDate == null
                    ? "Pilih Tanggal"
                    : "Tanggal: ${selectedDate!.day}/${selectedDate!.month}/${selectedDate!.year}",
              ),
              onPressed: () async {
                final picked = await showDatePicker(
                  context: context,
                  initialDate: DateTime.now(),
                  firstDate: DateTime(2000),
                  lastDate: DateTime(2100),
                );

                if (picked != null) {
                  setState(() {
                    selectedDate = picked;
                  });
                }
              },
            ),
            const SizedBox(height: 20),
            ElevatedButton(
              child: const Text("Simpan"),
              onPressed: () {
                if (titleC.text.isEmpty ||
                    contentC.text.isEmpty ||
                    selectedDate == null ||
                    selectedMood == null) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text("Semua field wajib diisi!"),
                    ),
                  );
                  return;
                }

                Navigator.pop(context, {
                  "title": titleC.text,
                  "content": contentC.text,
                  "date":
                      "${selectedDate!.day}/${selectedDate!.month}/${selectedDate!.year}",
                  "mood": selectedMood,
                });
              },
            ),
          ],
        ),
      ),
    );
  }
}
