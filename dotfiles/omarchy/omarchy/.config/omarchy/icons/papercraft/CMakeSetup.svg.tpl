<svg xmlns="http://www.w3.org/2000/svg" width="512" height="512" viewBox="0 0 512 512">
  <title>CMake</title>
  <desc>CMake's logo in the theme's colors: a triangle of three blades, in the main color, the highlight and grey, around a pale center, each with a hard shadow.</desc>
  <defs>
    <linearGradient id="main" x1="0" y1="0" x2="1" y2="1">
      <stop stop-color="{{ icon_main }}"/>
      <stop offset="1" stop-color="{{ icon_main_end }}"/>
    </linearGradient>
  </defs>
  <g transform="translate(256 256) scale(1.2) translate(-256 -256)">
    <!-- The blades; one hard shadow each, as Hype's slides. -->
    <path d="M244 84L236 252L84 398Z" fill="{{ icon_shadow }}" stroke="{{ icon_shadow }}" stroke-width="12" stroke-linejoin="round" transform="translate(0 8)"/>
    <path d="M272 84L434 404L290 346L272 238Z" fill="{{ icon_shadow }}" stroke="{{ icon_shadow }}" stroke-width="12" stroke-linejoin="round" transform="translate(0 8)"/>
    <path d="M100 420L206 318L272 366L406 420Z" fill="{{ icon_shadow }}" stroke="{{ icon_shadow }}" stroke-width="12" stroke-linejoin="round" transform="translate(0 8)"/>
    <path d="M250 276L262 336L222 306Z" fill="{{ icon_shadow }}" stroke="{{ icon_shadow }}" stroke-width="12" stroke-linejoin="round" transform="translate(0 8)"/>
    <path d="M244 84L236 252L84 398Z" fill="url(#main)" stroke="url(#main)" stroke-width="12" stroke-linejoin="round"/>
    <path d="M272 84L434 404L290 346L272 238Z" fill="{{ icon_mark }}" stroke="{{ icon_mark }}" stroke-width="12" stroke-linejoin="round"/>
    <path d="M100 420L206 318L272 366L406 420Z" fill="{{ icon_ink }}" stroke="{{ icon_ink }}" stroke-width="12" stroke-linejoin="round"/>
    <!-- The center. -->
    <path d="M250 276L262 336L222 306Z" fill="{{ icon_paper }}" stroke="{{ icon_paper }}" stroke-width="12" stroke-linejoin="round"/>
  </g>
</svg>
