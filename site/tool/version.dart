import 'dart:io';

/// The files the pages load by name, each written with its version in its
/// address (`site.css?v=…`): a browser keeps a file for a while, so a page of
/// a new build would otherwise run the scripts of the one before.
const pageFiles = [
  'site.css',
  'site.js',
  'navigation.js',
  'stint.js',
  'home.js',
  'gallery.js',
];

/// A short name for the content of [file], another for every other content:
/// FNV-1a, its low 52 bits.
String versionOf(File file) {
  var hash = 0xcbf29ce484222325;
  for (final byte in file.readAsBytesSync()) {
    hash = (hash ^ byte) * 0x100000001b3;
  }
  return (hash & 0xfffffffffffff).toRadixString(16).padLeft(13, '0');
}
