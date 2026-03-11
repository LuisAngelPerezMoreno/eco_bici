import 'package:flutter/material.dart';

class ErrorRouter {
  static Route<dynamic> errorRoute() {
    return MaterialPageRoute(builder: (context) {
      return Scaffold(
        appBar: AppBar(
          title: const Text('Error'),
        ),
        body: const Center(
          child: Text("Error al cargar página."),
        ),
      );
    });
  }
}
