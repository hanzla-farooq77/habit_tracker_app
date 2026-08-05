import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'functions.dart';

final UtilsProvider = Provider<Functions>((ref){
  return Functions();
});
