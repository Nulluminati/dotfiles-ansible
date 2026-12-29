<svg xmlns="http://www.w3.org/2000/svg" width="512" height="512" viewBox="0 0 512 512">
  <title>Yazi</title>
  <desc>Yazi's logo in the theme's colors: a pale duck with its beak and feet in the highlight, on a disc in the main color, with hard shadows.</desc>
  <defs>
    <linearGradient id="main" x1="0" y1="0" x2="1" y2="1">
      <stop stop-color="{{ icon_main }}"/>
      <stop offset="1" stop-color="{{ icon_main_end }}"/>
    </linearGradient>
  </defs>
  <g transform="translate(256 256) scale(1.2) translate(-256 -256)">
    <!-- The disc; one hard shadow, as Hype's slides. -->
    <circle cx="256" cy="256" r="184" fill="{{ icon_shadow }}" transform="translate(0 8)"/>
    <circle cx="256" cy="256" r="184" fill="url(#main)"/>
    <!-- The feet. -->
    <path d="M226 360V388H204M300 360V388H278" fill="none" stroke="{{ icon_mark }}" stroke-width="20" stroke-linecap="round" stroke-linejoin="round"/>
    <!-- The duck. -->
    <g fill="{{ icon_shadow }}" transform="translate(0 8)">
      <circle cx="222" cy="172" r="62"/>
      <path d="M180 196L274 196C264 226 250 246 262 262C300 268 330 254 336 222C340 204 352 192 368 196C388 202 394 232 388 270C380 330 334 366 268 366C196 366 150 336 150 290C150 258 184 236 180 196Z"/>
    </g>
    <path d="M172 158L116 178Q106 184 116 190L176 202Z" fill="{{ icon_shadow }}" stroke="{{ icon_shadow }}" stroke-width="10" stroke-linejoin="round" transform="translate(0 6)"/>
    <path d="M172 158L116 178Q106 184 116 190L176 202Z" fill="{{ icon_mark }}" stroke="{{ icon_mark }}" stroke-width="10" stroke-linejoin="round"/>
    <circle cx="222" cy="172" r="62" fill="{{ icon_paper }}"/>
    <path d="M180 196L274 196C264 226 250 246 262 262C300 268 330 254 336 222C340 204 352 192 368 196C388 202 394 232 388 270C380 330 334 366 268 366C196 366 150 336 150 290C150 258 184 236 180 196Z" fill="{{ icon_paper }}"/>
    <circle cx="204" cy="160" r="11" fill="{{ icon_shadow }}"/>
    <!-- The wing. -->
    <path d="M250 292C276 306 322 298 346 270C350 316 316 336 286 334C262 332 248 316 250 292Z" fill="{{ icon_ink }}"/>
  </g>
</svg>
