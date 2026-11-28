
import 'package:equatable/equatable.dart';
import 'package:flutter/material.dart';

class Product extends Equatable {
  final int id;
  final String title;
  final String author;
  final double price;
  final IconData icon;

  const Product({
    required this.id,
    required this.title,
    required this.author,
    required this.price,
    required this.icon,
  });

  static const List<Product> products = [
    Product(
      id: 1,
      title: 'The Great Gatsby',
      author: 'F. Scott Fitzgerald',
      price: 4500,
      icon: Icons.menu_book,
    ),
    Product(
      id: 2,
      title: 'Pride and Prejudice',
      author: 'Jane Austen',
      price: 5200,
      icon: Icons.auto_stories,
    ),
    Product(
      id: 3,
      title: 'The Silent Patient',
      author: 'Alex Michaelides',
      price: 6100,
      icon: Icons.book,
    ),
    Product(
      id: 4,
      title: 'Little Women',
      author: 'Louisa May Alcott',
      price: 4800,
      icon: Icons.library_books,
    ),
    Product(
      id: 5,
      title: 'The Midnight Library',
      author: 'Matt Haig',
      price: 5500,
      icon: Icons.bookmark,
    ),
    Product(
      id: 6,
      title: 'It Ends with Us',
      author: 'Colleen Hoover',
      price: 4900,
      icon: Icons.import_contacts,
    ),
  ];

  @override
  List<Object?> get props => [
        id,
        title,
        author,
        price,
        icon,
      ];
}
