import 'package:flutter/material.dart';

/// アプリのマスコット。場面に応じて絵柄を使い分ける。
///
/// 出しすぎると印象が薄れるため、置き場所は「空っぽ」「達成」「感謝」の
/// 3 つの契機に絞っている。[normal] は今のところ未使用で、
/// 置き場所が決まってから使う。
enum Chara {
  /// 本を読んで座っている。中立・待機
  normal,

  /// 本を顔にかぶって泣いている。空っぽ・失敗
  sad,

  /// 両手を上げて星が舞う。成功・達成
  happy,

  /// 本棚の前でおじぎ。感謝 (おじぎなので「ありがとう」専用)
  thanks,
}

extension CharaAsset on Chara {
  String get asset {
    switch (this) {
      case Chara.normal:
        return 'assets/chara_normal.png';
      case Chara.sad:
        return 'assets/chara_sad.png';
      case Chara.happy:
        return 'assets/chara_happy.png';
      case Chara.thanks:
        return 'assets/chara_thanks.png';
    }
  }
}

/// マスコット画像。
///
/// 元画像は 1000x1000 の正方形で背景は透過済みなので、
/// ダークモードでも白い矩形にならない。
class CharaImage extends StatelessWidget {
  final Chara chara;
  final double size;

  const CharaImage({super.key, required this.chara, this.size = 120});

  @override
  Widget build(BuildContext context) {
    return Image.asset(
      chara.asset,
      width: size,
      height: size,
      fit: BoxFit.contain,
      // 読み込めなくてもレイアウトを崩さない (枠だけ確保して何も描かない)
      errorBuilder: (_, __, ___) => SizedBox(width: size, height: size),
    );
  }
}

/// マスコットを添えたダイアログ本文。
///
/// 購入完了など、同じ体裁を複数の画面が使うため共通化する。
class CharaDialogContent extends StatelessWidget {
  final Chara chara;
  final String message;

  const CharaDialogContent({
    super.key,
    required this.chara,
    required this.message,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        CharaImage(chara: chara, size: 96),
        const SizedBox(height: 12),
        Text(message, textAlign: TextAlign.center),
      ],
    );
  }
}
