import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

const encre = Color(0xFF2B0A38);
const violet = Color(0xFF6C2296);

const _houdhoud =
    '<svg width="240" height="240" viewBox="0 0 240 224" fill="none" stroke="#D5A8F0" stroke-width="5" stroke-linecap="round" stroke-linejoin="round" role="img" aria-label="Huppe houdhoud"><path d="M149 69Q160 37 154 14Q144 35 149 69"/><path d="M157 31L148 30"/><path d="M157 25L149 25"/><path d="M144 66Q145 30 133 9Q130 33 144 66"/><path d="M141 25L131 27"/><path d="M139 20L131 21"/><path d="M138 66Q129 31 111 14Q115 38 138 66"/><path d="M124 27L115 32"/><path d="M120 23L113 26"/><path d="M133 68Q113 37 90 26Q102 49 133 68"/><path d="M106 35L99 42"/><path d="M101 32L96 37"/><path d="M129 72Q100 48 75 44Q93 62 129 72"/><path d="M94 48L89 57"/><path d="M88 46L84 53"/><path d="M127 77Q93 63 68 66Q90 78 127 77"/><path d="M87 64L85 74"/><path d="M81 64L79 72"/><path d="M127 77C129 68 144 62 153 69Q158 73 159 78"/><path d="M159 77C184 78 208 90 226 113C205 98 184 89 158 85"/><path d="M158 85C155 92 147 93 146 100C143 112 154 128 147 148C138 173 113 183 90 174"/><path d="M127 77C119 86 120 99 110 106C98 113 86 125 76 142"/><path d="M158 80C149 82 139 77 130 81"/><path d="M114 108C137 108 145 129 134 145C118 163 86 174 42 197C55 170 76 126 114 108"/><path d="M102 116Q124 121 138 135M98 121Q119 127 135 141M91 130Q111 137 127 150M87 137Q105 144 120 156M80 148Q96 154 108 164M75 156Q89 162 99 170M67 167Q76 171 83 177"/><path d="M76 142L18 199L31 214L49 213L90 174"/><path d="M31 186L52 206M25 192L44 211"/><path d="M143 118q5 6 2 12M146 135q2 6 -3 11M132 165q-4 5 -10 5"/><path d="M122 171L120 198L134 201M120 198L108 202M103 177L99 198L112 202M99 198L88 201"/><path d="M62 204Q130 197 206 203"/><circle cx="146" cy="76" r="3.5"/></svg>';

class Logo extends StatelessWidget {
  const Logo({super.key, this.taille = 40});
  final double taille;

  @override
  Widget build(BuildContext context) => SvgPicture.string(_houdhoud,
      width: taille, height: taille, semanticsLabel: 'Houdhoud');
}
