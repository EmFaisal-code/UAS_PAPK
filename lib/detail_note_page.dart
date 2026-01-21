import 'package:flutter/material.dart';
import 'edit_note_page.dart';

class DetailNotePage extends StatelessWidget {
  final Map note;
  final int index;

  DetailNotePage({required this.note, required this.index});

  @override
  Widget build(BuildContext context) {
    final mood = note["mood"];
    String moodIcon = "";
    Color moodColor = Colors.grey;
    
    switch (mood) {
      case "Senang":
        moodIcon = "😊";
        moodColor = Colors.green;
        break;
      case "Sedih":
        moodIcon = "😢";
        moodColor = Colors.blue;
        break;
      case "Marah":
        moodIcon = "😠";
        moodColor = Colors.red;
        break;
      case "Kecewa":
        moodIcon = "😞";
        moodColor = Colors.orange;
        break;
      default:
        moodIcon = "😐";
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text("Detail Catatan"),
        actions: [
          IconButton(
            icon: const Icon(Icons.delete),
            onPressed: () {
              showDialog(
                context: context,
                builder: (_) => AlertDialog(
                  title: const Text("Konfirmasi"),
                  content: const Text("Apakah Anda yakin ingin menghapus catatan ini?"),
                  actions: [
                    TextButton(
                      child: const Text("Batal"),
                      onPressed: () => Navigator.pop(context),
                    ),
                    TextButton(
                      child: const Text("Hapus"),
                      onPressed: () => Navigator.pop(context, "delete"),
                    ),
                  ],
                ),
              ).then((value) {
                if (value == "delete") {
                  Navigator.pop(context, "delete");
                }
              });
            },
          )
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              note["title"],
              style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Text(
              note["date"],
              style: const TextStyle(color: Colors.grey),
            ),
            const SizedBox(height: 8),
            if (mood != null)
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: moodColor.withOpacity(0.2),
                  border: Border.all(color: moodColor),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      moodIcon,
                      style: const TextStyle(fontSize: 20),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      "Mood: $mood",
                      style: TextStyle(
                        color: moodColor,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
            const SizedBox(height: 16),
            Text(
              note["content"],
              style: const TextStyle(fontSize: 18),
            ),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton(
        child: const Icon(Icons.edit),
        onPressed: () async {
          final updatedNote = await Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => EditNotePage(note: note)),
          );

          if (updatedNote != null) {
            Navigator.pop(context, updatedNote);
          }
        },
      ),
    );
  }
}
