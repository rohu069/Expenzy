// ignore_for_file: avoid_print
import 'dart:io';
import 'package:image/image.dart' as img;

void main() {
  final file = File('assets/png/expenzy.png');
  final imageBytes = file.readAsBytesSync();
  final image = img.decodePng(imageBytes);
  
  if (image == null) {
    print('Failed to decode image');
    return;
  }
  
  int minX = image.width;
  int minY = image.height;
  int maxX = 0;
  int maxY = 0;
  
  for (int y = 0; y < image.height; y++) {
    for (int x = 0; x < image.width; x++) {
      final pixel = image.getPixel(x, y);
      if (pixel.a > 0) {
        if (x < minX) minX = x;
        if (x > maxX) maxX = x;
        if (y < minY) minY = y;
        if (y > maxY) maxY = y;
      }
    }
  }
  
  int width = maxX - minX;
  int height = maxY - minY;
  
  // Add a 5% padding so it's not totally at the edge
  int padding = (width > height ? width : height) ~/ 20; 
  
  minX = (minX - padding).clamp(0, image.width);
  minY = (minY - padding).clamp(0, image.height);
  maxX = (maxX + padding).clamp(0, image.width);
  maxY = (maxY + padding).clamp(0, image.height);
  
  final croppedWidth = maxX - minX;
  final croppedHeight = maxY - minY;
  
  final cropped = img.copyCrop(image, x: minX, y: minY, width: croppedWidth, height: croppedHeight);
  
  File('assets/png/expenzy_cropped.png').writeAsBytesSync(img.encodePng(cropped));
  print('Cropped image saved successfully to assets/png/expenzy_cropped.png');
}
