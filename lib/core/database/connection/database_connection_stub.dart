import 'package:drift/drift.dart';

QueryExecutor openDefaultConnection() {
  throw UnsupportedError('Plataforma não suportada para banco de dados.');
}

QueryExecutor openInMemoryConnection() {
  throw UnsupportedError('Banco em memória não suportado nesta plataforma.');
}
