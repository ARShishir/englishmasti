import 'package:flutter/material.dart';

class LoadingIndicator extends StatelessWidget {
  const LoadingIndicator({super.key});

  @override
  Widget build(BuildContext context) {
    return const Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          SizedBox(
            height: 40,
            width: 40,
            child: CircularProgressIndicator(strokeWidth: 3, color: Colors.white),
          ),
          SizedBox(height: 16),
          Text('Loading...', style: TextStyle(color: Colors.white70)),
        ],
      ),
    );
  }
}
