import 'package:flutter/material.dart';

import 'app.dart';
import 'core/api_client.dart';
import 'core/token_storage.dart';

void main() {
  runApp(ShopApp(api: ApiClient(SecureTokenStorage())));
}
