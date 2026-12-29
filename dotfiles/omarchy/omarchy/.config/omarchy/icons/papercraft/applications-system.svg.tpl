<svg xmlns="http://www.w3.org/2000/svg" width="512" height="512" viewBox="0 0 512 512">
  <title>System</title>
  <desc>A gear seen from the front: eight teeth in the main color around a hub in the highlight, with a hard shadow.</desc>
  <defs>
    <linearGradient id="main" x1="0" y1="0" x2="1" y2="1">
      <stop stop-color="{{ icon_main }}"/>
      <stop offset="1" stop-color="{{ icon_main_end }}"/>
    </linearGradient>
    <path id="gear" d="M224.4 138.2L227.6 86.4L284.4 86.4L287.6 138.2L317.0 150.3L355.9 116.0L396.0 156.1L361.7 195.0L373.8 224.4L425.6 227.6L425.6 284.4L373.8 287.6L361.7 317.0L396.0 355.9L355.9 396.0L317.0 361.7L287.6 373.8L284.4 425.6L227.6 425.6L224.4 373.8L195.0 361.7L156.1 396.0L116.0 355.9L150.3 317.0L138.2 287.6L86.4 284.4L86.4 227.6L138.2 224.4L150.3 195.0L116.0 156.1L156.1 116.0L195.0 150.3Z"/>
  </defs>
  <g transform="translate(256 256) scale(1.2) translate(-256 -256)">
    <!-- The gear; one hard shadow, as Hype's slides. -->
    <use href="#gear" fill="{{ icon_shadow }}" stroke="{{ icon_shadow }}" stroke-width="20" stroke-linejoin="round" transform="translate(0 8)"/>
    <use href="#gear" fill="url(#main)" stroke="url(#main)" stroke-width="20" stroke-linejoin="round"/>
    <circle cx="256" cy="256" r="92" fill="none" stroke="{{ icon_shadow }}" stroke-width="8" opacity=".2"/>
    <!-- The hub. -->
    <circle cx="256" cy="256" r="60" fill="{{ icon_shadow }}"/>
    <circle cx="256" cy="256" r="34" fill="{{ icon_mark }}"/>
  </g>
</svg>
