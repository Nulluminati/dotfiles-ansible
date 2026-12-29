<svg xmlns="http://www.w3.org/2000/svg" width="512" height="512" viewBox="0 0 512 512">
  <title>V4L2 Test Utility</title>
  <desc>A television seen from the front with color bars on its screen, the test picture of a video device, with a hard shadow.</desc>
  <defs>
    <linearGradient id="main" x1="0" y1="0" x2="1" y2="1">
      <stop stop-color="{{ icon_main }}"/>
      <stop offset="1" stop-color="{{ icon_main_end }}"/>
    </linearGradient>
    <clipPath id="screen">
      <rect x="96" y="120" width="320" height="252" rx="18"/>
    </clipPath>
  </defs>
  <g transform="translate(256 256) scale(1.2) translate(-256 -256)">
    <!-- The feet, under the set. -->
    <rect x="116" y="380" width="56" height="44" rx="12" fill="{{ icon_shadow }}" transform="translate(0 8)"/>
    <rect x="340" y="380" width="56" height="44" rx="12" fill="{{ icon_shadow }}" transform="translate(0 8)"/>
    <rect x="116" y="380" width="56" height="44" rx="12" fill="{{ icon_ink }}"/>
    <rect x="340" y="380" width="56" height="44" rx="12" fill="{{ icon_ink }}"/>
    <!-- The set; one hard shadow, as Hype's slides. -->
    <rect x="64" y="88" width="384" height="316" rx="28" fill="{{ icon_shadow }}" transform="translate(0 8)"/>
    <rect x="64" y="88" width="384" height="316" rx="28" fill="{{ icon_body }}" stroke="{{ icon_edge }}" stroke-width="3"/>
    <!-- The screen. -->
    <rect x="96" y="120" width="320" height="252" rx="18" fill="{{ icon_shadow }}"/>
    <!-- The color bars. -->
    <g clip-path="url(#screen)">
      <rect x="96" y="120" width="80" height="188" fill="{{ icon_paper }}"/>
      <rect x="96" y="308" width="80" height="64" fill="{{ icon_ink }}"/>
      <rect x="176" y="120" width="80" height="188" fill="url(#main)"/>
      <rect x="176" y="308" width="80" height="64" fill="{{ icon_mark }}"/>
      <rect x="256" y="120" width="80" height="188" fill="{{ icon_mark }}"/>
      <rect x="256" y="308" width="80" height="64" fill="url(#main)"/>
      <rect x="336" y="120" width="80" height="188" fill="{{ icon_ink }}"/>
      <rect x="336" y="308" width="80" height="64" fill="{{ icon_paper }}"/>
    </g>
  </g>
</svg>
