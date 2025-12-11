import 'package:flutter/material.dart';

class ReviewPage extends StatefulWidget {
  final int bookingId;
  final int reviewedId;
  final String reviewedName;

  const ReviewPage({
    super.key,
    required this.bookingId,
    required this.reviewedId,
    required this.reviewedName,
  });

  @override
  State<ReviewPage> createState() => _ReviewPageState();
}

class _ReviewPageState extends State<ReviewPage> {
  double rating = 0;
  final commentC = TextEditingController();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Beri Rating & Ulasan'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Info
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.blue[50],
                borderRadius: BorderRadius.circular(12),
              ),
              child: Column(
                children: [
                  const Icon(
                    Icons.star_outline,
                    size: 60,
                    color: Color(0xFF2196F3),
                  ),
                  const SizedBox(height: 12),
                  const Text(
                    'Fitur Rating & Review',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Beri penilaian untuk: ${widget.reviewedName}',
                    style: const TextStyle(
                      fontSize: 14,
                      color: Colors.grey,
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 32),

            // Rating Stars (Disabled)
            const Text(
              'Beri Rating',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: List.generate(5, (index) {
                return Icon(
                  index < rating ? Icons.star : Icons.star_border,
                  size: 40,
                  color: Colors.grey[400],
                );
              }),
            ),

            const SizedBox(height: 32),

            // Comment (Disabled)
            const Text(
              'Tulis Ulasan',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: commentC,
              enabled: false,
              maxLines: 5,
              decoration: InputDecoration(
                hintText: 'Bagikan pengalaman Anda...',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                filled: true,
                fillColor: Colors.grey[100],
              ),
            ),

            const SizedBox(height: 32),

            // Status
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.orange[50],
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.orange),
              ),
              child: Column(
                children: const [
                  Icon(
                    Icons.construction,
                    color: Colors.orange,
                    size: 32,
                  ),
                  SizedBox(height: 8),
                  Text(
                    'Fitur Dalam Pengembangan',
                    style: TextStyle(
                      color: Colors.orange,
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                    ),
                  ),
                  SizedBox(height: 4),
                  Text(
                    'Fitur rating dan ulasan akan segera tersedia untuk meningkatkan kepercayaan antar pengguna.',
                    style: TextStyle(
                      color: Colors.grey,
                      fontSize: 12,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            ),

            const SizedBox(height: 24),

            // Submit Button (Disabled)
            SizedBox(
              height: 50,
              child: ElevatedButton(
                onPressed: null,
                child: const Text('Kirim Ulasan'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}