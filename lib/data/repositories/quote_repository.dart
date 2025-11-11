import '../db/quotes_database.dart';
import '../models/quote.dart';

class QuoteRepository {
  QuoteRepository({QuotesDatabase? database})
      : _database = database ?? QuotesDatabase.instance;

  final QuotesDatabase _database;

  Future<Quote> fetchRandomQuote() {
    return _database.getRandomQuote();
  }
}
