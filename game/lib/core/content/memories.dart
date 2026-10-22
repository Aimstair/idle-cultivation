// Memory Fragments, the Past Life journal (01-GDD "Story", content/14-UI-Tutorial §2.5; board F65):
// one memory per realm breakthrough from Qi Condensation on, I Qi Condensation ... IX Great Ascension;
// a last one waits beyond Ascension. Fragment N belongs to realm index N (1 = QC ... 9 = GA).
part of '../data.dart';

class MemoryDef {
  final int n; // 1-9 (= realm index)
  final String hanzi; // the realm seal's two hanzi
  final String? title; // the open card's title (only IV has one in the GDD so far)
  final String? line; // working lines from 01-GDD (I-V); later lines come with the story pass
  final int? chapter; // "The Path quest Chapter N follows this memory" (11-Quests chapter of that realm)
  const MemoryDef(this.n, this.hanzi, {this.title, this.line, this.chapter});
}

const memories = <MemoryDef>[
  MemoryDef(1, '凝气', line: 'Once, I stood above all under heaven.', chapter: 1),
  MemoryDef(2, '气海', line: 'A sword of light. My hand still remembers its weight.', chapter: 1),
  MemoryDef(3, '筑基', line: 'They knelt as I passed. I never learned their names.', chapter: 2),
  MemoryDef(4, '金丹', title: 'The one at my left',
      line: 'Someone stood at my left for a hundred years. I trusted them with my back. In the dream their face is turned '
          'away, and the sky over the sect is the colour of blood.',
      chapter: 3),
  MemoryDef(5, '元婴', line: 'A soul does not forget the one who betrayed it.', chapter: 4),
  MemoryDef(6, '化神', chapter: 5),
  MemoryDef(7, '破虚', chapter: 6),
  MemoryDef(8, '大乘', chapter: 7),
  MemoryDef(9, '飞升', chapter: 8),
];

/// Roman numerals of the fragments.
const memoryNumerals = ['', 'I', 'II', 'III', 'IV', 'V', 'VI', 'VII', 'VIII', 'IX'];
