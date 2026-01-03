import 'dart:io';
import 'dart:async';
import 'package:http/http.dart' as http;
import 'package:path/path.dart' as path;
import 'package:image_picker/image_picker.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:universal_html/html.dart' as html;
import '../../config.dart';

class UploadService {
  // Upload XFile (works on web and mobile)
  Future<Map<String, dynamic>?> uploadEmployeeXFile(
    String employeeId,
    XFile xFile,
  ) async {
    if (kIsWeb) {
      // Use html.HttpRequest for web
      final bytes = await xFile.readAsBytes();
      final filename = xFile.name;

      final formData = html.FormData();
      formData.appendBlob('file', html.Blob([bytes]), filename);
      formData.append('token', token);
      formData.append('project', project);
      formData.append('appid', appid);
      formData.append('id', employeeId);

      final completer = Completer<Map<String, dynamic>?>();
      final request = html.HttpRequest();
      request.open('POST', baseUrlClockonFileEmployee);
      request.onLoad.listen((event) {
        print('Upload response status: ${request.status}');
        print('Upload response text: ${request.responseText}');
        if (request.status == 200) {
          completer.complete({'raw': request.responseText ?? ''});
        } else {
          completer.completeError(
            Exception(
              'File upload failed: ${request.status} - ${request.responseText}',
            ),
          );
        }
      });
      request.onError.listen((event) {
        print('Upload network error: ${request.status}');
        completer.completeError(
          Exception('File upload failed: Network error - ${request.status}'),
        );
      });
      request.onTimeout.listen((event) {
        completer.completeError(Exception('File upload failed: Timeout'));
      });
      request.timeout = 30000; // 30 seconds timeout
      print('Starting upload to: $baseUrlClockonFileEmployee');
      print('File size: ${bytes.length} bytes');
      print('Filename: $filename');
      request.send(formData);
      return completer.future;
    } else {
      // Use http.MultipartRequest for mobile
      final uri = Uri.parse(baseUrlClockonFileEmployee);
      final req = http.MultipartRequest('POST', uri);
      req.fields['token'] = token;
      req.fields['project'] = project;
      req.fields['appid'] = appid;
      req.fields['id'] = employeeId;

      final bytes = await xFile.readAsBytes();
      final filename = xFile.name;

      req.files.add(
        http.MultipartFile.fromBytes('file', bytes, filename: filename),
      );

      final streamed = await req.send();
      final resp = await http.Response.fromStream(streamed);
      if (resp.statusCode == 200) {
        return {'raw': resp.body};
      }
      throw Exception('File upload failed: ${resp.statusCode}');
    }
  }

  // Upload a file for employee; returns API response or throws.
  Future<Map<String, dynamic>?> uploadEmployeeFile(
    String employeeId,
    File file,
  ) async {
    final uri = Uri.parse(baseUrlClockonFileEmployee);
    final req = http.MultipartRequest('POST', uri);
    req.fields['token'] = token;
    req.fields['project'] = project;
    req.fields['appid'] = appid;
    req.fields['id'] = employeeId;
    final filename = path.basename(file.path);
    req.files.add(
      await http.MultipartFile.fromPath('file', file.path, filename: filename),
    );

    final streamed = await req.send();
    final resp = await http.Response.fromStream(streamed);
    if (resp.statusCode == 200) {
      // The API may return JSON with file URL information
      try {
        return {'raw': resp.body};
      } catch (e) {
        return {'raw': resp.body};
      }
    }
    throw Exception('File upload failed: ${resp.statusCode}');
  }

  // Upload XFile for admin (works on web and mobile)
  Future<Map<String, dynamic>?> uploadAdminXFile(
    String adminId,
    XFile xFile,
  ) async {
    if (kIsWeb) {
      // Use html.HttpRequest for web
      final bytes = await xFile.readAsBytes();
      final filename = xFile.name;

      final formData = html.FormData();
      formData.appendBlob('file', html.Blob([bytes]), filename);
      formData.append('token', token);
      formData.append('project', project);
      formData.append('appid', appid);
      formData.append('id', adminId);

      final completer = Completer<Map<String, dynamic>?>();
      final request = html.HttpRequest();
      request.open('POST', baseUrlClockonFileAdmin);
      request.onLoad.listen((event) {
        if (request.status == 200) {
          completer.complete({'raw': request.responseText ?? ''});
        } else {
          completer.completeError(
            Exception(
              'File upload failed: ${request.status} - ${request.responseText}',
            ),
          );
        }
      });
      request.onError.listen((event) {
        completer.completeError(
          Exception('File upload failed: Network error - ${request.status}'),
        );
      });
      request.onTimeout.listen((event) {
        completer.completeError(Exception('File upload failed: Timeout'));
      });
      request.timeout = 30000; // 30 seconds timeout
      request.send(formData);
      return completer.future;
    } else {
      // Use http.MultipartRequest for mobile
      final uri = Uri.parse(baseUrlClockonFileAdmin);
      final req = http.MultipartRequest('POST', uri);
      req.fields['token'] = token;
      req.fields['project'] = project;
      req.fields['appid'] = appid;
      req.fields['id'] = adminId;

      final bytes = await xFile.readAsBytes();
      final filename = xFile.name;

      req.files.add(
        http.MultipartFile.fromBytes('file', bytes, filename: filename),
      );

      final streamed = await req.send();
      final resp = await http.Response.fromStream(streamed);
      if (resp.statusCode == 200) {
        return {'raw': resp.body};
      }
      throw Exception('File upload failed: ${resp.statusCode}');
    }
  }

  // Upload a file for admin; returns API response or throws.
  Future<Map<String, dynamic>?> uploadAdminFile(
    String adminId,
    File file,
  ) async {
    final uri = Uri.parse(baseUrlClockonFileAdmin);
    final req = http.MultipartRequest('POST', uri);
    req.fields['token'] = token;
    req.fields['project'] = project;
    req.fields['appid'] = appid;
    req.fields['id'] = adminId;
    final filename = path.basename(file.path);
    req.files.add(
      await http.MultipartFile.fromPath('file', file.path, filename: filename),
    );

    final streamed = await req.send();
    final resp = await http.Response.fromStream(streamed);
    if (resp.statusCode == 200) {
      try {
        return {'raw': resp.body};
      } catch (e) {
        return {'raw': resp.body};
      }
    }
    throw Exception('File upload failed: ${resp.statusCode}');
  }
}
