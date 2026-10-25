// Text-only tabs (decided 2026-10-21): `.tab` / `.tab.on` 9-slice, 40 px tall, a short outlined
// label, an optional `.bdg` badge. Inactive tabs sit at 78% opacity (F50/F57).

import 'package:flutter/widgets.dart';
import 'art.dart';
import 'buttons.dart';
import 'chips.dart';
import 'text.dart';
import 'tokens.dart';

class KitTab {
  final String label;
  final String? badge;
  const KitTab(this.label, {this.badge});
}

class KitTabs extends StatelessWidget {
  final List<KitTab> tabs;
  final int selected;
  final ValueChanged<int>? onSelect;
  final double tabWidth, gap, fontSize;
  const KitTabs({super.key, required this.tabs, required this.selected, this.onSelect, this.tabWidth = 84, this.gap = 4, this.fontSize = 13});

  @override
  Widget build(BuildContext context) => Row(mainAxisSize: MainAxisSize.min, children: [
        for (var i = 0; i < tabs.length; i++) ...[
          if (i > 0) SizedBox(width: gap),
          Pressable(
            onTap: onSelect == null ? null : () => onSelect!(i),
            sink: 0,
            sound: 'ui_tab',
            semantics: tabs[i].label,
            child: Opacity(
              opacity: i == selected ? 1 : .78,
              child: Stack(clipBehavior: Clip.none, children: [
                FrameBox(i == selected ? Frame.tabOn : Frame.tab, width: tabWidth, height: 40, padding: const EdgeInsets.only(bottom: 9),
                    child: Center(child: FittedBox(fit: BoxFit.scaleDown,
                        child: St(tabs[i].label, size: fontSize, color: i == selected ? K.white : K.muted)))),
                if (tabs[i].badge != null) Positioned(right: -4, top: -6, child: KitBadge(tabs[i].badge!)),
              ]),
            ),
          ),
        ],
      ]);
}
