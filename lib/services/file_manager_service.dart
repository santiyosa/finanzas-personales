import 'dart:io';
import 'package:path_provider/path_provider.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:device_info_plus/device_info_plus.dart';

class FileManagerService {
  /// Solicita permisos de almacenamiento
  static Future<bool> requestStoragePermission() async {
    if (Platform.isAndroid) {
      final androidInfo = await DeviceInfoPlugin().androidInfo;
      
      // Para Android 11+ (API 30+)
      if (androidInfo.version.sdkInt >= 30) {
        final permission = await Permission.manageExternalStorage.request();
        return permission == PermissionStatus.granted;
      } 
      // Para Android 10 y menores
      else {
        final permission = await Permission.storage.request();
        return permission == PermissionStatus.granted;
      }
    }
    return true; // Para otros sistemas operativos
  }

  /// Obtiene el directorio de Descargas del dispositivo
  static Future<Directory?> getDownloadsDirectory() async {
    try {
      if (Platform.isAndroid) {
        // Para Android, intentar obtener el directorio de descargas público
        Directory? directory = Directory('/storage/emulated/0/Download');
        if (await directory.exists()) {
          return directory;
        }
        
        // Fallback a directorio externo
        directory = await getExternalStorageDirectory();
        if (directory != null) {
          final downloadsPath = '${directory.path}/Download';
          final downloadsDir = Directory(downloadsPath);
          if (!await downloadsDir.exists()) {
            await downloadsDir.create(recursive: true);
          }
          return downloadsDir;
        }
      }
      
      // Fallback para otros sistemas o si falla Android
      return await getApplicationDocumentsDirectory();
    } catch (e) {
      print('Error obteniendo directorio de descargas: $e');
      return await getApplicationDocumentsDirectory();
    }
  }

  /// Guarda un archivo en la carpeta de Descargas
  static Future<String> saveFileToDownloads({
    required List<int> bytes,
    required String fileName,
  }) async {
    try {
      // Verificar permisos
      final hasPermission = await requestStoragePermission();
      if (!hasPermission) {
        throw Exception('Permisos de almacenamiento denegados');
      }

      // Obtener directorio de descargas
      final directory = await getDownloadsDirectory();
      if (directory == null) {
        throw Exception('No se pudo acceder al directorio de descargas');
      }

      // Asegurar que el nombre del archivo sea único
      String finalFileName = fileName;
      String baseName = fileName.substring(0, fileName.lastIndexOf('.'));
      String extension = fileName.substring(fileName.lastIndexOf('.'));
      int counter = 1;

      while (await File('${directory.path}/$finalFileName').exists()) {
        finalFileName = '${baseName}_($counter)$extension';
        counter++;
      }

      // Guardar archivo
      final filePath = '${directory.path}/$finalFileName';
      final file = File(filePath);
      await file.writeAsBytes(bytes);

      return filePath;
    } catch (e) {
      print('Error guardando archivo: $e');
      rethrow;
    }
  }

  /// Verifica si un archivo existe en la carpeta de Descargas
  static Future<bool> fileExistsInDownloads(String fileName) async {
    try {
      final directory = await getDownloadsDirectory();
      if (directory == null) return false;
      
      final file = File('${directory.path}/$fileName');
      return await file.exists();
    } catch (e) {
      return false;
    }
  }

  /// Obtiene la ruta completa de un archivo en Descargas
  static Future<String?> getDownloadsFilePath(String fileName) async {
    try {
      final directory = await getDownloadsDirectory();
      if (directory == null) return null;
      
      return '${directory.path}/$fileName';
    } catch (e) {
      return null;
    }
  }
}