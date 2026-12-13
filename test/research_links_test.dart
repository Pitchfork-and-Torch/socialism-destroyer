import 'package:flutter_test/flutter_test.dart';
import 'package:socialism_destroyer/utils/research_links.dart';

void main() {
  test('archiveSaveNow prefixes bare hosts with https://', () {
    expect(
      ResearchLinks.archiveSaveNow('example.com/path'),
      'https://web.archive.org/save/https://example.com/path',
    );
  });

  test('archiveSaveNow keeps real http(s) schemes', () {
    expect(
      ResearchLinks.archiveSaveNow('https://example.com/x'),
      'https://web.archive.org/save/https://example.com/x',
    );
    expect(
      ResearchLinks.archiveSaveNow('http://example.com/x'),
      'https://web.archive.org/save/http://example.com/x',
    );
  });

  test('archiveSaveNow does not treat httpexample as schemed', () {
    expect(
      ResearchLinks.archiveSaveNow('httpexample.com'),
      'https://web.archive.org/save/https://httpexample.com',
    );
  });

  test('waybackMachine keeps the http scheme readable', () {
    expect(
      ResearchLinks.waybackMachine('https://www.census.gov/data/foo'),
      'https://web.archive.org/web/*/https://www.census.gov/data/foo',
    );
    expect(
      ResearchLinks.waybackMachine('example.com/path'),
      'https://web.archive.org/web/*/https://example.com/path',
    );
    expect(
      ResearchLinks.waybackMachine('https://example.com/a b'),
      'https://web.archive.org/web/*/https://example.com/a%20b',
    );
    expect(
      ResearchLinks.waybackMachine('  '),
      'https://web.archive.org/web/*/',
    );
    final uri = Uri.parse(
      ResearchLinks.waybackMachine('https://www.census.gov/data/foo'),
    );
    expect(uri.host, 'web.archive.org');
    expect(uri.path, contains('https://www.census.gov/data/foo'));
  });

  test('archiveSaveNow trims and handles empty', () {
    expect(
      ResearchLinks.archiveSaveNow('  example.com  '),
      'https://web.archive.org/save/https://example.com',
    );
    expect(ResearchLinks.archiveSaveNow(''), 'https://web.archive.org/save/');
  });
}
