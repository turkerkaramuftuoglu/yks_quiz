import 'package:flutter/material.dart';
import 'package:yks_quiz/models/models.dart';

final List<Subject> allSubjects = [
  const Subject(
    id: 'matematik',
    name: 'Matematik',
    jsonFile: 'matematik.json',
    icon: Icons.calculate,
    color: Colors.blue,
  ),
  const Subject(
    id: 'turkce',
    name: 'Türkçe',
    jsonFile: 'turkce.json',
    icon: Icons.menu_book,
    color: Colors.red,
  ),
  const Subject(
    id: 'fizik',
    name: 'Fizik',
    jsonFile: 'fizik.json',
    icon: Icons.speed,
    color: Colors.orange,
  ),
  const Subject(
    id: 'kimya',
    name: 'Kimya',
    jsonFile: 'kimya.json',
    icon: Icons.science,
    color: Colors.green,
  ),
  const Subject(
    id: 'biyoloji',
    name: 'Biyoloji',
    jsonFile: 'biyoloji.json',
    icon: Icons.biotech,
    color: Colors.teal,
  ),
  const Subject(
    id: 'tarih',
    name: 'Tarih',
    jsonFile: 'tarih.json',
    icon: Icons.account_balance,
    color: Colors.brown,
  ),
  const Subject(
    id: 'cografya',
    name: 'Coğrafya',
    jsonFile: 'cografya.json',
    icon: Icons.public,
    color: Colors.indigo,
  ),
  const Subject(
    id: 'felsefe',
    name: 'Felsefe',
    jsonFile: 'felsefe.json',
    icon: Icons.psychology,
    color: Colors.purple,
  ),
  const Subject(
    id: 'ingilizce',
    name: 'İngilizce',
    jsonFile: 'ingilizce.json',
    icon: Icons.translate,
    color: Colors.pink,
  ),
];