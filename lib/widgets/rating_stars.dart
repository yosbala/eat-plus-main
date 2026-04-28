
import 'package:flutter/material.dart';

Widget buildRatingStars(double rating) {
  const Color backgroundColor = Color.fromARGB(255, 225, 244, 227); 
  const Color foregroundColor = Color(0xFF4CAF50); 

  return Container(
    decoration: BoxDecoration(
      color: backgroundColor,
      borderRadius: BorderRadius.circular(16.0), 
    ),
    padding: const EdgeInsets.symmetric(horizontal: 6.0, vertical: 2.0),
    
    child: Row(
      mainAxisSize: MainAxisSize.min, 
      
      children: [
        const SizedBox(width: 2.0), 
        Icon(
          Icons.star,
          color: foregroundColor, 
          size: 12,
        ),
         Text(
          rating.toStringAsFixed(1), 
          style: TextStyle(
            fontSize: 12.0, 
            color: foregroundColor, 
            fontWeight: FontWeight.w900,
          ),
        ),
      ],
      
    ),
  );
}
