<svg xmlns="http://www.w3.org/2000/svg" width="512" height="512" viewBox="0 0 512 512">
  <title>gurk</title>
  <desc>A Signal speech bubble in the main color, with a pale terminal prompt and its cursor in the highlight, with hard shadows.</desc>
  <defs>
    <linearGradient id="main" x1="0" y1="0" x2="1" y2="1">
      <stop stop-color="{{ icon_main }}"/>
      <stop offset="1" stop-color="{{ icon_main_end }}"/>
    </linearGradient>
  </defs>
  <g transform="translate(256 256) scale(1.2) translate(-256 -256)">
    <!-- The bubble, on a 24 unit square; one hard shadow, as Hype's slides. -->
    <path d="M12 2.25a9.75 9.75 0 0 0 -8.539 14.459c.074 .134 .1 .292 .064 .441l-1.013 4.338l4.338 -1.013a.62 .62 0 0 1 .441 .064A9.7 9.7 0 0 0 12 21.75c5.385 0 9.75 -4.365 9.75 -9.75S17.385 2.25 12 2.25" fill="{{ icon_shadow }}" transform="translate(256 264) scale(18.9) translate(-12 -12)"/>
    <path d="M12 2.25a9.75 9.75 0 0 0 -8.539 14.459c.074 .134 .1 .292 .064 .441l-1.013 4.338l4.338 -1.013a.62 .62 0 0 1 .441 .064A9.7 9.7 0 0 0 12 21.75c5.385 0 9.75 -4.365 9.75 -9.75S17.385 2.25 12 2.25" fill="url(#main)" transform="translate(256 256) scale(18.9) translate(-12 -12)"/>
    <!-- The prompt and the cursor. -->
    <g fill="none" stroke-width="34" stroke-linecap="round" stroke-linejoin="round">
      <path d="M180 190L246 250L180 310M274 318H346" stroke="{{ icon_shadow }}" transform="translate(0 8)"/>
      <path d="M180 190L246 250L180 310" stroke="{{ icon_paper }}"/>
      <path d="M274 318H346" stroke="{{ icon_mark }}"/>
    </g>
  </g>
</svg>
