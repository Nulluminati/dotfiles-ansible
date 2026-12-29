<svg xmlns="http://www.w3.org/2000/svg" width="512" height="512" viewBox="0 0 512 512">
  <title>V4L2 Video Capture</title>
  <desc>A television seen from the front showing a viewfinder: pale corner marks around a lens in the main color with the highlight at its center, with a hard shadow.</desc>
  <defs>
    <linearGradient id="main" x1="0" y1="0" x2="1" y2="1">
      <stop stop-color="{{ icon_main }}"/>
      <stop offset="1" stop-color="{{ icon_main_end }}"/>
    </linearGradient>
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
    <!-- The corners of the viewfinder. -->
    <path d="M124 188V148H164M348 148H388V188M388 304V344H348M164 344H124V304" fill="none" stroke="{{ icon_paper }}" stroke-width="16" stroke-linecap="round" stroke-linejoin="round"/>
    <!-- The lens. -->
    <circle cx="256" cy="246" r="78" fill="url(#main)"/>
    <circle cx="256" cy="246" r="50" fill="{{ icon_shadow }}" opacity=".35"/>
    <circle cx="256" cy="246" r="28" fill="{{ icon_mark }}"/>
  </g>
</svg>
