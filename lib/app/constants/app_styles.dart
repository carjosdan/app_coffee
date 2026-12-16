import 'package:flutter/material.dart'
    show
        BoxDecoration,
        Colors,
        LinearGradient,
        Color,
        EdgeInsets,
        FontWeight,
        TextStyle,
        BorderRadius,
        Offset,
        SizedBox,
        Radius;

class AppStyles {
  /// 🎨 Paleta de Colores Muestreada (Coffee Shop Minimalista)
  static Color alabasterPrimary = const Color(0x00FBFBF7);
  static Color brownSecondary = const Color(0x004E3629);
  static Color matchaSuccessful = const Color(0x00388E3C);
  static Color mossGreen = const Color(0x0053765C);
  static Color redDanger = const Color(0x00D32F2F);
  static Color redFavorite = const Color(0x00FF0000);
  static Color lightOcher = const Color(0xFF8B6E58);
  static Color motherPearl = const Color(0xFFF5F5F5);
  static Color darkGrey = const Color(0xFF666666);
  static Color lightPearl = const Color(0xFFEFE9E2);

  /// consola de despacho
  static Color brownishGray = const Color(0x00796F68);
  static Color brownMocca = const Color(0x00A16F39);
  static Color brownMedium = const Color(0x00927057);
  static Color brownDark = const Color(0x00342B26);
  static Color bone = const Color(0x00E9E3DD);
  static Color khaki = const Color(0x00ECE0D1);

  /// Cocina
  static Color background = const Color(0x001B1D29);
  static Color backgroundCard = const Color(0x00393D4E);
  static Color button = const Color(0x00303445);
  static Color buttonCard = const Color(0x00444858);
  static Color text = const Color(0x00AFB0BA);
  static Color greeLine = const Color(0x0094B09A);
  static Color brownLine = const Color(0x00CFAC8F);

  /// móvil
  static Color black = const Color(0xFF000000);
  static Color brownPrimary = const Color(0x00967259);
  static Color titleText = const Color(0x0038220F);
  static Color backgroundMobile = const Color(0xFF20233A);
  static Color darkBlue = const Color(0xFF375365);
  static Color darkBlue2 = const Color(0xFF74788F);
  static Color blue = const Color(0xFF767A92);
  static Color surface = const Color(0xFF30344B);
  static Color bottomBar = const Color(0xFF24273C);
  static Color warmBrown = const Color(0xFFA66F3E);
  static Color accent = const Color(0xFF967259);

  /// basicos
  static Color carbonBlack = const Color(0x001C1B1A);
  static Color white = const Color(0x00FFFFFF);
  static Color orange = const Color(0x00F37E33);
  static Color ocher = const Color(0xFFFBF9F6);
  static Color dark = const Color(0xFF2C2520);

  static const offset04 = Offset(0, 4);
  static const offset0m2 = Offset(0, -2);
  static const offset0m3 = Offset(0, -3);

  static final BoxDecoration gradientBox = BoxDecoration(
    gradient: LinearGradient(
      begin: .topCenter,
      end: .bottomCenter,
      colors: [Colors.transparent, carbonBlack, Colors.black54],
      stops: const [0.4, 0.65, 1.0],
    ),
  );

  static const boderRadiusTopLeft = BorderRadius.only(
    topLeft: Radius.circular(18.0),
  );

  static final borderRadiusCircular24 = BorderRadius.circular(24.0);

  static final borderRadiusCircular18 = BorderRadius.circular(18.0);

  static final borderRadiusCircular16 = BorderRadius.circular(16.0);

  static final borderRadiusCirlcular14 = BorderRadius.circular(14.0);

  static final borderRadiusCircular8 = BorderRadius.circular(8.0);

  static final borderRadiusCircular3 = BorderRadius.circular(3.0);

  static const edgeInsetsSymmetric4832 = EdgeInsets.symmetric(
    horizontal: 48,
    vertical: 32,
  );

  static const edgeInsetsSymmetric4820 = EdgeInsets.symmetric(
    horizontal: 48,
    vertical: 20,
  );

  static const edgeInsetsSymmetric3216 = EdgeInsets.symmetric(
    horizontal: 32,
    vertical: 16,
  );

  static const edgeInsetsSymmetric2410 = EdgeInsets.symmetric(
    horizontal: 24,
    vertical: 10,
  );

  static const edgeInsetsSymmetric1612 = EdgeInsets.symmetric(
    horizontal: 16,
    vertical: 12,
  );

  static const edgeInsetsAll20 = EdgeInsets.all(20.0);

  static const edgeInsetsAll12 = EdgeInsets.all(12.0);

  static const edgeInsetsAll2 = EdgeInsets.all(2.0);

  static const edgeInsetsSymetric10 = EdgeInsets.symmetric(horizontal: 10.0);

  static const edgeInsetsSymmetric8 = EdgeInsets.symmetric(
    horizontal: 8,
    vertical: 8,
  );

  static const edgeInsetsSymmetric4 = EdgeInsets.symmetric(horizontal: 4.0);

  static const edgeInsetsSymmetric2 = EdgeInsets.symmetric(horizontal: 2.0);

  static const edgeInsetsTRB24182416 = EdgeInsets.fromLTRB(24, 18, 24, 16);

  static final titleScroll = TextStyle(
    fontSize: 32,
    fontWeight: FontWeight.bold,
    color: AppStyles.dark,
  );

  static final titleScroll28Ocher = TextStyle(
    fontSize: 28,
    fontWeight: FontWeight.bold,
    color: AppStyles.ocher,
  );

  static final titleScroll28 = TextStyle(
    fontSize: 28,
    fontWeight: FontWeight.bold,
    color: AppStyles.dark,
  );

  static const titleScroll18 = TextStyle(
    fontSize: 18,
    fontWeight: FontWeight.bold,
  );

  static const secondaryTitleScroll = TextStyle(
    fontSize: 16,
    color: Colors.grey,
  );

  static const secondaryTitleScroll10 = TextStyle(
    fontSize: 10,
    color: Colors.grey,
    letterSpacing: 1,
  );

  static const sizeBoxheight32 = SizedBox(height: 32.00);
  static const sizeBoxheight24 = SizedBox(height: 24.00);
  static const sizeBoxheight22 = SizedBox(height: 22.0);
  static const sizeBoxheight18 = SizedBox(height: 18.0);
  static const sizeBoxheight16 = SizedBox(height: 16.0);
  static const sizeBoxheight14 = SizedBox(height: 14.0);
  static const sizeBoxheight8 = SizedBox(height: 8.0);
  static const sizeBoxheight4 = SizedBox(height: 4.0);
  static const sizeBoxheight2 = SizedBox(height: 2.0);
  static const sizeBoxwidth22 = SizedBox(width: 22.0);
  static const sizeBoxwidth16 = SizedBox(width: 16.0);
  static const sizeBoxwidth14 = SizedBox(width: 14.0);
  static const sizeBoxwidth12 = SizedBox(width: 12.0);
  static const sizeBoxwidth7 = SizedBox(width: 7.0);
  static const sizeBoxwidth2 = SizedBox(width: 2.0);
}
