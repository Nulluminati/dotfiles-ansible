<svg xmlns="http://www.w3.org/2000/svg" width="512" height="512" viewBox="0 0 512 512">
  <title>Hardware Locality</title>
  <desc>A processor seen from above, as lstopo maps it: a dark chip with pins, a pale cache on top and four cores, one in the highlight, each piece with a hard shadow.</desc>
  <defs>
    <linearGradient id="main" x1="0" y1="0" x2="1" y2="1">
      <stop stop-color="{{ icon_main }}"/>
      <stop offset="1" stop-color="{{ icon_main_end }}"/>
    </linearGradient>
  </defs>
  <g transform="translate(256 256) scale(1.2) translate(-256 -256)">
    <!-- The pins, under the chip. -->
    <path d="M160 62V450M62 160H450M224 62V450M62 224H450M288 62V450M62 288H450M352 62V450M62 352H450" stroke="{{ icon_shadow }}" stroke-width="20" stroke-linecap="round" transform="translate(0 8)"/>
    <path d="M160 62V450M62 160H450M224 62V450M62 224H450M288 62V450M62 288H450M352 62V450M62 352H450" stroke="{{ icon_ink }}" stroke-width="20" stroke-linecap="round"/>
    <!-- The chip; one hard shadow, as Hype's slides. -->
    <rect x="92" y="92" width="328" height="328" rx="26" fill="{{ icon_shadow }}" transform="translate(0 8)"/>
    <rect x="92" y="92" width="328" height="328" rx="26" fill="{{ icon_body }}" stroke="{{ icon_edge }}" stroke-width="3"/>
    <!-- The cache that the cores share. -->
    <rect x="120" y="120" width="272" height="52" rx="14" fill="{{ icon_shadow }}" transform="translate(0 6)"/>
    <rect x="120" y="120" width="272" height="52" rx="14" fill="{{ icon_paper }}"/>
    <rect x="140" y="139" width="96" height="14" rx="7" fill="{{ icon_ink }}"/>
    <!-- The cores. -->
    <rect x="120" y="192" width="128" height="92" rx="14" fill="{{ icon_shadow }}" transform="translate(0 6)"/>
    <rect x="120" y="192" width="128" height="92" rx="14" fill="url(#main)"/>
    <rect x="138" y="210" width="48" height="12" rx="6" fill="{{ icon_shadow }}" opacity=".35"/>
    <rect x="264" y="192" width="128" height="92" rx="14" fill="{{ icon_shadow }}" transform="translate(0 6)"/>
    <rect x="264" y="192" width="128" height="92" rx="14" fill="url(#main)"/>
    <rect x="282" y="210" width="48" height="12" rx="6" fill="{{ icon_shadow }}" opacity=".35"/>
    <rect x="120" y="300" width="128" height="92" rx="14" fill="{{ icon_shadow }}" transform="translate(0 6)"/>
    <rect x="120" y="300" width="128" height="92" rx="14" fill="url(#main)"/>
    <rect x="138" y="318" width="48" height="12" rx="6" fill="{{ icon_shadow }}" opacity=".35"/>
    <rect x="264" y="300" width="128" height="92" rx="14" fill="{{ icon_shadow }}" transform="translate(0 6)"/>
    <rect x="264" y="300" width="128" height="92" rx="14" fill="{{ icon_mark }}"/>
    <rect x="282" y="318" width="48" height="12" rx="6" fill="{{ icon_shadow }}" opacity=".35"/>
  </g>
</svg>
