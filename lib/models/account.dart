import 'package:flutter/material.dart';

class WalletAccount {
  const WalletAccount({
    required this.name,
    required this.icon,
    required this.color,
    required this.initialBalance,
  });

  final String name;
  final IconData icon;
  final Color color;
  final double initialBalance;

  WalletAccount copyWith({double? initialBalance}) {
    return WalletAccount(
      name: name,
      icon: icon,
      color: color,
      initialBalance: initialBalance ?? this.initialBalance,
    );
  }
}

const defaultAccounts = <WalletAccount>[
  WalletAccount(
    name: 'Cash',
    icon: Icons.payments,
    color: Color(0xFF22C55E),
    initialBalance: 8500,
  ),
  WalletAccount(
    name: 'Bank',
    icon: Icons.account_balance,
    color: Color(0xFF2563EB),
    initialBalance: 42000,
  ),
  WalletAccount(
    name: 'UPI',
    icon: Icons.qr_code_2,
    color: Color(0xFF06B6D4),
    initialBalance: 12000,
  ),
  WalletAccount(
    name: 'Debit Card',
    icon: Icons.credit_card,
    color: Color(0xFF7C3AED),
    initialBalance: 18000,
  ),
  WalletAccount(
    name: 'Credit Card',
    icon: Icons.credit_score,
    color: Color(0xFFEF4444),
    initialBalance: -3500,
  ),
];
