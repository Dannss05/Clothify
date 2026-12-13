import 'package:flutter/material.dart';
import 'main_shell.dart';
import 'customer_shell.dart';

/// Admin -> panel admin, selain itu -> aplikasi customer
Widget shellForRole(String? role) =>
    role == 'admin' ? const MainShell() : const CustomerShell();
