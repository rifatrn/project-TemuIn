import 'package:flutter/material.dart';

class AppColors {
  AppColors._();

  // ---- Palet utama (dari gambar referensi) ----
  static const citrusZest = Color(0xFFFFA62B); // aksi utama / CTA
  static const seaBreeze = Color(0xFF86C5FF); // aksen sejuk
  static const amalfiTile = Color(0xFF2E5AA7); // warna brand utama
  static const creamGelato = Color(0xFFF8E6A0); // highlight hangat

  // ---- Netral turunan (tidak ada di gambar; dipilih agar kontras aman) ----
  static const ink = Color(0xFF14284B); // teks utama
  static const inkSoft = Color(0xFF5B6B86); // teks sekunder
  static const background = Color(0xFFFFFBEF); // latar layar (krem sangat muda)
  static const surface = Colors.white;
  static const outline = Color(0xFFE3E8F0);
  static const seaBreezeTint = Color(0xFFE8F3FF);

  // ---- Status ----
  static const doneBg = Color(0xFFE6F6EC);
  static const doneFg = Color(0xFF1F7A45);
  static const waitingBg = creamGelato;
  static const waitingFg = Color(0xFF7A5200);
  static const rejectedBg = Color(0xFFFDEAE7);
  static const rejectedFg = Color(0xFFB3392B);
  static const activeBg = seaBreezeTint;
  static const activeFg = amalfiTile;

  static const danger = Color(0xFFB3392B);
}
