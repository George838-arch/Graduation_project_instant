import 'package:flutter/material.dart';

class OnboardingSlide {
  const OnboardingSlide({
    required this.icon,
    required this.title,
    required this.body,
  });

  final IconData icon;
  final String title;
  final String body;
}

const List<OnboardingSlide> kOnboardingSlides = <OnboardingSlide>[
  OnboardingSlide(
    icon: Icons.checkroom_outlined,
    title: 'Everyday essentials',
    body:
        'T-shirts, shirts, pants, hoodies and jackets for the whole family — picked for Cairo weather.',
  ),
  OnboardingSlide(
    icon: Icons.storefront_outlined,
    title: 'Shop your way',
    body:
        'Get it delivered to your door or collect it from a Crocky branch in two hours.',
  ),
  OnboardingSlide(
    icon: Icons.local_shipping_outlined,
    title: 'Track every order',
    body:
        'Follow your order from pending to delivered, and cancel while it is still pending.',
  ),
];
